-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 03 - VIEWS (consultas integradas para os ecras e relatorios da aplicacao)
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF

-- =====================================================================
-- 1. LOJAS (GESTAO E FISCALIZACAO)
-- =====================================================================

-- ---------------------------------------------------------------------
-- VIEW: vw_lojas_admin
-- O QUE FAZ POR COMPLETO:
-- Consolida toda a informacao de cada loja para o ecra principal do Administrador.
-- Realiza a juncao entre LOJA, AREA, USERS e a fiscalizacao mais recente atribuida
-- a loja (INSPECAO, RESULTADO e EVENTUAIS). Computa o numero total de vendedores
-- adstritos a cada loja e categoriza o estado de conformidade operacional:
-- 'Verificada' (ultima inspeccao Conforme), 'Nao conforme' (irregularidades) ou
-- 'Sem inspecao' (loja ainda nao fiscalizada).
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_lojas_admin AS
SELECT l.loja_id,
       l.localizacao,
       a.area_ocupada,
       u.user_id,
       u.nome AS username,
       (SELECT COUNT(*) FROM vendedor v WHERE v.loja_id = l.loja_id) AS n_vendedores,
       i.inspecao_id,
       i.tipo AS tipo_inspecao,
       i.data AS data_inspecao,
       rs.tipo AS resultado_inspecao,
       ev.descricao AS observacao,
       CASE WHEN rs.tipo = 'Conforme' THEN 'Verificada'
            WHEN rs.tipo = 'Nao conforme' THEN 'Nao conforme'
            ELSE 'Sem inspecao' END AS estado
FROM loja l
JOIN area a ON a.localizacao = l.localizacao
JOIN users u ON u.user_id = l.user_id
LEFT JOIN inspecao i ON i.inspecao_id = l.inspecao_id
LEFT JOIN resultado rs ON rs.inspecao_id = i.inspecao_id
LEFT JOIN eventuais ev ON ev.inspecao_id = i.inspecao_id;

-- ---------------------------------------------------------------------
-- VIEW: vw_lojas_verificadas
-- O QUE FAZ POR COMPLETO:
-- Filtra a partir de vw_lojas_admin apenas os estabelecimentos comerciais cujo
-- estado seja 'Verificada' (isto e, com parecer 'Conforme' na sua inspecao mais
-- recente). Permite ao Administrador e aos fiscais listar rapidamente as lojas
-- em plena regularidade tecnica e sanitaria.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_lojas_verificadas AS
SELECT loja_id, localizacao, username, n_vendedores, data_inspecao
FROM vw_lojas_admin
WHERE estado = 'Verificada';

-- =====================================================================
-- 2. VENDEDORES E LICENCAS
-- =====================================================================

-- ---------------------------------------------------------------------
-- VIEW: vw_vendedores
-- O QUE FAZ POR COMPLETO:
-- Apresenta a listagem cadastral de todos os vendedores do mercado central.
-- Exibe a identificacao, nome civil, NUIT, subtipo (Fixo, Temporario ou Ambulante),
-- loja a que pertence e localizacao fisica. Calcula dinamicamente o total de
-- licencas associadas ao vendedor e o numero de licencas que se encontram
-- validas e em vigor na data de hoje.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_vendedores AS
SELECT v.id_vendedor,
       r.nome,
       r.nuit,
       v.tipo_vendedor,
       v.loja_id,
       l.localizacao,
       (SELECT COUNT(*)
          FROM licenca li
          JOIN data_validade_licenca dl ON dl.num_licenca = li.num_licenca
         WHERE li.id_vendedor = v.id_vendedor
           AND dl.data_emissao <= TRUNC(SYSDATE)
           AND dl.data_validade >= TRUNC(SYSDATE)) AS licencas_validas,
       (SELECT COUNT(*) FROM licenca li2
         WHERE li2.id_vendedor = v.id_vendedor) AS licencas_total
FROM vendedor v
JOIN loja l ON l.loja_id = v.loja_id
LEFT JOIN registro r ON r.id_vendedor = v.id_vendedor;

