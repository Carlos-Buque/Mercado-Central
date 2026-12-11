-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 05 - PROCEDURES (operacoes do dia a dia do mercado)
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF

-- ---------------------------------------------------------------------
-- 1. LOGIN
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_login
-- O QUE FAZ POR COMPLETO:
-- Autentica o utilizador por nome e password, identifica o perfil ('Adm' ou
-- 'Loja') e recupera a loja gerida (p_loja_id). Se for utilizador do tipo 'Loja',
-- devolve o ID da loja associada para que a aplicacao restrinja as consultas
-- e operacoes a essa loja. Se for Administrador, devolve p_loja_id como NULL
-- para conceder acesso global sem filtros por loja.
-- Valida as credenciais na tabela USERS (lanca erro se incorretas) e garante
-- que o operador de loja tem uma loja associada na tabela LOJA.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_login (
    p_nome      IN  VARCHAR2,
    p_password  IN  VARCHAR2,
    p_user_id   OUT NUMBER,
    p_tipo      OUT VARCHAR2,
    p_loja_id   OUT NUMBER
) IS
BEGIN
    BEGIN
        SELECT user_id, tipo_user
          INTO p_user_id, p_tipo
          FROM users
         WHERE nome = TRIM(p_nome)
           AND password = p_password;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20001, 'Login invalido: nome ou password incorrectos.');
    END;

    IF p_tipo = 'Loja' THEN
        BEGIN
            SELECT loja_id INTO p_loja_id FROM loja WHERE user_id = p_user_id;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20002, 'O user ' || p_nome || ' nao tem loja associada.');
        END;
    ELSE
        p_loja_id := NULL;
    END IF;
END pr_login;
/

-- ---------------------------------------------------------------------
-- 2. REGISTAR LOJA
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_loja
-- O QUE FAZ POR COMPLETO:
-- Cria atomicamente o utilizador e a loja fisica em conjunto, garantindo que
-- uma loja nunca fique sem utilizador associado. Valida se o nome de utilizador
-- ja existe em USERS, se a localizacao fisica ja se encontra ocupada em LOJA e
-- se a localizacao existe na tabela AREA (se nao existir, exige p_area > 0 e
-- cria o registo da area). Em seguida, gera os IDs com as sequencias seq_users e
-- seq_loja, insere o utilizador com perfil 'Loja' e grava a nova loja.
-- Em caso de erro, desfaz todas as alteracoes via SAVEPOINT/ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_loja (
    p_nome         IN  VARCHAR2,
    p_password     IN  VARCHAR2,
    p_localizacao  IN  VARCHAR2,
    p_area         IN  NUMBER,
    p_loja_id      OUT NUMBER
) IS
    v_n        NUMBER;
    v_user_id  NUMBER;
BEGIN
    SAVEPOINT sp_registar_loja;

    SELECT COUNT(*) INTO v_n FROM users WHERE nome = p_nome;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'Ja existe um utilizador com o nome ' || p_nome || '.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM loja WHERE localizacao = p_localizacao;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'A localizacao ' || p_localizacao || ' ja esta ocupada por outra loja.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM area WHERE localizacao = p_localizacao;
    IF v_n = 0 THEN
        IF p_area IS NULL OR p_area <= 0 THEN
            RAISE_APPLICATION_ERROR(-20006, 'A localizacao ' || p_localizacao || ' nao existe: indique uma area ocupada maior que zero.');
        END IF;
        INSERT INTO area (localizacao, area_ocupada) VALUES (p_localizacao, p_area);
    END IF;

    SELECT seq_users.NEXTVAL INTO v_user_id FROM dual;
    INSERT INTO users (user_id, nome, password, tipo_user)
    VALUES (v_user_id, p_nome, p_password, 'Loja');

    SELECT seq_loja.NEXTVAL INTO p_loja_id FROM dual;
    INSERT INTO loja (loja_id, localizacao, user_id)
    VALUES (p_loja_id, p_localizacao, v_user_id);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_registar_loja;
        p_loja_id := NULL;
        RAISE;
END pr_registar_loja;
/

