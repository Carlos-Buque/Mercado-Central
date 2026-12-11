-- =====================================================================
-- ALTERACOES AO MODELO USADAS PELO FRONTEND  (NAO TESTADO NO ORACLE)
-- Executar depois dos scripts 01 a 11. Rever com o grupo antes de aplicar.
--
-- 1) Uma loja pode ter VARIOS vendedores (hoje UNIQUE(loja_id) impede).
-- 2) A movimentacao de estoque passa a guardar PRODUTO, QUANTIDADE e FORNECEDOR
--    (hoje so guarda tipo, data e loja, por isso nao diz o que entrou/saiu).
-- 3) O stock passa a ser calculado POR LOJA.
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF

-- ---------------------------------------------------------------------
-- 1) varios vendedores por loja
-- ---------------------------------------------------------------------
ALTER TABLE VENDEDOR DROP CONSTRAINT uq_vendedor_loja;
CREATE INDEX ix_vendedor_loja ON VENDEDOR (loja_id);
-- Depois, em 09_procedures_gestao.sql, remover o teste "a loja ja tem um vendedor"
-- de pr_registar_vendedor e de pr_transferir_vendedor.

-- ---------------------------------------------------------------------
-- 2) movimentacao com produto, quantidade e fornecedor
-- ---------------------------------------------------------------------
ALTER TABLE MOVIMENTACAO_ESTOQUE ADD (cod_produto NUMBER(7), quantidade NUMBER(7), nuit_id NUMBER(9));
ALTER TABLE MOVIMENTACAO_ESTOQUE ADD CONSTRAINT fk_mov_produto FOREIGN KEY (cod_produto) REFERENCES PRODUTO (cod_produto);
ALTER TABLE MOVIMENTACAO_ESTOQUE ADD CONSTRAINT fk_mov_fornecedor FOREIGN KEY (nuit_id) REFERENCES FORNECEDOR (nuit_id);
-- Nas procedures pr_registar_compra_fornecedor, pr_registar_perda e pr_transferir_estoque,
-- o INSERT em MOVIMENTACAO_ESTOQUE passa a preencher cod_produto e quantidade (e nuit_id na compra).
-- pr_transferir_estoque ganha o parametro p_cod_produto.
-- pr_registar_perda deixa de acumular: cria sempre um movimento novo.

-- ---------------------------------------------------------------------
-- 3) stock por loja
--    entradas + transferencias recebidas - enviadas - perdas - vendas dos vendedores da loja
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_stock_loja (p_loja_id IN NUMBER, p_cod_produto IN NUMBER) RETURN NUMBER IS
    v_entradas  NUMBER;
    v_perdas    NUMBER;
    v_enviadas  NUMBER;
    v_recebidas NUMBER;
    v_vendas    NUMBER;
BEGIN
    SELECT NVL(SUM(quantidade), 0) INTO v_entradas FROM movimentacao_estoque
     WHERE loja_id = p_loja_id AND cod_produto = p_cod_produto AND tipo = 'Entrada';
    SELECT NVL(SUM(quantidade), 0) INTO v_perdas FROM movimentacao_estoque
     WHERE loja_id = p_loja_id AND cod_produto = p_cod_produto AND tipo = 'Perda';
    SELECT NVL(SUM(quantidade), 0) INTO v_enviadas FROM movimentacao_estoque
     WHERE loja_id = p_loja_id AND cod_produto = p_cod_produto AND tipo = 'Transferencia';
    SELECT NVL(SUM(m.quantidade), 0) INTO v_recebidas
      FROM movimentacao_estoque m JOIN transferencia t ON t.estoque_id = m.estoque_id
     WHERE t.loja_destino_id = p_loja_id AND m.cod_produto = p_cod_produto;
    SELECT NVL(SUM(pt.quantidade), 0) INTO v_vendas
      FROM produto_transacao pt
      JOIN transacao tr ON tr.id_transacao = pt.id_transacao
      JOIN vendedor v ON v.id_vendedor = tr.id_vendedor
     WHERE v.loja_id = p_loja_id AND pt.cod_produto = p_cod_produto;
    RETURN v_entradas + v_recebidas - v_enviadas - v_perdas - v_vendas;
