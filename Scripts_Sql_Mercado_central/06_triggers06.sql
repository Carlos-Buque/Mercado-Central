-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 06 - TRIGGERS (regras de integridade e automacoes do banco de dados)
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF

-- =====================================================================
-- 1. USERS (UTILIZADORES)
-- =====================================================================

-- ---------------------------------------------------------------------
-- TRIGGER: trg_users_bi
-- O QUE FAZ POR COMPLETO:
-- Executado antes de inserir um novo utilizador na tabela USERS. Atribui
-- automaticamente o proximo identificador da sequencia seq_users se user_id
-- nao for fornecido, aplica TRIM no nome de utilizador para eliminar espacos
-- em branco acidentais e valida a regra de seguranca da palavra-passe, exigindo
-- um comprimento minimo obrigatorio de 6 caracteres (erro ORA-20011).
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_users_bi
BEFORE INSERT ON USERS
FOR EACH ROW
BEGIN
    IF :NEW.user_id IS NULL THEN
        SELECT seq_users.NEXTVAL INTO :NEW.user_id FROM dual;
    END IF;

    :NEW.nome := TRIM(:NEW.nome);

    IF :NEW.password IS NULL OR LENGTH(:NEW.password) < 6 THEN
        RAISE_APPLICATION_ERROR(-20011, 'A password deve ter pelo menos 6 caracteres.');
    END IF;
END trg_users_bi;
/

-- ---------------------------------------------------------------------
-- TRIGGER: trg_users_bu_tipo
-- O QUE FAZ POR COMPLETO:
-- Executado antes de atualizar o tipo de perfil de um utilizador na tabela USERS.
-- Impede que um utilizador que atualmente seja responsavel por uma loja fisica
-- (registado na tabela LOJA) tenha o seu perfil alterado para 'Adm'. Desta forma,
-- evita conflitos de regras de negocio e impede que operadores com loja propria
-- passem a exercer funcoes de fiscalizacao global.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_users_bu_tipo
BEFORE UPDATE OF tipo_user ON USERS
FOR EACH ROW
DECLARE
    v_n NUMBER;
BEGIN
    IF :NEW.tipo_user = 'Adm' THEN
        SELECT COUNT(*) INTO v_n FROM loja WHERE user_id = :OLD.user_id;
        IF v_n > 0 THEN
            RAISE_APPLICATION_ERROR(-20011, 'O user ' || :OLD.nome || ' gere uma loja e nao pode passar a Adm.');
        END IF;
    END IF;
END trg_users_bu_tipo;
/

-- ---------------------------------------------------------------------
-- TRIGGER: trg_users_bd
-- O QUE FAZ POR COMPLETO:
-- Executado antes de eliminar um utilizador da tabela USERS. Verifica se o
-- utilizador possui uma loja fisica associada na tabela LOJA. Se possuir,
-- bloqueia a operacao (erro ORA-20012) e exige que a loja seja previamente
-- eliminada ou transferida para outro responsavel, impedindo lojas orfas.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_users_bd
BEFORE DELETE ON USERS
FOR EACH ROW
DECLARE
    v_n NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_n FROM loja WHERE user_id = :OLD.user_id;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'O user ' || :OLD.nome || ' tem uma loja associada: apague (ou transfira) a loja primeiro.');
    END IF;
END trg_users_bd;
/

-- =====================================================================
-- 2. LOJA
-- =====================================================================

-- ---------------------------------------------------------------------
-- TRIGGER: trg_loja_valida_user
-- O QUE FAZ POR COMPLETO:
-- Executado antes de inserir ou atualizar o user_id na tabela LOJA. Consulta
-- a tabela USERS e valida se o perfil do utilizador atribuido e estritamente
-- 'Loja'. Lanca erro ORA-20011 caso o utilizador seja Administrador ('Adm') ou
-- caso o utilizador nao exista, assegurando que Administradores nunca gerem lojas.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_loja_valida_user
BEFORE INSERT OR UPDATE OF user_id ON LOJA
FOR EACH ROW
DECLARE
    v_tipo USERS.tipo_user%TYPE;
BEGIN
    SELECT tipo_user INTO v_tipo FROM users WHERE user_id = :NEW.user_id;

    IF v_tipo <> 'Loja' THEN
        RAISE_APPLICATION_ERROR(-20011, 'O user ' || :NEW.user_id || ' e do tipo ' || v_tipo || ': so users do tipo Loja podem ter loja.');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20011, 'O user ' || :NEW.user_id || ' nao existe.');