-- ---------------------------------------------------------------------
-- 3. REGISTAR VENDEDOR
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_vendedor
-- O QUE FAZ POR COMPLETO:
-- Realiza o registo integral de um vendedor afeto a uma loja do mercado.
-- Valida a existencia da loja (fn_loja_existe), o subtipo ('Fixo', 'Temporario'
-- ou 'Ambulante'), o formato do NUIT (exatamente 9 digitos numericos) e a
-- unicidade do NUIT em REGISTRO e do numero de alvara em DOCUMENTACAO.
-- Valida nome, data de nascimento no passado (< SYSDATE), dados de morada
-- (bairro e numero de casa) e vigencia do alvara (emissao < validade e nao
-- expirado hoje). Se for Temporario, valida as datas de inicio e fim.
-- Gravacao atomica: gera ID com seq_vendedor, insere em VENDEDOR, no subtipo
-- correspondente (VENDEDOR_FIXO, VENDEDOR_TEMPORARIO com DATA_FIM, ou
-- VENDEDOR_AMBULANTE), dados pessoais em REGISTRO, alvara em DOCUMENTACAO e
-- vigencia em DATA_VALIDADE. Possui tratamento com SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_vendedor (
    p_loja_id          IN  NUMBER,
    p_tipo_vendedor    IN  VARCHAR2,
    p_nome             IN  VARCHAR2,
    p_nuit             IN  VARCHAR2,
    p_data_nascimento  IN  DATE,
    p_bairro           IN  VARCHAR2,
    p_nr_casa          IN  VARCHAR2,
    p_nr_alvara        IN  VARCHAR2,
    p_alvara_emissao   IN  DATE,
    p_alvara_validade  IN  DATE,
    p_data_inicio      IN  DATE,
    p_data_fim         IN  DATE,
    p_id_vendedor      OUT NUMBER
) IS
    v_n NUMBER;
BEGIN
    SAVEPOINT sp_registar_vendedor;

    IF fn_loja_existe(p_loja_id) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'A loja ' || p_loja_id || ' nao existe.');
    END IF;

    IF p_tipo_vendedor IS NULL OR p_tipo_vendedor NOT IN ('Fixo', 'Temporario', 'Ambulante') THEN
        RAISE_APPLICATION_ERROR(-20006, 'Tipo de vendedor invalido (use Fixo, Temporario ou Ambulante).');
    END IF;

    SELECT COUNT(*) INTO v_n FROM dual WHERE REGEXP_LIKE(p_nuit, '^[0-9]{9}$');
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'O NUIT deve ter exactamente 9 digitos.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM registro WHERE nuit = p_nuit;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'Ja existe um vendedor com o NUIT ' || p_nuit || '.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM documentacao WHERE nr_alvara = p_nr_alvara;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'O alvara ' || p_nr_alvara || ' ja esta registado.');
    END IF;

    IF p_nome IS NULL OR p_data_nascimento IS NULL OR p_data_nascimento >= TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20006, 'Nome ou data de nascimento invalidos.');
    END IF;

    IF p_bairro IS NULL OR p_nr_casa IS NULL THEN
        RAISE_APPLICATION_ERROR(-20006, 'O bairro e o numero da casa sao obrigatorios.');
    END IF;

    IF p_nr_alvara IS NULL THEN
        RAISE_APPLICATION_ERROR(-20006, 'O numero do alvara e obrigatorio.');
    END IF;

    IF p_alvara_emissao IS NULL OR p_alvara_validade IS NULL OR p_alvara_validade <= p_alvara_emissao THEN
        RAISE_APPLICATION_ERROR(-20006, 'Datas do alvara invalidas (a validade deve ser depois da emissao).');
    END IF;

    IF p_alvara_validade < TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20006, 'O alvara ja expirou: nao e possivel registar o vendedor.');
    END IF;

    IF p_tipo_vendedor = 'Temporario' THEN
        IF p_data_inicio IS NULL OR p_data_fim IS NULL OR p_data_fim < p_data_inicio THEN
            RAISE_APPLICATION_ERROR(-20006, 'Vendedor temporario precisa de data de inicio e data de fim validas.');
        END IF;
    END IF;

    SELECT seq_vendedor.NEXTVAL INTO p_id_vendedor FROM dual;

    INSERT INTO vendedor (id_vendedor, tipo_vendedor, loja_id)
    VALUES (p_id_vendedor, p_tipo_vendedor, p_loja_id);

    IF p_tipo_vendedor = 'Fixo' THEN
        INSERT INTO vendedor_fixo (id_vendedor) VALUES (p_id_vendedor);
    ELSIF p_tipo_vendedor = 'Temporario' THEN
        INSERT INTO vendedor_temporario (id_vendedor) VALUES (p_id_vendedor);
        INSERT INTO data_fim (id_vendedor, data_inicio, data_fim)
        VALUES (p_id_vendedor, p_data_inicio, p_data_fim);
    ELSE
        INSERT INTO vendedor_ambulante (id_vendedor) VALUES (p_id_vendedor);
    END IF;

    INSERT INTO registro (id_vendedor, nome, nuit, data_nascimento, bairro, nr_casa)
    VALUES (p_id_vendedor, p_nome, p_nuit, p_data_nascimento, p_bairro, p_nr_casa);

    INSERT INTO documentacao (id_vendedor, nr_alvara)
    VALUES (p_id_vendedor, p_nr_alvara);

    INSERT INTO data_validade (id_vendedor, data_emissao, data_validade)
    VALUES (p_id_vendedor, p_alvara_emissao, p_alvara_validade);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_registar_vendedor;
        p_id_vendedor := NULL;
        RAISE;
