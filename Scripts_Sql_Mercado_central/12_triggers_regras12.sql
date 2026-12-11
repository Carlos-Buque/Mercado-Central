-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 12 - TRIGGERS DE REGRAS ADICIONAIS (contratos temporarios e seguranca de senhas)
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF

-- ---------------------------------------------------------------------
-- 1. VALIDACAO DE CONTRATO DE VENDEDOR TEMPORARIO
-- ---------------------------------------------------------------------
-- TRIGGER: trg_transacao_valida_vendedor
-- O QUE FAZ POR COMPLETO:
-- Executado antes de inserir uma nova venda na tabela TRANSACAO. Verifica se
-- o vendedor possui registo na tabela DATA_FIM (caracteristica exclusiva de
-- vendedores temporarios). Se possuir, valida se a transacao ocorre estritamente
-- durante o periodo de vigencia do contrato (data_inicio <= SYSDATE e data_fim >= SYSDATE).
-- Caso o contrato ja tenha terminado ou ainda nao tenha iniciado, bloqueia a
-- criacao da venda com erro ORA-20014. Vendedores fixos e ambulantes nao possuem
-- registo em DATA_FIM, operando normalmente.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_transacao_valida_vendedor
BEFORE INSERT ON TRANSACAO
FOR EACH ROW
DECLARE
    v_n NUMBER;
BEGIN
    SELECT COUNT(*)
      INTO v_n
      FROM data_fim
     WHERE id_vendedor = :NEW.id_vendedor
       AND (data_fim < TRUNC(SYSDATE) OR data_inicio > TRUNC(SYSDATE));

    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20014, 'O contrato do vendedor temporario ' || :NEW.id_vendedor
            || ' nao esta em vigor (terminou ou ainda nao comecou) e nao pode vender.');
    END IF;
END trg_transacao_valida_vendedor;
/

-- ---------------------------------------------------------------------
-- 2. POLITICA DE SEGURANCA NA ALTERACAO DE PASSWORD
-- ---------------------------------------------------------------------
-- TRIGGER: trg_users_bu_password
-- O QUE FAZ POR COMPLETO:
-- Executado antes de atualizar a coluna password na tabela USERS. Assegura
-- que a politica de seguranca seja mantida durante a redefinicao de senhas,
-- exigindo que a nova palavra-passe tenha obrigatoriamente pelo menos 6
-- caracteres e nao seja nula (erro ORA-20011). Complementa o trigger trg_users_bi
-- (que atua exclusivamente durante o INSERT).
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_users_bu_password
BEFORE UPDATE OF password ON USERS
FOR EACH ROW
BEGIN
    IF :NEW.password IS NULL OR LENGTH(:NEW.password) < 6 THEN
        RAISE_APPLICATION_ERROR(-20011, 'A password deve ter pelo menos 6 caracteres.');
    END IF;
END trg_users_bu_password;
/

PROMPT Triggers de regras criados.
SET ECHO ON
