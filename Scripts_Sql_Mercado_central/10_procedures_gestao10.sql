Cl-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 10 - PROCEDURES DE GESTAO (administracao, rotas, parceiros e utilizadores)
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF

-- =====================================================================
-- A. CATEGORIAS E SUBCATEGORIAS
-- =====================================================================

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_categoria
-- O QUE FAZ POR COMPLETO:
-- Cria uma nova categoria de produtos na tabela CATEGORIA. Valida se o nome
-- da categoria foi informado e se nao e composto apenas por espacos. Garante
-- que nao haja duplicacao de categorias com o mesmo nome (comparacao sem
-- diferenciacao de maiusculas/minusculas via UPPER). Gera o identificador unico
-- atraves da sequencia seq_categoria e insere o novo registo na base de dados.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_categoria (
    p_tipo_categoria  IN  VARCHAR2,
    p_categoria_id    OUT NUMBER
) IS
    v_n NUMBER;
BEGIN
    IF p_tipo_categoria IS NULL OR LENGTH(TRIM(p_tipo_categoria)) = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'O nome da categoria e obrigatorio.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM categoria WHERE UPPER(tipo_categoria) = UPPER(TRIM(p_tipo_categoria));
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'A categoria ' || p_tipo_categoria || ' ja existe.');
    END IF;

    SELECT seq_categoria.NEXTVAL INTO p_categoria_id FROM dual;
    INSERT INTO categoria (categoria_id, tipo_categoria)
    VALUES (p_categoria_id, TRIM(p_tipo_categoria));
END pr_registar_categoria;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_subcategoria
-- O QUE FAZ POR COMPLETO:
-- Cadastra uma nova subcategoria vinculada a uma categoria pai existente.
-- Valida se a denominacao da subcategoria foi preenchida, se a categoria pai
-- indicada existe na tabela CATEGORIA e se a subcategoria ja nao se encontra
-- registada. Gera a chave primaria via seq_subcategoria e insere o registo
-- na tabela SUBCATEGORIA com a devida associacao de chave estrangeira.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_subcategoria (
    p_tipo_subcategoria  IN  VARCHAR2,
    p_categoria_id       IN  NUMBER,
    p_subcategoria_id    OUT NUMBER
) IS
    v_n NUMBER;
BEGIN
    IF p_tipo_subcategoria IS NULL OR LENGTH(TRIM(p_tipo_subcategoria)) = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'O nome da subcategoria e obrigatorio.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM categoria WHERE categoria_id = p_categoria_id;
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'A categoria ' || p_categoria_id || ' nao existe.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM subcategoria WHERE UPPER(tipo_subcategoria) = UPPER(TRIM(p_tipo_subcategoria));
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'A subcategoria ' || p_tipo_subcategoria || ' ja existe.');
    END IF;

    SELECT seq_subcategoria.NEXTVAL INTO p_subcategoria_id FROM dual;
    INSERT INTO subcategoria (subcategoria_id, tipo_subcategoria, categoria_id)
    VALUES (p_subcategoria_id, TRIM(p_tipo_subcategoria), p_categoria_id);
END pr_registar_subcategoria;
/

-- =====================================================================
-- B. FORNECEDORES E CERTIFICACOES
-- =====================================================================

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_fornecedor
-- O QUE FAZ POR COMPLETO:
-- Regista um novo fornecedor parceiro no mercado e o seu primeiro contacto
-- telefonico de forma atomica. Valida se o NUIT possui exatamente 9 digitos,
-- se a razao social/nome foi informada, se o contacto telefonico possui 9
-- digitos numericos e assegura que o NUIT ainda nao existe na base de dados
-- (fn_fornecedor_existe). Insere em FORNECEDOR e CONTACTO, com protecao total
-- via SAVEPOINT e ROLLBACK em caso de anomalia.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_fornecedor (
    p_nuit_id   IN NUMBER,
    p_nome      IN VARCHAR2,
    p_telefone  IN VARCHAR2
) IS
    v_n NUMBER;