END pr_registar_vendedor;
/

-- ---------------------------------------------------------------------
-- 4. REGISTAR LICENCA
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_licenca
-- O QUE FAZ POR COMPLETO:
-- Emite e vincula uma nova licenca municipal ('Ocupacao', 'Sanitaria' ou
-- 'Comercial') a um vendedor registado. Valida se o vendedor existe
-- (fn_vendedor_existe), se o tipo de licenca e valido, se a data de validade e
-- posterior a emissao e se a licenca nao esta expirada (< SYSDATE).
-- Impede a duplicacao caso o vendedor ja possua uma licenca valida do mesmo tipo
-- hoje (nesse caso deve ser usada a renovacao via pr_renovar_licenca).
-- Gera o numero da licenca via seq_licenca, insere o registo em LICENCA e
-- grava o periodo de vigencia em DATA_VALIDADE_LICENCA.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_licenca (
    p_id_vendedor  IN  NUMBER,
    p_tipo         IN  VARCHAR2,
    p_emissao      IN  DATE,
    p_validade     IN  DATE,
    p_num_licenca  OUT NUMBER
) IS
    v_n NUMBER;
BEGIN
    SAVEPOINT sp_registar_licenca;

    IF fn_vendedor_existe(p_id_vendedor) = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'O vendedor ' || p_id_vendedor || ' nao existe.');
    END IF;

    IF p_tipo IS NULL OR p_tipo NOT IN ('Ocupacao', 'Sanitaria', 'Comercial') THEN
        RAISE_APPLICATION_ERROR(-20006, 'Tipo de licenca invalido (use Ocupacao, Sanitaria ou Comercial).');
    END IF;

    IF p_emissao IS NULL OR p_validade IS NULL OR p_validade <= p_emissao THEN
        RAISE_APPLICATION_ERROR(-20006, 'Datas da licenca invalidas (a validade deve ser depois da emissao).');
    END IF;

    IF p_validade < TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20006, 'A licenca ja expirou: nao e possivel registar uma licenca expirada.');
    END IF;

    SELECT COUNT(*) INTO v_n
      FROM licenca li, data_validade_licenca dl
     WHERE dl.num_licenca = li.num_licenca
       AND li.id_vendedor = p_id_vendedor
       AND li.tipo = p_tipo
       AND dl.data_validade >= TRUNC(SYSDATE);
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'O vendedor ' || p_id_vendedor || ' ja tem uma licenca ' || p_tipo
            || ' valida: use pr_renovar_licenca para a prolongar.');
    END IF;

    SELECT seq_licenca.NEXTVAL INTO p_num_licenca FROM dual;

    INSERT INTO licenca (num_licenca, tipo, id_vendedor)
    VALUES (p_num_licenca, p_tipo, p_id_vendedor);

    INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade)
    VALUES (p_num_licenca, p_emissao, p_validade);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_registar_licenca;
        p_num_licenca := NULL;
        RAISE;
END pr_registar_licenca;
/

-- ---------------------------------------------------------------------
-- 5. REGISTAR PRODUTO
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_produto
-- O QUE FAZ POR COMPLETO:
-- Cadastra um novo produto no catalogo do mercado central. Valida o preenchimento
-- obrigatorio de descricao, local de fabrico e marca, se o peso unitario e
-- positivo (> 0), se a categoria informada existe na tabela CATEGORIA e se o
-- prazo de validade (se fornecido) nao esta expirado. Impede o registo em
-- duplicado da mesma descricao com a mesma marca na tabela DESCRICAO.
-- Gera o codigo com seq_produto, insere a linha mestre em PRODUTO e os detalhes
-- descritivos e fisicos na tabela DESCRICAO. Em falha, efetua ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_produto (
    p_descricao      IN  VARCHAR2,
    p_local_fabrico  IN  VARCHAR2,
    p_marca          IN  VARCHAR2,
    p_peso           IN  NUMBER,
    p_categoria_id   IN  NUMBER,
    p_prazo_validade IN  DATE,
    p_cod_produto    OUT NUMBER
) IS
    v_n NUMBER;
BEGIN
    SAVEPOINT sp_registar_produto;

    IF p_descricao IS NULL OR p_local_fabrico IS NULL OR p_marca IS NULL THEN
        RAISE_APPLICATION_ERROR(-20006, 'Descricao, local de fabrico e marca sao obrigatorios.');
    END IF;

    IF p_peso IS NULL OR p_peso <= 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'O peso deve ser maior que zero.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM categoria WHERE categoria_id = p_categoria_id;
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'A categoria ' || p_categoria_id || ' nao existe.');
    END IF;

    IF p_prazo_validade IS NOT NULL AND p_prazo_validade < TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20006, 'Nao e possivel registar um produto com prazo de validade ja expirado.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM descricao WHERE descricao = p_descricao AND marca = p_marca;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'O produto ' || p_descricao || ' (' || p_marca || ') ja esta registado.');
    END IF;

    SELECT seq_produto.NEXTVAL INTO p_cod_produto FROM dual;

    INSERT INTO produto (cod_produto, prazo_validade, categoria_id)
    VALUES (p_cod_produto, p_prazo_validade, p_categoria_id);

    INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso)
    VALUES (p_cod_produto, p_descricao, p_local_fabrico, p_marca, p_peso);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_registar_produto;
        p_cod_produto := NULL;
        RAISE;