-- ---------------------------------------------------------------------
-- VIEW: vw_licencas_estado
-- O QUE FAZ POR COMPLETO:
-- Monitoriza individualmente o estado de legalidade de cada licenca municipal
-- emitida no mercado central. Exibe o numero da licenca, tipo (Ocupacao, Sanitaria
-- ou Comercial), titular, loja, datas de emissao e validade, e classifica o estado
-- em: 'Expirada' (data ja ultrapassada), 'A expirar (30 dias)' (vigencia termina
-- no prazo de um mes) ou 'Valida'.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_licencas_estado AS
SELECT li.num_licenca,
       li.tipo,
       li.id_vendedor,
       v.loja_id,
       r.nome AS vendedor,
       dl.data_emissao,
       dl.data_validade,
       CASE WHEN dl.data_validade < TRUNC(SYSDATE) THEN 'Expirada'
            WHEN dl.data_validade <= TRUNC(SYSDATE) + 30 THEN 'A expirar (30 dias)'
            ELSE 'Valida' END AS estado
FROM licenca li
JOIN data_validade_licenca dl ON dl.num_licenca = li.num_licenca
JOIN vendedor v ON v.id_vendedor = li.id_vendedor
LEFT JOIN registro r ON r.id_vendedor = li.id_vendedor;

-- =====================================================================
-- 3. MOVIMENTOS E STOCK POR LOJA
-- =====================================================================

-- ---------------------------------------------------------------------
-- VIEW: vw_movimentos_loja
-- O QUE FAZ POR COMPLETO:
-- Padroniza e unifica todos os fluxos fisicos de mercadorias no mercado.
-- Atribui sentido algebrico a cada operacao para permitir calculo de saldo:
--   - Entrada por compra a fornecedor: sentido +1
--   - Transferencia recebida por outra loja: sentido +1
--   - Transferencia enviada para outra loja: sentido -1
--   - Perda/Deterioracao registada pela loja: sentido -1
--   - Venda realizada pelos vendedores da loja: sentido -1
-- Garante que uma transferencia incremente o stock no destino e decremente na
-- origem de forma transparente num unico modelo de consulta.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_movimentos_loja AS
SELECT m.loja_id,
       m.data,
       m.tipo,
       1 AS sentido,
       m.cod_produto,
       m.quantidade,
       m.nuit_id,
       CAST(NULL AS NUMBER) AS loja_origem_id,
       CAST(NULL AS NUMBER) AS loja_destino_id,
       CAST(NULL AS NUMBER) AS id_transacao
FROM movimentacao_estoque m
WHERE m.tipo = 'Entrada'
UNION ALL
SELECT m.loja_id, m.data, m.tipo, -1, m.cod_produto, m.quantidade,
       CAST(NULL AS NUMBER), CAST(NULL AS NUMBER), CAST(NULL AS NUMBER), CAST(NULL AS NUMBER)
FROM movimentacao_estoque m
WHERE m.tipo = 'Perda'
UNION ALL
SELECT m.loja_id, m.data, m.tipo, -1, m.cod_produto, m.quantidade,
       CAST(NULL AS NUMBER), t.loja_origem_id, t.loja_destino_id, CAST(NULL AS NUMBER)
FROM movimentacao_estoque m, transferencia t
WHERE t.estoque_id = m.estoque_id
UNION ALL
SELECT t.loja_destino_id, m.data, m.tipo, 1, m.cod_produto, m.quantidade,
       CAST(NULL AS NUMBER), t.loja_origem_id, t.loja_destino_id, CAST(NULL AS NUMBER)
FROM movimentacao_estoque m, transferencia t
WHERE t.estoque_id = m.estoque_id
UNION ALL
SELECT v.loja_id, tr.data, 'Venda', -1, pt.cod_produto, pt.quantidade,
       CAST(NULL AS NUMBER), CAST(NULL AS NUMBER), CAST(NULL AS NUMBER), tr.id_transacao
FROM produto_transacao pt, transacao tr, vendedor v
WHERE tr.id_transacao = pt.id_transacao
  AND v.id_vendedor = tr.id_vendedor;

-- ---------------------------------------------------------------------
-- VIEW: vw_estoque_loja
-- O QUE FAZ POR COMPLETO:
-- Apura o inventario fisico atual de cada produto em cada loja do mercado.
-- Agrupa os movimentos de vw_movimentos_loja, discriminando totais acumulados de
-- entradas, transferencias recebidas, transferencias enviadas, perdas e vendas,
-- resultando no stock liquido disponivel. Adiciona alertas de validade ('Expirado',
-- 'Expira em 7 dias') e alerta de 'Stock baixo' (quando saldo <= 20 unidades).
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_estoque_loja AS
SELECT e.*,
       CASE WHEN e.prazo_validade IS NOT NULL AND e.prazo_validade < TRUNC(SYSDATE) THEN 'Expirado'
            WHEN e.prazo_validade IS NOT NULL AND e.prazo_validade <= TRUNC(SYSDATE) + 7 THEN 'Expira em 7 dias'
            WHEN e.stock <= 20 THEN 'Stock baixo'
            ELSE NULL END AS alerta