BEGIN
    SAVEPOINT sp_registar_fornecedor;

    IF p_nuit_id IS NULL OR p_nuit_id < 100000000 OR p_nuit_id > 999999999 THEN
        RAISE_APPLICATION_ERROR(-20006, 'O NUIT do fornecedor deve ter exactamente 9 digitos.');
    END IF;

    IF p_nome IS NULL OR LENGTH(TRIM(p_nome)) = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'O nome do fornecedor e obrigatorio.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM dual WHERE REGEXP_LIKE(p_telefone, '^[0-9]{9}$');
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'O telefone deve ter exactamente 9 digitos.');
    END IF;

    IF fn_fornecedor_existe(p_nuit_id) > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'Ja existe um fornecedor com o NUIT ' || p_nuit_id || '.');
    END IF;

    INSERT INTO fornecedor (nuit_id, nome) VALUES (p_nuit_id, TRIM(p_nome));
    INSERT INTO contacto (nuit_id, nr_telefone) VALUES (p_nuit_id, p_telefone);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_registar_fornecedor;
        RAISE;
END pr_registar_fornecedor;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_adicionar_contacto_fornecedor
-- O QUE FAZ POR COMPLETO:
-- Adiciona um numero de contacto telefonico adicional a um fornecedor ja
-- registado. Valida se o fornecedor existe (fn_fornecedor_existe), confirma o
-- formato numerico obrigatorio de 9 digitos do telefone e impede a duplicacao
-- do mesmo numero para o mesmo fornecedor na tabela CONTACTO.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_adicionar_contacto_fornecedor (
    p_nuit_id   IN NUMBER,
    p_telefone  IN VARCHAR2
) IS
    v_n NUMBER;
BEGIN
    IF fn_fornecedor_existe(p_nuit_id) = 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'O fornecedor com NUIT ' || p_nuit_id || ' nao existe.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM dual WHERE REGEXP_LIKE(p_telefone, '^[0-9]{9}$');
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'O telefone deve ter exactamente 9 digitos.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM contacto WHERE nuit_id = p_nuit_id AND nr_telefone = p_telefone;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'O fornecedor ja tem o contacto ' || p_telefone || '.');
    END IF;

    INSERT INTO contacto (nuit_id, nr_telefone) VALUES (p_nuit_id, p_telefone);
END pr_adicionar_contacto_fornecedor;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_certificacao
-- O QUE FAZ POR COMPLETO:
-- Regista um certificado tecnico (sanitario, biologico ou de qualidade) emitido
-- para um fornecedor, para um produto do catalogo ou compartilhado por ambos.
-- Valida a entidade emissora, exige data de validade futura (>= SYSDATE), exige
-- que pelo menos um dos alvos (fornecedor ou produto) seja informado e valida a
-- existencia do fornecedor (fn_fornecedor_existe) e/ou do produto (fn_produto_existe).
-- Gera a chave primaria via seq_certificacao e grava na tabela CERTIFICACAO.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_certificacao (
    p_entidade         IN  VARCHAR2,
    p_validade         IN  DATE,
    p_nuit_id          IN  NUMBER,
    p_cod_produto      IN  NUMBER,
    p_certificacao_id  OUT NUMBER
) IS
BEGIN
    IF p_entidade IS NULL OR LENGTH(TRIM(p_entidade)) = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'A entidade emissora e obrigatoria.');
    END IF;

    IF p_validade IS NULL OR p_validade < TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20006, 'A certificacao deve ter uma validade que ainda nao expirou.');
    END IF;

    IF p_nuit_id IS NULL AND p_cod_produto IS NULL THEN
        RAISE_APPLICATION_ERROR(-20006, 'Indique o fornecedor e/ou o produto certificado.');
    END IF;

    IF p_nuit_id IS NOT NULL AND fn_fornecedor_existe(p_nuit_id) = 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'O fornecedor com NUIT ' || p_nuit_id || ' nao existe.');
    END IF;

    IF p_cod_produto IS NOT NULL AND fn_produto_existe(p_cod_produto) = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'O produto ' || p_cod_produto || ' nao existe.');
    END IF;

    SELECT seq_certificacao.NEXTVAL INTO p_certificacao_id FROM dual;
    INSERT INTO certificacao (certificacao_id, entidade_emissora, validade, nuit_id, cod_produto)
    VALUES (p_certificacao_id, TRIM(p_entidade), p_validade, p_nuit_id, p_cod_produto);
END pr_registar_certificacao;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_apagar_fornecedor
-- O QUE FAZ POR COMPLETO:
-- Remove um fornecedor do sistema garantindo a integridade historica. Valida se o
-- fornecedor existe e impede a exclusao caso este ja tenha compras registadas na
-- tabela FORNECEDOR_PRODUTO. Gerencia as certificacoes: se for partilhada com um
-- produto, desvincula o fornecedor (nuit_id = NULL) preservando a certificacao do
-- produto; se for exclusiva do fornecedor, remove o registo. Exclui o fornecedor
-- (sendo os contactos eliminados por cascata). Possui SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_apagar_fornecedor (
    p_nuit_id IN NUMBER
) IS
    v_n NUMBER;