END pr_registar_produto;
/

-- ---------------------------------------------------------------------
-- 6. APAGAR PRODUTO
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_apagar_produto
-- O QUE FAZ POR COMPLETO:
-- Remove um produto do catalogo que tenha sido registado por engano.
-- Valida a existencia do produto (fn_produto_existe). Trata as dependencias de
-- certificacao: se a certificacao for partilhada com um fornecedor, apenas retira
-- a referencia ao produto (cod_produto = NULL); se for exclusiva do produto,
-- apaga o registo em CERTIFICACAO. Por fim, elimina o registo em PRODUTO.
-- O trigger trg_produto_bd assegura que produtos que ja tenham historico de vendas
-- ou entradas de stock nao possam ser apagados.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_apagar_produto (
    p_cod_produto IN NUMBER
) IS
BEGIN
    SAVEPOINT sp_apagar_produto;

    IF fn_produto_existe(p_cod_produto) = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'O produto ' || p_cod_produto || ' nao existe.');
    END IF;

    UPDATE certificacao SET cod_produto = NULL
     WHERE cod_produto = p_cod_produto AND nuit_id IS NOT NULL;

    DELETE FROM certificacao
     WHERE cod_produto = p_cod_produto AND nuit_id IS NULL;

    DELETE FROM produto WHERE cod_produto = p_cod_produto;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_apagar_produto;
        RAISE;
END pr_apagar_produto;
/

-- ---------------------------------------------------------------------
-- 7. COMPRA A FORNECEDOR (ENTRADA DE STOCK)
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_compra_fornecedor
-- O QUE FAZ POR COMPLETO:
-- Regista a aquisicao de produtos a um fornecedor e credita o inventario de uma
-- loja. Valida se a quantidade comprada e maior que zero, se o fornecedor
-- (fn_fornecedor_existe), o produto (fn_produto_existe) e a loja (fn_loja_existe)
-- existem na base de dados. Realiza controlo sanitario de validade: consulta o
-- prazo do produto e bloqueia a entrada em stock se o produto ja estiver expirado.
-- Grava a operacao comercial em FORNECEDOR_PRODUTO e a movimentacao fisica com
-- tipo 'Entrada' em MOVIMENTACAO_ESTOQUE. Possui SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_compra_fornecedor (
    p_nuit_id      IN NUMBER,
    p_cod_produto  IN NUMBER,
    p_quantidade   IN NUMBER,
    p_loja_id      IN NUMBER
) IS
    v_prazo DATE;
BEGIN
    SAVEPOINT sp_compra_fornecedor;

    IF p_quantidade IS NULL OR p_quantidade <= 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'A quantidade comprada deve ser maior que zero.');
    END IF;

    IF fn_fornecedor_existe(p_nuit_id) = 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'O fornecedor com NUIT ' || p_nuit_id || ' nao existe.');
    END IF;

    IF fn_produto_existe(p_cod_produto) = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'O produto ' || p_cod_produto || ' nao existe.');
    END IF;

    IF fn_loja_existe(p_loja_id) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'A loja ' || p_loja_id || ' nao existe.');
    END IF;

    SELECT prazo_validade INTO v_prazo FROM produto WHERE cod_produto = p_cod_produto;
    IF v_prazo IS NOT NULL AND v_prazo < TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20007, 'O produto ' || p_cod_produto || ' expirou em '
            || TO_CHAR(v_prazo, 'DD/MM/YYYY') || ' e nao pode entrar em stock.');
    END IF;

    INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data)
    VALUES (seq_fornecedor_produto.NEXTVAL, p_nuit_id, p_cod_produto, p_quantidade, SYSDATE);

    INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id)
    VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', SYSDATE, p_loja_id, p_cod_produto, p_quantidade, p_nuit_id);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_compra_fornecedor;
        RAISE;
END pr_registar_compra_fornecedor;
/