FROM (SELECT mv.loja_id,
             mv.cod_produto,
             d.descricao,
             d.marca,
             c.tipo_categoria,
             p.prazo_validade,
             CASE WHEN p.prazo_validade IS NOT NULL AND p.prazo_validade < TRUNC(SYSDATE)
                  THEN 'Expirado' ELSE 'Dentro do prazo' END AS estado_validade,
             SUM(CASE WHEN mv.tipo = 'Entrada' THEN mv.quantidade ELSE 0 END) AS entradas,
             SUM(CASE WHEN mv.tipo = 'Transferencia' AND mv.sentido = 1 THEN mv.quantidade ELSE 0 END) AS recebidas,
             SUM(CASE WHEN mv.tipo = 'Transferencia' AND mv.sentido = -1 THEN mv.quantidade ELSE 0 END) AS enviadas,
             SUM(CASE WHEN mv.tipo = 'Perda' THEN mv.quantidade ELSE 0 END) AS perdas,
             SUM(CASE WHEN mv.tipo = 'Venda' THEN mv.quantidade ELSE 0 END) AS vendas,
             SUM(mv.sentido * mv.quantidade) AS stock
      FROM vw_movimentos_loja mv
      JOIN produto p ON p.cod_produto = mv.cod_produto
      JOIN categoria c ON c.categoria_id = p.categoria_id
      LEFT JOIN descricao d ON d.cod_produto = p.cod_produto
      GROUP BY mv.loja_id, mv.cod_produto, d.descricao, d.marca, c.tipo_categoria, p.prazo_validade) e;

-- ---------------------------------------------------------------------
-- VIEW: vw_produtos_alerta
-- O QUE FAZ POR COMPLETO:
-- Filtra de vw_estoque_loja exclusivamente as situacoes criticas de inventario
-- que exigem intervencao imediata do lojista: produtos com data de validade vencida,
-- produtos a expirar nos proximos 7 dias ou produtos com nivel de stock baixo.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_produtos_alerta AS
SELECT loja_id, cod_produto, descricao, prazo_validade, stock, alerta
FROM vw_estoque_loja
WHERE alerta IS NOT NULL;

-- ---------------------------------------------------------------------
-- VIEW: vw_stock_produto
-- O QUE FAZ POR COMPLETO:
-- Apresenta o balanco geral consolidado de cada produto em todo o mercado central
-- (somatorio de todas as lojas). Apura o total global de entradas por fornecedor,
-- o total de saidas por vendas e o total de perdas, computando o stock total
-- existente no mercado e o estado de validade de cada artigo do catalogo.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_stock_produto AS
SELECT p.cod_produto,
       d.descricao,
       d.marca,
       c.tipo_categoria,
       p.prazo_validade,
       NVL(g.entradas, 0) AS entradas,
       NVL(g.vendas, 0) AS vendas,
       NVL(g.perdas, 0) AS perdas,
       NVL(g.stock, 0) AS stock,
       CASE WHEN p.prazo_validade IS NOT NULL AND p.prazo_validade < TRUNC(SYSDATE)
            THEN 'Expirado' ELSE 'Dentro do prazo' END AS estado_validade
FROM produto p
JOIN categoria c ON c.categoria_id = p.categoria_id
LEFT JOIN descricao d ON d.cod_produto = p.cod_produto
LEFT JOIN (SELECT cod_produto,
                  SUM(CASE WHEN tipo = 'Entrada' THEN quantidade ELSE 0 END) AS entradas,
                  SUM(CASE WHEN tipo = 'Venda' THEN quantidade ELSE 0 END) AS vendas,
                  SUM(CASE WHEN tipo = 'Perda' THEN quantidade ELSE 0 END) AS perdas,
                  SUM(sentido * quantidade) AS stock
             FROM vw_movimentos_loja
            GROUP BY cod_produto) g ON g.cod_produto = p.cod_produto;

-- ---------------------------------------------------------------------
-- VIEW: vw_movimentos_admin
-- O QUE FAZ POR COMPLETO:
-- Fornece ao Administrador uma visao de auditoria completa sobre todos os
-- movimentos de armazem e estoque ocorridos no mercado central (entradas, perdas
-- e transferencias entre lojas), identificando loja remetente, loja destinataria,
-- produto, descricao, quantidade e fornecedor parceiro associado.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_movimentos_admin AS
SELECT m.estoque_id,
       m.data,
       m.tipo,
       m.loja_id,
       t.loja_destino_id,
       m.cod_produto,
       d.descricao,
       m.quantidade,
       m.nuit_id