BEGIN
    SAVEPOINT sp_apagar_fornecedor;

    IF fn_fornecedor_existe(p_nuit_id) = 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'O fornecedor com NUIT ' || p_nuit_id || ' nao existe.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM fornecedor_produto WHERE nuit_id = p_nuit_id;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'O fornecedor ' || p_nuit_id || ' tem compras registadas e nao pode ser apagado.');
    END IF;

    UPDATE certificacao SET nuit_id = NULL
     WHERE nuit_id = p_nuit_id AND cod_produto IS NOT NULL;

    DELETE FROM certificacao WHERE nuit_id = p_nuit_id AND cod_produto IS NULL;

    DELETE FROM fornecedor WHERE nuit_id = p_nuit_id;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_apagar_fornecedor;
        RAISE;
END pr_apagar_fornecedor;
/

-- =====================================================================
-- C. ROTAS DOS VENDEDORES AMBULANTES
-- =====================================================================

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_registar_rota
-- O QUE FAZ POR COMPLETO:
-- Cria uma nova rota de itinerario comercial para um vendedor ambulante. Valida
-- se o vendedor existe (fn_vendedor_existe) e confirma se o mesmo pertence
-- obrigatoriamente a categoria de vendedor ambulante (tabela VENDEDOR_AMBULANTE).
-- Gera o identificador unico via seq_rota e insere o registo mestre em ROTA.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_registar_rota (
    p_id_vendedor  IN  NUMBER,
    p_rota_id      OUT NUMBER
) IS
    v_n NUMBER;
BEGIN
    IF fn_vendedor_existe(p_id_vendedor) = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'O vendedor ' || p_id_vendedor || ' nao existe.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM vendedor_ambulante WHERE id_vendedor = p_id_vendedor;
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'So os vendedores ambulantes podem ter rotas (o vendedor ' || p_id_vendedor || ' nao e ambulante).');
    END IF;

    SELECT seq_rota.NEXTVAL INTO p_rota_id FROM dual;
    INSERT INTO rota (rota_id, id_vendedor) VALUES (p_rota_id, p_id_vendedor);
END pr_registar_rota;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_adicionar_horario_rota
-- O QUE FAZ POR COMPLETO:
-- Adiciona um horario de funcionamento (dia da semana, hora de inicio e hora
-- de fim) a uma rota existente. Valida a existencia da rota e recupera o vendedor
-- responsavel. Valida se o dia da semana e valido, valida o formato de hora HH:MM
-- (00:00 a 23:59), exige que a hora de fim seja posterior ao inicio e impede
-- sobreposicao de horarios para o mesmo vendedor no mesmo dia da semana (mesmo
-- que os horarios pertençam a rotas distintas). Grava na tabela HORARIO.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_adicionar_horario_rota (
    p_rota_id  IN NUMBER,
    p_dia      IN VARCHAR2,
    p_inicio   IN VARCHAR2,
    p_fim      IN VARCHAR2
) IS
    v_id_vendedor NUMBER;
    v_n           NUMBER;
BEGIN
    BEGIN
        SELECT id_vendedor INTO v_id_vendedor FROM rota WHERE rota_id = p_rota_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20013, 'A rota ' || p_rota_id || ' nao existe.');
    END;

    IF p_dia IS NULL OR p_dia NOT IN ('Segunda', 'Terca', 'Quarta', 'Quinta', 'Sexta', 'Sabado', 'Domingo') THEN
        RAISE_APPLICATION_ERROR(-20006, 'Dia invalido (use Segunda, Terca, Quarta, Quinta, Sexta, Sabado ou Domingo).');
    END IF;

    SELECT COUNT(*) INTO v_n FROM dual
     WHERE REGEXP_LIKE(p_inicio, '^([01][0-9]|2[0-3]):[0-5][0-9]$')
       AND REGEXP_LIKE(p_fim, '^([01][0-9]|2[0-3]):[0-5][0-9]$');
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'As horas devem ter o formato HH:MM (00:00 a 23:59).');
    END IF;

    IF p_fim <= p_inicio THEN
        RAISE_APPLICATION_ERROR(-20006, 'A hora de fim deve ser depois da hora de inicio.');
    END IF;

    SELECT COUNT(*) INTO v_n
      FROM horario h, rota r
     WHERE h.rota_id = r.rota_id
       AND r.id_vendedor = v_id_vendedor
       AND h.dia = p_dia
       AND h.inicio < p_fim
       AND h.fim > p_inicio;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'O vendedor ' || v_id_vendedor || ' ja tem um horario que se sobrepoe na ' || p_dia || '.');
    END IF;

    INSERT INTO horario (rota_id, dia, inicio, fim) VALUES (p_rota_id, p_dia, p_inicio, p_fim);