-- ---------------------------------------------------------------------
-- 8. VENDAS (TRANSACAO E ITENS)
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_iniciar_venda
-- O QUE FAZ POR COMPLETO:
-- Abre uma nova transacao de venda para um vendedor devidamente habilitado.
-- Valida se o vendedor existe (fn_vendedor_existe), se possui pelo menos uma
-- licenca municipal valida hoje (fn_licenca_valida) e se o seu alvara comercial
-- em DATA_VALIDADE esta em vigor. Gera o ID da transacao com seq_transacao,
-- insere o cabecalho em TRANSACAO com valor_total inicial igual a zero e data atual,
-- e associa todas as licencas validas do vendedor em TRANSACAO_LICENCA para fins
-- de conformidade e auditoria fiscal. Em caso de falha, efetua ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_iniciar_venda (
    p_id_vendedor   IN  NUMBER,
    p_id_transacao  OUT NUMBER
) IS
    v_n NUMBER;
BEGIN
    SAVEPOINT sp_iniciar_venda;

    IF fn_vendedor_existe(p_id_vendedor) = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'O vendedor ' || p_id_vendedor || ' nao existe.');
    END IF;

    IF fn_licenca_valida(p_id_vendedor) = 0 THEN
        RAISE_APPLICATION_ERROR(-20009, 'O vendedor ' || p_id_vendedor || ' nao tem nenhuma licenca valida e nao pode vender.');
    END IF;

    SELECT COUNT(*) INTO v_n
      FROM data_validade
     WHERE id_vendedor = p_id_vendedor
       AND data_emissao <= TRUNC(SYSDATE)
       AND data_validade >= TRUNC(SYSDATE);
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20009, 'O alvara do vendedor ' || p_id_vendedor || ' nao esta valido e ele nao pode vender.');
    END IF;

    SELECT seq_transacao.NEXTVAL INTO p_id_transacao FROM dual;

    INSERT INTO transacao (id_transacao, data, id_vendedor, valor_total)
    VALUES (p_id_transacao, SYSDATE, p_id_vendedor, 0);

    INSERT INTO transacao_licenca (transacao_licenca_id, id_transacao, num_licenca)
    SELECT seq_transacao_licenca.NEXTVAL, p_id_transacao, li.num_licenca
      FROM licenca li, data_validade_licenca dl
     WHERE dl.num_licenca = li.num_licenca
       AND li.id_vendedor = p_id_vendedor
       AND dl.data_emissao <= TRUNC(SYSDATE)
       AND dl.data_validade >= TRUNC(SYSDATE);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_iniciar_venda;
        p_id_transacao := NULL;
        RAISE;
END pr_iniciar_venda;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_adicionar_item_venda
-- O QUE FAZ POR COMPLETO:
-- Adiciona um produto e respetiva quantidade e preco unitario a uma venda aberta.
-- Valida se a venda existe e pertence ao dia corrente (impedindo a alteracao
-- de vendas de dias anteriores), se o produto existe e se quantidade e preco sao
-- positivos. Executa bloqueio concorrente da linha do produto (SELECT ... FOR UPDATE)
-- para evitar vendas simultaneas alem do stock real. Consulta fn_stock_loja na loja
-- do vendedor e bloqueia se o stock for insuficiente. Se o item nao constar na
-- venda, insere em PRODUTO_TRANSACAO; se ja constar, valida se o preco e igual e
-- incrementa a quantidade. O recalculo do valor_total e atualizacao do historico
-- sao tratados automaticamente pelos triggers. Possui SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_adicionar_item_venda (
    p_id_transacao    IN NUMBER,
    p_cod_produto     IN NUMBER,
    p_quantidade      IN NUMBER,
    p_preco_unitario  IN NUMBER
) IS
    v_data      DATE;
    v_loja      NUMBER;
    v_stock     NUMBER;
    v_n         NUMBER;
    v_preco_ant NUMBER;
    v_lock      NUMBER;
BEGIN
    SAVEPOINT sp_adicionar_item;

    BEGIN
        SELECT t.data, v.loja_id
          INTO v_data, v_loja
          FROM transacao t, vendedor v
         WHERE t.id_transacao = p_id_transacao
           AND v.id_vendedor = t.id_vendedor;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20008, 'A venda ' || p_id_transacao || ' nao existe.');
    END;

    IF TRUNC(v_data) < TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20012, 'A venda ' || p_id_transacao || ' e de um dia anterior e ja nao pode ser alterada.');
    END IF;

    IF fn_produto_existe(p_cod_produto) = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'O produto ' || p_cod_produto || ' nao existe.');
    END IF;

    IF p_quantidade IS NULL OR p_quantidade <= 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'A quantidade deve ser maior que zero.');
    END IF;

    IF p_preco_unitario IS NULL OR p_preco_unitario <= 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'O preco unitario deve ser maior que zero.');
    END IF;

    SELECT cod_produto INTO v_lock FROM produto WHERE cod_produto = p_cod_produto FOR UPDATE;

    v_stock := fn_stock_loja(v_loja, p_cod_produto);
    IF p_quantidade > v_stock THEN
        RAISE_APPLICATION_ERROR(-20005, 'Stock insuficiente do produto ' || p_cod_produto
            || ' na loja ' || v_loja || ': pedido ' || p_quantidade || ', disponivel ' || v_stock || '.');
    END IF;

    SELECT COUNT(*) INTO v_n
      FROM produto_transacao
     WHERE id_transacao = p_id_transacao AND cod_produto = p_cod_produto;

    IF v_n = 0 THEN
        INSERT INTO produto_transacao (produto_transacao_id, cod_produto, id_transacao, quantidade, preco_unitario)
        VALUES (seq_produto_transacao.NEXTVAL, p_cod_produto, p_id_transacao, p_quantidade, p_preco_unitario);
    ELSE
        SELECT preco_unitario INTO v_preco_ant
          FROM produto_transacao
         WHERE id_transacao = p_id_transacao AND cod_produto = p_cod_produto;
        IF v_preco_ant <> p_preco_unitario THEN
            RAISE_APPLICATION_ERROR(-20006, 'O produto ' || p_cod_produto || ' ja esta nesta venda com o preco '
                || v_preco_ant || '; o preco nao pode ser diferente.');
        END IF;
        UPDATE produto_transacao
           SET quantidade = quantidade + p_quantidade
         WHERE id_transacao = p_id_transacao AND cod_produto = p_cod_produto;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_adicionar_item;
        RAISE;