END trg_loja_valida_user;
/

-- ---------------------------------------------------------------------
-- TRIGGER: trg_loja_bd
-- O QUE FAZ POR COMPLETO:
-- Executado antes de apagar uma loja da tabela LOJA. Protege a integridade
-- estrutural do mercado central: proibe a eliminacao se a loja tiver vendedores
-- vinculados na tabela VENDEDOR ou se ja tiver movimentacoes de stock registadas
-- na tabela MOVIMENTACAO_ESTOQUE (erro ORA-20012).
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_loja_bd
BEFORE DELETE ON LOJA
FOR EACH ROW
DECLARE
    v_n NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_n FROM vendedor WHERE loja_id = :OLD.loja_id;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'A loja ' || :OLD.loja_id || ' tem vendedor atribuido e nao pode ser apagada.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM movimentacao_estoque WHERE loja_id = :OLD.loja_id;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'A loja ' || :OLD.loja_id || ' tem movimentos de estoque e nao pode ser apagada.');
    END IF;
END trg_loja_bd;
/

-- =====================================================================
-- 3. PRODUTO
-- =====================================================================

-- ---------------------------------------------------------------------
-- TRIGGER: trg_produto_bd
-- O QUE FAZ POR COMPLETO:
-- Executado antes de excluir um produto da tabela PRODUTO. Preserva o historico
-- comercial e contabil do mercado: impede a remocao de artigos que ja tenham
-- sido vendidos (tabela PRODUTO_TRANSACAO), que tenham compras a fornecedores
-- cadastradas (FORNECEDOR_PRODUTO) ou que possuam movimentos fisicos de stock
-- (MOVIMENTACAO_ESTOQUE). Lanca erro ORA-20012 caso haja historico ativo.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_produto_bd
BEFORE DELETE ON PRODUTO
FOR EACH ROW
DECLARE
    v_n NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_n FROM produto_transacao WHERE cod_produto = :OLD.cod_produto;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'O produto ' || :OLD.cod_produto || ' ja foi vendido e nao pode ser apagado.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM fornecedor_produto WHERE cod_produto = :OLD.cod_produto;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'O produto ' || :OLD.cod_produto || ' tem compras a fornecedores registadas e nao pode ser apagado.');
    END IF;

    SELECT COUNT(*) INTO v_n FROM movimentacao_estoque WHERE cod_produto = :OLD.cod_produto;
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'O produto ' || :OLD.cod_produto || ' tem movimentos de estoque e nao pode ser apagado.');
    END IF;
END trg_produto_bd;
/

-- =====================================================================
-- 4. VENDAS E ITENS DE TRANSACAO
-- =====================================================================

-- ---------------------------------------------------------------------
-- TRIGGER: trg_transacao_bd
-- O QUE FAZ POR COMPLETO:
-- Executado antes de apagar uma transacao de venda da tabela TRANSACAO.
-- Garante o principio contabil de fecho diario imutavel: proibe o cancelamento
-- ou eliminacao de qualquer venda realizada em datas anteriores ao dia de hoje
-- (TRUNC(data) < TRUNC(SYSDATE)), lancando erro ORA-20012.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_transacao_bd
BEFORE DELETE ON TRANSACAO
FOR EACH ROW
BEGIN
    IF TRUNC(:OLD.data) < TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20012, 'A venda ' || :OLD.id_transacao || ' e de um dia anterior e nao pode ser apagada.');
    END IF;
END trg_transacao_bd;
/

-- ---------------------------------------------------------------------
-- TRIGGER: trg_pt_valida
-- O QUE FAZ POR COMPLETO:
-- Executado antes de qualquer insercao, atualizacao ou exclusao em PRODUTO_TRANSACAO.
-- Ao inserir ou modificar o produto: consulta o prazo de validade em PRODUTO e
-- impede a venda de mercadorias expiradas (erro ORA-20007). Ao atualizar ou apagar
-- itens: verifica a data da venda mestre e bloqueia alteracoes retroativas caso a
-- venda seja de um dia anterior (erro ORA-20012).
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_pt_valida
BEFORE INSERT OR UPDATE OR DELETE ON PRODUTO_TRANSACAO
FOR EACH ROW
DECLARE
    v_prazo DATE;
    v_data  DATE;