END pr_adicionar_horario_rota;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_adicionar_ponto_venda
-- O QUE FAZ POR COMPLETO:
-- Adiciona um ponto fisico de paragem ou venda ao percurso de uma rota de
-- ambulante. Valida a existencia da rota na tabela ROTA, valida se a localizacao
-- foi preenchida e impede a duplicacao de pontos com a mesma localizacao na
-- mesma rota. Gera o ID atraves de seq_ponto_venda e insere em PONTO_VENDA.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_adicionar_ponto_venda (
    p_rota_id      IN  NUMBER,
    p_localizacao  IN  VARCHAR2,
    p_ponto_id     OUT NUMBER
) IS
    v_n NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_n FROM rota WHERE rota_id = p_rota_id;
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'A rota ' || p_rota_id || ' nao existe.');
    END IF;

    IF p_localizacao IS NULL OR LENGTH(TRIM(p_localizacao)) = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'A localizacao do ponto de venda e obrigatoria.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM ponto_venda
     WHERE rota_id = p_rota_id AND UPPER(localizacao) = UPPER(TRIM(p_localizacao));
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'A rota ' || p_rota_id || ' ja tem o ponto de venda ' || p_localizacao || '.');
    END IF;

    SELECT seq_ponto_venda.NEXTVAL INTO p_ponto_id FROM dual;
    INSERT INTO ponto_venda (ponto_id, localizacao, rota_id)
    VALUES (p_ponto_id, TRIM(p_localizacao), p_rota_id);
END pr_adicionar_ponto_venda;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_remover_ponto_venda
-- O QUE FAZ POR COMPLETO:
-- Remove um ponto de venda do itinerario de uma rota com base no seu codigo
-- identificador (p_ponto_id). Valida a sua existencia previa na tabela PONTO_VENDA
-- (retornando erro ORA-20013 se nao existir) e elimina o registo.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_remover_ponto_venda (
    p_ponto_id IN NUMBER
) IS
    v_n NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_n FROM ponto_venda WHERE ponto_id = p_ponto_id;
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'O ponto de venda ' || p_ponto_id || ' nao existe.');
    END IF;

    DELETE FROM ponto_venda WHERE ponto_id = p_ponto_id;
END pr_remover_ponto_venda;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_apagar_rota
-- O QUE FAZ POR COMPLETO:
-- Exclui uma rota completa de um vendedor ambulante. Valida a existencia da rota
-- em ROTA, remove todos os pontos de paragem associados em PONTO_VENDA e elimina
-- o registo mestre da rota (sendo os horarios apagados automaticamente por cascata).
-- Possui protecao transacional com SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_apagar_rota (
    p_rota_id IN NUMBER
) IS
    v_n NUMBER;
BEGIN
    SAVEPOINT sp_apagar_rota;

    SELECT COUNT(*) INTO v_n FROM rota WHERE rota_id = p_rota_id;
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'A rota ' || p_rota_id || ' nao existe.');
    END IF;

    DELETE FROM ponto_venda WHERE rota_id = p_rota_id;
    DELETE FROM rota WHERE rota_id = p_rota_id;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_apagar_rota;
        RAISE;
END pr_apagar_rota;
/

-- =====================================================================
-- D. GESTAO DE VENDEDORES, LICENCAS, LOJAS E PASSWORDS
-- =====================================================================

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_transferir_vendedor
-- O QUE FAZ POR COMPLETO:
-- Transfere a vinculacao de um vendedor para uma nova loja do mercado. Valida
-- se o vendedor e a nova loja existem, impede transferencia para a mesma loja
-- em que o vendedor ja atua e proibe terminantemente a transferencia caso o
-- vendedor ja possua vendas registadas (uma vez que as vendas movimentam o stock
-- da loja do vendedor e a alteracao violaria a rastreabilidade historica).
-- Atualiza o campo loja_id na tabela VENDEDOR.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_transferir_vendedor (
    p_id_vendedor   IN NUMBER,
    p_nova_loja_id  IN NUMBER
) IS
    v_loja_actual NUMBER;
    v_n           NUMBER;