END pr_adicionar_item_venda;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_remover_item_venda
-- O QUE FAZ POR COMPLETO:
-- Remove uma linha de produto de uma venda em curso antes do seu fecho.
-- Valida se o produto informado esta de facto presente na venda indicada em
-- PRODUTO_TRANSACAO (lanca erro ORA-20008 caso nao esteja) e elimina a linha.
-- O trigger de sincronizacao recalcula automaticamente o valor total da venda.
-- Possui SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_remover_item_venda (
    p_id_transacao  IN NUMBER,
    p_cod_produto   IN NUMBER
) IS
    v_n NUMBER;
BEGIN
    SAVEPOINT sp_remover_item;

    SELECT COUNT(*) INTO v_n
      FROM produto_transacao
     WHERE id_transacao = p_id_transacao AND cod_produto = p_cod_produto;
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20008, 'O produto ' || p_cod_produto || ' nao esta na venda ' || p_id_transacao || '.');
    END IF;

    DELETE FROM produto_transacao
     WHERE id_transacao = p_id_transacao AND cod_produto = p_cod_produto;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_remover_item;
        RAISE;
END pr_remover_item_venda;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_cancelar_venda
-- O QUE FAZ POR COMPLETO:
-- Cancela e anula integralmente uma venda realizada no dia corrente.
-- Valida a existencia da venda na tabela TRANSACAO e elimina em cascata os itens
-- associados em PRODUTO_TRANSACAO, as licencas vinculadas em TRANSACAO_LICENCA
-- e o cabecalho em TRANSACAO. Os triggers de banco asseguram que vendas de dias
-- anteriores nao possam ser canceladas e restauram saldos/historico se aplicavel.
-- Possui SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_cancelar_venda (
    p_id_transacao IN NUMBER
) IS
    v_n NUMBER;
BEGIN
    SAVEPOINT sp_cancelar_venda;

    SELECT COUNT(*) INTO v_n FROM transacao WHERE id_transacao = p_id_transacao;
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20008, 'A venda ' || p_id_transacao || ' nao existe.');
    END IF;

    DELETE FROM produto_transacao WHERE id_transacao = p_id_transacao;
    DELETE FROM transacao_licenca WHERE id_transacao = p_id_transacao;
    DELETE FROM transacao WHERE id_transacao = p_id_transacao;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_cancelar_venda;
        RAISE;
END pr_cancelar_venda;
/

-- ---------------------------------------------------------------------
-- 9. PERDAS E TRANSFERENCIAS DE ESTOQUE
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_perda
-- O QUE FAZ POR COMPLETO:
-- Regista perdas ou quebras de stock (produtos deteriorados, avariados ou extraviados)
-- numa loja. Valida se a quantidade e positiva (> 0), se o produto e a loja
-- existem, e bloqueia concorrencialmente o produto com SELECT ... FOR UPDATE.
-- Valida via fn_stock_loja se a loja possui stock suficiente para cobrir a perda
-- indicada (nao permite perder mais do que tem em stock). Gera o movimento com
-- tipo 'Perda' em MOVIMENTACAO_ESTOQUE e grava o detalhe na tabela PERDAS,
-- deduzindo o inventario da loja. Possui SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_perda (
    p_cod_produto  IN NUMBER,
    p_loja_id      IN NUMBER,
    p_quantidade   IN NUMBER
) IS
    v_stock    NUMBER;
    v_novo_id  NUMBER;
    v_lock     NUMBER;