END fn_stock_loja;
/
-- Em pr_adicionar_item_venda, trocar fn_stock_produto(p_cod_produto) por
-- fn_stock_loja(<loja do vendedor da venda>, p_cod_produto).

-- ---------------------------------------------------------------------
-- views novas
-- ---------------------------------------------------------------------
-- Estoque de uma loja, por produto (filtrar WHERE loja_id = :x)
CREATE OR REPLACE VIEW vw_estoque_loja AS
SELECT l.loja_id,
       p.cod_produto,
       d.descricao,
       p.prazo_validade,
       fn_stock_loja(l.loja_id, p.cod_produto) AS stock,
       rs.tipo AS resultado_inspecao
FROM loja l
CROSS JOIN produto p
LEFT JOIN descricao d ON d.cod_produto = p.cod_produto
LEFT JOIN resultado rs ON rs.inspecao_id = p.inspecao_id
WHERE EXISTS (SELECT 1 FROM movimentacao_estoque m
               WHERE m.cod_produto = p.cod_produto AND m.loja_id = l.loja_id)
   OR EXISTS (SELECT 1 FROM movimentacao_estoque m JOIN transferencia t ON t.estoque_id = m.estoque_id
               WHERE m.cod_produto = p.cod_produto AND t.loja_destino_id = l.loja_id);

-- Historico de estoque de uma loja (entradas, perdas, transferencias e vendas)
CREATE OR REPLACE VIEW vw_movimentos_loja AS
SELECT m.loja_id AS loja_id, m.data AS data, m.tipo AS tipo, m.cod_produto, d.descricao,
       m.quantidade, m.nuit_id, NULL AS loja_origem_id, t.loja_destino_id AS loja_destino_id, NULL AS id_transacao
FROM movimentacao_estoque m
LEFT JOIN transferencia t ON t.estoque_id = m.estoque_id
LEFT JOIN descricao d ON d.cod_produto = m.cod_produto
UNION ALL
SELECT t.loja_destino_id, m.data, 'Transferencia', m.cod_produto, d.descricao,
       m.quantidade, NULL, t.loja_origem_id, t.loja_destino_id, NULL
FROM movimentacao_estoque m
JOIN transferencia t ON t.estoque_id = m.estoque_id
LEFT JOIN descricao d ON d.cod_produto = m.cod_produto
UNION ALL
SELECT v.loja_id, tr.data, 'Venda', pt.cod_produto, d.descricao,
       pt.quantidade, NULL, NULL, NULL, tr.id_transacao
FROM produto_transacao pt
JOIN transacao tr ON tr.id_transacao = pt.id_transacao
JOIN vendedor v ON v.id_vendedor = tr.id_vendedor
LEFT JOIN descricao d ON d.cod_produto = pt.cod_produto;
-- Nota: a linha de transferencia da loja de origem vem do 1.o SELECT (loja_id = origem);
-- a da loja de destino vem do 2.o SELECT (loja_id = destino). Distinguir pelo loja_origem_id.

-- Produtos e inspeccao, para o administrador (sem stock nem vendas)
CREATE OR REPLACE VIEW vw_produtos_inspeccao AS
SELECT p.cod_produto, d.descricao, d.marca, c.tipo_categoria, p.prazo_validade,
       i.data AS data_inspecao, rs.tipo AS resultado_inspecao, ev.descricao AS observacao
FROM produto p
JOIN categoria c ON c.categoria_id = p.categoria_id
LEFT JOIN descricao d ON d.cod_produto = p.cod_produto
LEFT JOIN inspecao i ON i.inspecao_id = p.inspecao_id
LEFT JOIN resultado rs ON rs.inspecao_id = p.inspecao_id
LEFT JOIN eventuais ev ON ev.inspecao_id = p.inspecao_id;

-- vw_lojas_admin: com varios vendedores por loja, o LEFT JOIN a VENDEDOR duplica as lojas.
-- Substituir o join a VENDEDOR/REGISTRO por uma coluna calculada:
--   (SELECT COUNT(*) FROM vendedor v WHERE v.loja_id = l.loja_id) AS n_vendedores
-- e acrescentar loja_id a vw_licencas_estado (JOIN vendedor v ON v.id_vendedor = li.id_vendedor).

PROMPT Alteracoes aplicadas.
SET ECHO ON