BEGIN
    BEGIN
        SELECT loja_id INTO v_loja_actual FROM vendedor WHERE id_vendedor = p_id_vendedor;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20003, 'O vendedor ' || p_id_vendedor || ' nao existe.');
    END;

    IF fn_loja_existe(p_nova_loja_id) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'A loja ' || p_nova_loja_id || ' nao existe.');
    END IF;

    IF v_loja_actual = p_nova_loja_id THEN
        RAISE_APPLICATION_ERROR(-20006, 'O vendedor ja pertence a loja ' || p_nova_loja_id || '.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM transacao WHERE id_vendedor = p_id_vendedor;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'O vendedor ' || p_id_vendedor || ' ja tem vendas na loja ' || v_loja_actual
            || ' e nao pode mudar de loja (o stock dessas vendas e da loja ' || v_loja_actual || ').');
    END IF;

    UPDATE vendedor SET loja_id = p_nova_loja_id WHERE id_vendedor = p_id_vendedor;
END pr_transferir_vendedor;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_apagar_vendedor
-- O QUE FAZ POR COMPLETO:
-- Remove um vendedor que tenha sido cadastrado por engano e que nunca tenha
-- realizado vendas nem movimentado estoque. Valida a existencia do vendedor e
-- bloqueia a eliminacao se houver registos em TRANSACAO ou ESTOQUE_VENDEDOR.
-- Remove pontos de venda, rotas, especializacoes de ambulante e licencas, e apaga
-- o registo mestre em VENDEDOR (sendo registo biográfico, alvará e vigência apagados
-- em cascata). Possui controle com SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_apagar_vendedor (
    p_id_vendedor IN NUMBER
) IS
    v_n NUMBER;
BEGIN
    SAVEPOINT sp_apagar_vendedor;

    IF fn_vendedor_existe(p_id_vendedor) = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'O vendedor ' || p_id_vendedor || ' nao existe.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM transacao WHERE id_vendedor = p_id_vendedor;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'O vendedor ' || p_id_vendedor || ' tem vendas registadas e nao pode ser apagado.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM estoque_vendedor WHERE id_vendedor = p_id_vendedor;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'O vendedor ' || p_id_vendedor || ' tem movimentos de estoque e nao pode ser apagado.');
    END IF;

    DELETE FROM ponto_venda WHERE rota_id IN (SELECT rota_id FROM rota WHERE id_vendedor = p_id_vendedor);
    DELETE FROM rota WHERE id_vendedor = p_id_vendedor;
    DELETE FROM vendedor_ambulante WHERE id_vendedor = p_id_vendedor;
    DELETE FROM licenca WHERE id_vendedor = p_id_vendedor;
    DELETE FROM vendedor WHERE id_vendedor = p_id_vendedor;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_apagar_vendedor;
        RAISE;
END pr_apagar_vendedor;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_renovar_licenca
-- O QUE FAZ POR COMPLETO:
-- Prorroga o periodo de vigencia de uma licenca municipal existente de um
-- vendedor. Valida a existencia da licenca na tabela DATA_VALIDADE_LICENCA,
-- exige que a nova data de validade seja estritamente posterior a validade atual
-- e valida se a nova data nao se encontra ja expirada na data de hoje (< SYSDATE).
-- Atualiza a data de validade na tabela DATA_VALIDADE_LICENCA.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_renovar_licenca (
    p_num_licenca    IN NUMBER,
    p_nova_validade  IN DATE
) IS
    v_validade_actual DATE;
BEGIN
    BEGIN
        SELECT data_validade INTO v_validade_actual
          FROM data_validade_licenca WHERE num_licenca = p_num_licenca;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20013, 'A licenca ' || p_num_licenca || ' nao existe.');
    END;

    IF p_nova_validade IS NULL OR p_nova_validade <= v_validade_actual THEN
        RAISE_APPLICATION_ERROR(-20006, 'A nova validade deve ser posterior a validade actual ('
            || TO_CHAR(v_validade_actual, 'DD/MM/YYYY') || ').');
    END IF;

    IF p_nova_validade < TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20006, 'A nova validade ja passou: a licenca continuaria expirada.');
    END IF;

    UPDATE data_validade_licenca SET data_validade = p_nova_validade
     WHERE num_licenca = p_num_licenca;