BEGIN
    SAVEPOINT sp_registar_perda;

    IF p_quantidade IS NULL OR p_quantidade <= 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'A quantidade perdida deve ser maior que zero.');
    END IF;

    IF fn_produto_existe(p_cod_produto) = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'O produto ' || p_cod_produto || ' nao existe.');
    END IF;

    IF fn_loja_existe(p_loja_id) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'A loja ' || p_loja_id || ' nao existe.');
    END IF;

    SELECT cod_produto INTO v_lock FROM produto WHERE cod_produto = p_cod_produto FOR UPDATE;

    v_stock := fn_stock_loja(p_loja_id, p_cod_produto);
    IF p_quantidade > v_stock THEN
        RAISE_APPLICATION_ERROR(-20005, 'Nao pode perder ' || p_quantidade || ' unidades do produto '
            || p_cod_produto || ': o stock da loja ' || p_loja_id || ' e ' || v_stock || '.');
    END IF;

    SELECT seq_movimentacao_estoque.NEXTVAL INTO v_novo_id FROM dual;

    INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade)
    VALUES (v_novo_id, 'Perda', SYSDATE, p_loja_id, p_cod_produto, p_quantidade);

    INSERT INTO perdas (estoque_id, quantidade) VALUES (v_novo_id, p_quantidade);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_registar_perda;
        RAISE;
END pr_registar_perda;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_transferir_estoque
-- O QUE FAZ POR COMPLETO:
-- Transfere mercadorias entre duas lojas distintas do mercado (operacao de troca
-- ou cedencia direta). Valida se a quantidade e maior que zero, se as lojas de
-- origem e destino sao diferentes e se ambas existem, assim como o produto.
-- Bloqueia o produto com FOR UPDATE e verifica se a loja de origem tem stock
-- suficiente via fn_stock_loja. Regista uma unica movimentacao de estoque com tipo
-- 'Transferencia' em MOVIMENTACAO_ESTOQUE associada a origem e grava os detalhes
-- em TRANSFERENCIA (origem, destino e quantidade). Desta forma, o stock da origem
-- diminui e o do destino aumenta automaticamente. Possui SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_transferir_estoque (
    p_loja_origem   IN NUMBER,
    p_loja_destino  IN NUMBER,
    p_cod_produto   IN NUMBER,
    p_quantidade    IN NUMBER
) IS
    v_stock    NUMBER;
    v_novo_id  NUMBER;
    v_lock     NUMBER;
BEGIN
    SAVEPOINT sp_transferir;

    IF p_quantidade IS NULL OR p_quantidade <= 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'A quantidade a transferir deve ser maior que zero.');
    END IF;

    IF p_loja_origem = p_loja_destino THEN
        RAISE_APPLICATION_ERROR(-20006, 'A loja de origem e a de destino devem ser diferentes.');
    END IF;

    IF fn_loja_existe(p_loja_origem) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'A loja de origem ' || p_loja_origem || ' nao existe.');
    END IF;

    IF fn_loja_existe(p_loja_destino) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'A loja de destino ' || p_loja_destino || ' nao existe.');
    END IF;

    IF fn_produto_existe(p_cod_produto) = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'O produto ' || p_cod_produto || ' nao existe.');
    END IF;

    SELECT cod_produto INTO v_lock FROM produto WHERE cod_produto = p_cod_produto FOR UPDATE;

    v_stock := fn_stock_loja(p_loja_origem, p_cod_produto);
    IF p_quantidade > v_stock THEN
        RAISE_APPLICATION_ERROR(-20005, 'Stock insuficiente para transferir: a loja ' || p_loja_origem
            || ' tem ' || v_stock || ' unidades do produto ' || p_cod_produto || '.');
    END IF;

    SELECT seq_movimentacao_estoque.NEXTVAL INTO v_novo_id FROM dual;

    INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade)
    VALUES (v_novo_id, 'Transferencia', SYSDATE, p_loja_origem, p_cod_produto, p_quantidade);

    INSERT INTO transferencia (estoque_id, loja_origem_id, loja_destino_id, quantidade)
    VALUES (v_novo_id, p_loja_origem, p_loja_destino, p_quantidade);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_transferir;
        RAISE;
END pr_transferir_estoque;
/