FROM movimentacao_estoque m
LEFT JOIN transferencia t ON t.estoque_id = m.estoque_id
LEFT JOIN descricao d ON d.cod_produto = m.cod_produto;

-- ---------------------------------------------------------------------
-- VIEW: vw_produtos_inspeccao
-- O QUE FAZ POR COMPLETO:
-- Exibe a situacao de fiscalizacao sanitaria e tecnica de cada produto do catalogo.
-- Recupera os dados tecnicos do produto e faz juncao com a sua fiscalizacao mais
-- recente (PRODUTO.inspecao_id -> INSPECAO, RESULTADO e EVENTUAIS), permitindo
-- acompanhar pareceres de qualidade e eventuais inconformidades identificadas.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_produtos_inspeccao AS
SELECT p.cod_produto,
       d.descricao,
       d.marca,
       c.tipo_categoria,
       p.prazo_validade,
       i.tipo AS tipo_inspecao,
       i.data AS data_inspecao,
       rs.tipo AS resultado_inspecao,
       ev.descricao AS observacao
FROM produto p
JOIN categoria c ON c.categoria_id = p.categoria_id
LEFT JOIN descricao d ON d.cod_produto = p.cod_produto
LEFT JOIN inspecao i ON i.inspecao_id = p.inspecao_id
LEFT JOIN resultado rs ON rs.inspecao_id = i.inspecao_id
LEFT JOIN eventuais ev ON ev.inspecao_id = i.inspecao_id;

-- =====================================================================
-- 4. VENDAS E FATURACAO
-- =====================================================================

-- ---------------------------------------------------------------------
-- VIEW: vw_transacao_total
-- O QUE FAZ POR COMPLETO:
-- Resume os cabecalhos de todas as vendas registadas no sistema. Exibe o numero
-- da transacao, data/hora, vendedor responsavel, loja onde ocorreu a venda,
-- valor total apurado e a contagem de itens de produto integrantes da transacao.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_transacao_total AS
SELECT t.id_transacao,
       t.data,
       t.id_vendedor,
       r.nome AS vendedor,
       v.loja_id,
       t.valor_total,
       COUNT(pt.produto_transacao_id) AS n_itens
FROM transacao t
JOIN vendedor v ON v.id_vendedor = t.id_vendedor
LEFT JOIN registro r ON r.id_vendedor = t.id_vendedor
LEFT JOIN produto_transacao pt ON pt.id_transacao = t.id_transacao
GROUP BY t.id_transacao, t.data, t.id_vendedor, r.nome, v.loja_id, t.valor_total;

-- ---------------------------------------------------------------------
-- VIEW: vw_venda_detalhe
-- O QUE FAZ POR COMPLETO:
-- Discrimina detalhadamente cada linha de item vendida nas transacoes do mercado.
-- Apresenta o identificador da transacao, data, loja, vendedor, codigo do produto,
-- descricao, quantidade vendida, preco unitario praticado e subtotal da linha.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_venda_detalhe AS
SELECT t.id_transacao,
       t.data,
       v.loja_id,
       v.id_vendedor,
       r.nome AS vendedor,
       pt.cod_produto,
       d.descricao,
       pt.quantidade,
       pt.preco_unitario,
       pt.quantidade * pt.preco_unitario AS subtotal
FROM transacao t
JOIN vendedor v ON v.id_vendedor = t.id_vendedor
LEFT JOIN registro r ON r.id_vendedor = v.id_vendedor
JOIN produto_transacao pt ON pt.id_transacao = t.id_transacao
LEFT JOIN descricao d ON d.cod_produto = pt.cod_produto;

-- ---------------------------------------------------------------------
-- VIEW: vw_historico_vendedor
-- O QUE FAZ POR COMPLETO:
-- Mapeia a tabela HISTORICO para fins de controle de desempenho e comissao dos
-- vendedores. Exibe as linhas de venda efetuadas por cada vendedor com os
-- respetivos produtos, quantidades, precos unitarios e subtotais gerados.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_historico_vendedor AS
SELECT h.id_vendedor,
       r.nome AS vendedor,
       pt.id_transacao,
       pt.cod_produto,
       d.descricao,
       h.quantidade,
       h.valor_unitario,
       h.quantidade * h.valor_unitario AS subtotal