END pr_renovar_licenca;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_apagar_loja
-- O QUE FAZ POR COMPLETO:
-- Remove uma loja fisica e o respetivo utilizador associado de forma atomica.
-- Valida a existencia da loja, recupera o utilizador e bloqueia a operacao caso
-- a loja tenha recebido transferencias de outras lojas, tenha vendedores vinculados
-- ou possua movimentos de estoque (protegido pelo trigger trg_loja_bd).
-- Elimina o registo em LOJA e em seguida em USERS, garantindo integridade com
-- SAVEPOINT e ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_apagar_loja (
    p_loja_id IN NUMBER
) IS
    v_user_id NUMBER;
    v_n       NUMBER;
BEGIN
    SAVEPOINT sp_apagar_loja;

    BEGIN
        SELECT user_id INTO v_user_id FROM loja WHERE loja_id = p_loja_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20002, 'A loja ' || p_loja_id || ' nao existe.');
    END;

    SELECT COUNT(*) INTO v_n FROM transferencia WHERE loja_destino_id = p_loja_id;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'A loja ' || p_loja_id || ' recebeu transferencias de estoque e nao pode ser apagada.');
    END IF;

    DELETE FROM loja WHERE loja_id = p_loja_id;
    DELETE FROM users WHERE user_id = v_user_id;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_apagar_loja;
        RAISE;
END pr_apagar_loja;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_editar_user
-- O QUE FAZ POR COMPLETO:
-- Permite ao Administrador atualizar o nome de utilizador e/ou a palavra-passe
-- de uma conta de utilizador. Valida a existencia do utilizador na tabela USERS,
-- garante que o nome nao fique em branco e valida a unicidade do novo nome
-- contra outras contas existentes. Atualiza a tabela USERS (sendo a regra de
-- tamanho minimo da palavra-passe verificada automaticamente por trigger).
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_editar_user (
    p_user_id   IN NUMBER,
    p_nome      IN VARCHAR2,
    p_password  IN VARCHAR2
) IS
    v_n NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_n FROM users WHERE user_id = p_user_id;
    IF v_n = 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'O user ' || p_user_id || ' nao existe.');
    END IF;

    IF p_nome IS NOT NULL AND LENGTH(TRIM(p_nome)) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20006, 'O nome do user nao pode ficar vazio.');
    END IF;

    IF p_nome IS NOT NULL THEN
        SELECT COUNT(*) INTO v_n FROM users WHERE nome = TRIM(p_nome) AND user_id <> p_user_id;
        IF v_n > 0 THEN
            RAISE_APPLICATION_ERROR(-20010, 'Ja existe um utilizador com o nome ' || p_nome || '.');
        END IF;
    END IF;

    UPDATE users
       SET nome = NVL(TRIM(p_nome), nome),
           password = NVL(p_password, password)
     WHERE user_id = p_user_id;
END pr_editar_user;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: pr_mudar_password
-- O QUE FAZ POR COMPLETO:
-- Permite ao proprio utilizador alterar a sua palavra-passe de acesso. Valida
-- a existencia do utilizador, confirma se a palavra-passe antiga fornecida coincide
-- com a senha atualmente armazenada na tabela USERS e exige que a nova palavra-passe
-- seja diferente da atual. Atualiza o campo password em USERS (com validacao de
-- seguranca minima delegada ao trigger trg_users_bu_password).
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_mudar_password (
    p_user_id         IN NUMBER,
    p_password_antiga IN VARCHAR2,
    p_password_nova   IN VARCHAR2
) IS
    v_actual users.password%TYPE;
BEGIN
    BEGIN
        SELECT password INTO v_actual FROM users WHERE user_id = p_user_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20001, 'O user ' || p_user_id || ' nao existe.');
    END;

    IF p_password_antiga IS NULL OR v_actual <> p_password_antiga THEN
        RAISE_APPLICATION_ERROR(-20001, 'A password actual esta incorrecta.');
    END IF;

    IF p_password_nova = p_password_antiga THEN
        RAISE_APPLICATION_ERROR(-20006, 'A nova password deve ser diferente da actual.');
    END IF;

    UPDATE users SET password = p_password_nova WHERE user_id = p_user_id;
END pr_mudar_password;
/

PROMPT Procedures de gestao criadas.
SET ECHO ON
