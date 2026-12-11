-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 04 - FUNCOES (regras de consulta e validacoes do sistema)
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF

-- ---------------------------------------------------------------------
-- 1. VALIDACAO DE EXISTENCIA DE LOJA
-- ---------------------------------------------------------------------
-- FUNCAO: fn_loja_existe
-- O QUE FAZ POR COMPLETO:
-- Verifica se uma determinada loja existe na tabela LOJA atraves do seu
-- identificador (p_loja_id). Devolve 1 se a loja existir na base de dados
-- ou 0 caso nao seja encontrada. E utilizada como funcao utilitaria por diversas
-- procedures e triggers para assegurar a integridade referencial antes de
-- registar vendedores, compras a fornecedores, transferencias ou inspecoes.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_loja_existe (p_loja_id IN NUMBER) RETURN NUMBER IS
    v_n NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_n FROM loja WHERE loja_id = p_loja_id;
    RETURN v_n;
END fn_loja_existe;
/

-- ---------------------------------------------------------------------
-- 2. VALIDACAO DE EXISTENCIA DE VENDEDOR
-- ---------------------------------------------------------------------
-- FUNCAO: fn_vendedor_existe
-- O QUE FAZ POR COMPLETO:
-- Verifica se um vendedor se encontra registado na tabela VENDEDOR com base
-- no seu identificador unico (p_id_vendedor). Retorna 1 se o vendedor existir
-- e 0 caso contrario. E amplamente utilizada para validar a titularidade antes
-- da emissao de licencas municipais, abertura de transacoes de venda, associacao
-- de rotas de venda ambulante ou transferencias de loja.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_vendedor_existe (p_id_vendedor IN NUMBER) RETURN NUMBER IS
    v_n NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_n FROM vendedor WHERE id_vendedor = p_id_vendedor;
    RETURN v_n;
END fn_vendedor_existe;
/

-- ---------------------------------------------------------------------
-- 3. VALIDACAO DE EXISTENCIA DE PRODUTO
-- ---------------------------------------------------------------------
-- FUNCAO: fn_produto_existe
-- O QUE FAZ POR COMPLETO:
-- Consulta a tabela PRODUTO para apurar se um codigo de produto (p_cod_produto)
-- consta no catalogo oficial do mercado. Retorna 1 caso exista e 0 caso nao exista.
-- Garante a consistencia dos dados antes de executar entradas de compras a
-- fornecedores, saidas por venda, registo de quebras/perdas, transferencias
-- entre lojas ou inspecoes tecnicas de qualidade.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_produto_existe (p_cod_produto IN NUMBER) RETURN NUMBER IS
    v_n NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_n FROM produto WHERE cod_produto = p_cod_produto;
    RETURN v_n;
END fn_produto_existe;
/

-- ---------------------------------------------------------------------
-- 4. VALIDACAO DE EXISTENCIA DE FORNECEDOR
-- ---------------------------------------------------------------------
-- FUNCAO: fn_fornecedor_existe
-- O QUE FAZ POR COMPLETO:
-- Verifica a existencia de um fornecedor na tabela FORNECEDOR atraves do seu
-- NUIT (p_nuit_id). Devolve 1 se o fornecedor estiver previamente homologado e
-- cadastrado, ou 0 se nao for localizado. Impede que entradas de stock por compra
-- ou atribuicao de certificados sejam efetuadas para fornecedores desconhecidos.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_fornecedor_existe (p_nuit_id IN NUMBER) RETURN NUMBER IS
    v_n NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_n FROM fornecedor WHERE nuit_id = p_nuit_id;
    RETURN v_n;
END fn_fornecedor_existe;
/

-- ---------------------------------------------------------------------
-- 5. VERIFICACAO DE LICENCA VALIDA DO VENDEDOR
-- ---------------------------------------------------------------------
-- FUNCAO: fn_licenca_valida
-- O QUE FAZ POR COMPLETO:
-- Contabiliza a quantidade de licencas municipais ativas e validas que um
-- determinado vendedor possui no dia corrente (TRUNC(SYSDATE)). Realiza a juncao
-- entre as tabelas LICENCA e DATA_VALIDADE_LICENCA, garantindo que a data de
-- emissao ja ocorreu (data_emissao <= SYSDATE) e a data de validade nao expirou
-- (data_validade >= SYSDATE). Um retorno maior que 0 habilita o vendedor a vender;
-- retorno igual a 0 bloqueia qualquer tentativa de abertura de venda no mercado.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_licenca_valida (p_id_vendedor IN NUMBER) RETURN NUMBER IS
    v_n NUMBER;
BEGIN
    SELECT COUNT(*)
      INTO v_n
      FROM licenca li, data_validade_licenca dl
     WHERE dl.num_licenca = li.num_licenca
       AND li.id_vendedor = p_id_vendedor
       AND dl.data_emissao <= TRUNC(SYSDATE)
       AND dl.data_validade >= TRUNC(SYSDATE);
    RETURN v_n;
END fn_licenca_valida;
/

-- ---------------------------------------------------------------------
-- 6. CALCULO DE STOCK DISPONIVEL DE UM PRODUTO NUMA LOJA
-- ---------------------------------------------------------------------
-- FUNCAO: fn_stock_loja
-- O QUE FAZ POR COMPLETO:
-- Calcula dinamicamente o saldo fisico atual de stock de determinado produto
-- (p_cod_produto) existente numa loja especifica (p_loja_id). Consulta a view
-- vw_movimentos_loja e computa a soma algebrica dos movimentos (multiplicando
-- a quantidade pelo seu sentido: +1 para Entradas e Transferencias Recebidas;
-- -1 para Vendas, Perdas e Transferencias Enviadas). Devolve o saldo liquido
-- disponivel (ou 0 se nao houver movimentacao previa).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_stock_loja (p_loja_id IN NUMBER, p_cod_produto IN NUMBER) RETURN NUMBER IS
    v_stock NUMBER;
BEGIN
    SELECT NVL(SUM(sentido * quantidade), 0)
      INTO v_stock
      FROM vw_movimentos_loja
     WHERE loja_id = p_loja_id
       AND cod_produto = p_cod_produto;
    RETURN v_stock;
END fn_stock_loja;
/

-- ---------------------------------------------------------------------
-- 7. CALCULO DO VALOR TOTAL DE UMA VENDA
-- ---------------------------------------------------------------------
-- FUNCAO: fn_total_venda
-- O QUE FAZ POR COMPLETO:
-- Calcula o somatorio financeiro de uma transacao de venda a partir dos seus
-- itens individuais na tabela PRODUTO_TRANSACAO. Multiplica a quantidade pelo
-- preco unitario de cada linha associada ao identificador da venda (p_id_transacao)
-- e devolve o valor monetario total resultante (retornando 0 caso a venda ainda
-- nao possua itens registados).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_total_venda (p_id_transacao IN NUMBER) RETURN NUMBER IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(quantidade * preco_unitario), 0)
      INTO v_total
      FROM produto_transacao
     WHERE id_transacao = p_id_transacao;
    RETURN v_total;
END fn_total_venda;
/

PROMPT Funcoes criadas.
SET ECHO ON