-- ---------------------------------------------------------------------
-- 10. INSPECCAO DE UMA LOJA
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_inspecao_loja
-- O QUE FAZ POR COMPLETO:
-- Regista uma fiscalizacao tecnica/sanitaria a uma loja do mercado.
-- Valida a existencia da loja (fn_loja_existe), se o tipo e 'Sanitaria' ou
-- 'Conformidade' e se o resultado e 'Conforme' ou 'Nao conforme'. Se o parecer for
-- 'Nao conforme', exige obrigatoriamente a descricao circunstanciada da anomalia.
-- Gera o registo em INSPECAO com data do sistema, grava o parecer em RESULTADO,
-- insere a descricao em EVENTUAIS (se aplicavel) e atualiza o campo LOJA.inspecao_id
-- para apontar para a fiscalizacao mais recente, refletindo o status nas views.
-- Possui SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_inspecao_loja (
    p_loja_id      IN  NUMBER,
    p_tipo         IN  VARCHAR2,
    p_resultado    IN  VARCHAR2,
    p_descricao    IN  VARCHAR2,
    p_id_inspecao  OUT NUMBER
) IS
BEGIN
    SAVEPOINT sp_registar_inspecao;

    IF fn_loja_existe(p_loja_id) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'A loja ' || p_loja_id || ' nao existe.');
    END IF;

    IF p_tipo IS NULL OR p_tipo NOT IN ('Sanitaria', 'Conformidade') THEN
        RAISE_APPLICATION_ERROR(-20006, 'Tipo de inspeccao invalido (use Sanitaria ou Conformidade).');
    END IF;

    IF p_resultado IS NULL OR p_resultado NOT IN ('Conforme', 'Nao conforme') THEN
        RAISE_APPLICATION_ERROR(-20006, 'Resultado invalido (use Conforme ou Nao conforme).');
    END IF;

    IF p_resultado = 'Nao conforme' AND p_descricao IS NULL THEN
        RAISE_APPLICATION_ERROR(-20006, 'Uma inspeccao Nao conforme precisa de descricao da ocorrencia.');
    END IF;

    SELECT seq_inspecao.NEXTVAL INTO p_id_inspecao FROM dual;

    INSERT INTO inspecao (inspecao_id, data, tipo)
    VALUES (p_id_inspecao, SYSDATE, p_tipo);

    INSERT INTO resultado (inspecao_id, tipo)
    VALUES (p_id_inspecao, p_resultado);

    IF p_descricao IS NOT NULL THEN
        INSERT INTO eventuais (inspecao_id, descricao)
        VALUES (p_id_inspecao, p_descricao);
    END IF;

    UPDATE loja SET inspecao_id = p_id_inspecao WHERE loja_id = p_loja_id;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_registar_inspecao;
        p_id_inspecao := NULL;
        RAISE;
END pr_registar_inspecao_loja;
/

-- ---------------------------------------------------------------------
-- 11. INSPECCAO DE UM PRODUTO
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_inspecao_produto
-- O QUE FAZ POR COMPLETO:
-- Regista uma fiscalizacao de conformidade ou controle sanitario a um produto
-- do mercado, executada pela Administracao. Valida a existencia do produto
-- (fn_produto_existe), os tipos e resultados permitidos, e exige descricao caso
-- o produto seja considerado 'Nao conforme'. Gera o cabecalho em INSPECAO,
-- grava o parecer em RESULTADO, insere a ocorrencia em EVENTUAIS (se informada)
-- e atualiza o campo PRODUTO.inspecao_id para apontar para a fiscalizacao mais
-- recente, impactando as consultas de fiscalizacao. Possui SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_inspecao_produto (
    p_cod_produto  IN  NUMBER,
    p_tipo         IN  VARCHAR2,
    p_resultado    IN  VARCHAR2,
    p_descricao    IN  VARCHAR2,
    p_id_inspecao  OUT NUMBER
) IS
BEGIN
    SAVEPOINT sp_inspecao_produto;

    IF fn_produto_existe(p_cod_produto) = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'O produto ' || p_cod_produto || ' nao existe.');
    END IF;

    IF p_tipo IS NULL OR p_tipo NOT IN ('Sanitaria', 'Conformidade') THEN
        RAISE_APPLICATION_ERROR(-20006, 'Tipo de inspeccao invalido (use Sanitaria ou Conformidade).');
    END IF;

    IF p_resultado IS NULL OR p_resultado NOT IN ('Conforme', 'Nao conforme') THEN
        RAISE_APPLICATION_ERROR(-20006, 'Resultado invalido (use Conforme ou Nao conforme).');
    END IF;

    IF p_resultado = 'Nao conforme' AND p_descricao IS NULL THEN
        RAISE_APPLICATION_ERROR(-20006, 'Uma inspeccao Nao conforme precisa de descricao da ocorrencia.');
    END IF;

    SELECT seq_inspecao.NEXTVAL INTO p_id_inspecao FROM dual;

    INSERT INTO inspecao (inspecao_id, data, tipo)
    VALUES (p_id_inspecao, SYSDATE, p_tipo);

    INSERT INTO resultado (inspecao_id, tipo)
    VALUES (p_id_inspecao, p_resultado);

    IF p_descricao IS NOT NULL THEN
        INSERT INTO eventuais (inspecao_id, descricao)
        VALUES (p_id_inspecao, p_descricao);
    END IF;

    UPDATE produto SET inspecao_id = p_id_inspecao WHERE cod_produto = p_cod_produto;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_inspecao_produto;
        p_id_inspecao := NULL;
        RAISE;
END pr_registar_inspecao_produto;
/

PROMPT Procedures criadas.
SET ECHO ON