BEGIN
    IF INSERTING OR (UPDATING AND :NEW.cod_produto <> :OLD.cod_produto) THEN
        BEGIN
            SELECT prazo_validade INTO v_prazo FROM produto WHERE cod_produto = :NEW.cod_produto;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20004, 'O produto ' || :NEW.cod_produto || ' nao existe.');
        END;

        IF v_prazo IS NOT NULL AND v_prazo < TRUNC(SYSDATE) THEN
            RAISE_APPLICATION_ERROR(-20007, 'O produto ' || :NEW.cod_produto || ' expirou em '
                || TO_CHAR(v_prazo, 'DD/MM/YYYY') || ' e nao pode ser vendido.');
        END IF;
    END IF;

    IF UPDATING OR DELETING THEN
        SELECT data INTO v_data FROM transacao WHERE id_transacao = :OLD.id_transacao;
        IF TRUNC(v_data) < TRUNC(SYSDATE) THEN
            RAISE_APPLICATION_ERROR(-20012, 'A venda ' || :OLD.id_transacao || ' e de um dia anterior e ja nao pode ser alterada.');
        END IF;
    END IF;
END trg_pt_valida;
/

-- ---------------------------------------------------------------------
-- TRIGGER: trg_pt_sincroniza
-- O QUE FAZ POR COMPLETO:
-- Executado apos inserir, atualizar ou apagar linhas em PRODUTO_TRANSACAO.
-- Mantem o banco de dados perfeitamente sincronizado sem exigir comandos manuais
-- da aplicacao:
--   - No INSERT: soma o subtotal no valor_total de TRANSACAO, grava o item na
--     tabela HISTORICO do vendedor e vincula o produto em PRODUTOS_VENDIDOS.
--   - No UPDATE: ajusta a diferenca no valor_total da venda, atualiza a quantidade
--     e preco em HISTORICO e reflete eventual troca de produto em PRODUTOS_VENDIDOS.
--   - No DELETE: deduz o valor do item de valor_total em TRANSACAO e remove a
--     referencia do produto na tabela PRODUTOS_VENDIDOS.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_pt_sincroniza
AFTER INSERT OR UPDATE OR DELETE ON PRODUTO_TRANSACAO
FOR EACH ROW
DECLARE
    v_id_vendedor NUMBER;
BEGIN
    IF INSERTING THEN
        SELECT id_vendedor INTO v_id_vendedor
          FROM transacao WHERE id_transacao = :NEW.id_transacao;

        UPDATE transacao
           SET valor_total = valor_total + (:NEW.quantidade * :NEW.preco_unitario)
         WHERE id_transacao = :NEW.id_transacao;

        INSERT INTO historico (id_vendedor, produto_transacao_id, quantidade, valor_unitario)
        VALUES (v_id_vendedor, :NEW.produto_transacao_id, :NEW.quantidade, :NEW.preco_unitario);

        INSERT INTO produtos_vendidos (id_transacao, cod_produto)
        VALUES (:NEW.id_transacao, :NEW.cod_produto);

    ELSIF UPDATING THEN
        UPDATE transacao
           SET valor_total = valor_total
                           - (:OLD.quantidade * :OLD.preco_unitario)
                           + (:NEW.quantidade * :NEW.preco_unitario)
         WHERE id_transacao = :NEW.id_transacao;

        UPDATE historico
           SET quantidade = :NEW.quantidade,
               valor_unitario = :NEW.preco_unitario
         WHERE produto_transacao_id = :NEW.produto_transacao_id;

        IF :NEW.cod_produto <> :OLD.cod_produto THEN
            UPDATE produtos_vendidos
               SET cod_produto = :NEW.cod_produto
             WHERE id_transacao = :OLD.id_transacao
               AND cod_produto = :OLD.cod_produto;
        END IF;

    ELSIF DELETING THEN
        UPDATE transacao
           SET valor_total = valor_total - (:OLD.quantidade * :OLD.preco_unitario)
         WHERE id_transacao = :OLD.id_transacao;

        DELETE FROM produtos_vendidos
         WHERE id_transacao = :OLD.id_transacao
           AND cod_produto = :OLD.cod_produto;
    END IF;
END trg_pt_sincroniza;
/

PROMPT Triggers criados.
SET ECHO ON