FROM historico h
JOIN produto_transacao pt ON pt.produto_transacao_id = h.produto_transacao_id
LEFT JOIN registro r ON r.id_vendedor = h.id_vendedor
LEFT JOIN descricao d ON d.cod_produto = pt.cod_produto;

-- ---------------------------------------------------------------------
-- VIEW: vw_vendas_diarias
-- O QUE FAZ POR COMPLETO:
-- Agrupa a receita financeira do mercado por dia e por loja. Informa a data
-- truncada (dia), a loja, o numero total de vendas realizadas no dia e o montante
-- financeiro total faturado, permitindo comparacoes temporais de faturacao.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_vendas_diarias AS
SELECT TRUNC(t.data) AS dia,
       v.loja_id,
       COUNT(*) AS n_vendas,
       SUM(t.valor_total) AS total_vendido
FROM transacao t
JOIN vendedor v ON v.id_vendedor = t.id_vendedor
GROUP BY TRUNC(t.data), v.loja_id;

-- ---------------------------------------------------------------------
-- VIEW: vw_fecho_dia
-- O QUE FAZ POR COMPLETO:
-- Produz o extrato analitico de fecho de caixa diario, abrindo as vendas de cada
-- loja produto a produto. Indica a data, a loja, o produto, a descricao, a
-- quantidade acumulada vendida e o valor financeiro total arrecadado por item.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_fecho_dia AS
SELECT TRUNC(t.data) AS dia,
       v.loja_id,
       pt.cod_produto,
       d.descricao,
       SUM(pt.quantidade) AS quantidade,
       SUM(pt.quantidade * pt.preco_unitario) AS total
FROM transacao t
JOIN vendedor v ON v.id_vendedor = t.id_vendedor
JOIN produto_transacao pt ON pt.id_transacao = t.id_transacao
LEFT JOIN descricao d ON d.cod_produto = pt.cod_produto
GROUP BY TRUNC(t.data), v.loja_id, pt.cod_produto, d.descricao;

-- ---------------------------------------------------------------------
-- VIEW: vw_top_produtos
-- O QUE FAZ POR COMPLETO:
-- Gera o ranking geral de desempenho comercial de produtos no mercado central.
-- Consolida todos os itens de transacoes vendidas, apurando a quantidade total
-- comercializada e a receita bruta gerada por cada produto do catalogo.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_top_produtos AS
SELECT pt.cod_produto,
       d.descricao,
       SUM(pt.quantidade) AS qtd_vendida,
       SUM(pt.quantidade * pt.preco_unitario) AS receita
FROM produto_transacao pt
LEFT JOIN descricao d ON d.cod_produto = pt.cod_produto
GROUP BY pt.cod_produto, d.descricao;

-- =====================================================================
-- 5. ROTAS E PONTOS DOS VENDEDORES AMBULANTES
-- =====================================================================

-- ---------------------------------------------------------------------
-- VIEW: vw_rotas_ambulantes
-- O QUE FAZ POR COMPLETO:
-- Apresenta o quadro de horarios e itinerarios de todos os vendedores ambulantes.
-- Relaciona a rota, o identificador do vendedor, a loja a que se vincula, o
-- nome do vendedor, o dia da semana de operacao e os horarios de inicio e fim.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_rotas_ambulantes AS
SELECT ro.rota_id,
       ro.id_vendedor,
       v.loja_id,
       r.nome AS vendedor,
       h.dia,
       h.inicio,
       h.fim
FROM rota ro
JOIN vendedor v ON v.id_vendedor = ro.id_vendedor
LEFT JOIN registro r ON r.id_vendedor = ro.id_vendedor
LEFT JOIN horario h ON h.rota_id = ro.rota_id;

-- ---------------------------------------------------------------------
-- VIEW: vw_pontos_venda
-- O QUE FAZ POR COMPLETO:
-- Detalha os pontos fisicos de paragem e comercializacao atribuidos a cada rota
-- de ambulante. Exibe o ponto_id, rota associada, vendedor responsavel, loja e
-- a descricao/morada geografica do ponto de venda.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_pontos_venda AS
SELECT pv.ponto_id,
       pv.rota_id,
       ro.id_vendedor,
       v.loja_id,
       r.nome AS vendedor,
       pv.localizacao
FROM ponto_venda pv
JOIN rota ro ON ro.rota_id = pv.rota_id
JOIN vendedor v ON v.id_vendedor = ro.id_vendedor
LEFT JOIN registro r ON r.id_vendedor = ro.id_vendedor;

PROMPT Views criadas.
SET ECHO ON
