-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 09 - VISUALIZACAO E AUDITORIA COMPLETA DAS TABELAS
-- =====================================================================

-- ---------------------------------------------------------------------
-- SCRIPT: 09_ver_tabelas09.sql
-- O QUE FAZ POR COMPLETO:
-- Executa a inspecao, auditoria volumetrica e apresentacao estruturada de todos
-- os dados armazenados no esquema da base de dados do Mercado Central.
-- Esta dividido em 3 partes fundamentais:
--   - PARTE A: Prepara a formatacao das colunas e propriedades da sessao SQL*Plus;
--   - PARTE B: Emite um relatorio agregado de volumetria (contagem exata de linhas
--     em cada uma das 36 tabelas do sistema) e de espaco fisico alocado em disco
--     (tamanho em KB e contagem de blocos em USER_SEGMENTS);
--   - PARTE C: Apresenta o conteudo integral de cada tabela organizado por areas
--     funcionais (Acesso e Lojas, Vendedores e Licencas, Produtos e Fornecedores,
--     Estoque e Movimentacoes, Vendas e Transacoes, Rotas de Ambulantes, Inspecçoes).
-- ---------------------------------------------------------------------

-- =====================================================================
-- PARTE A: CONFIGURACOES DE AMBIENTE E MASCARAS DE COLUNA
-- O QUE FAZ POR COMPLETO:
-- Ajusta os parametros do cliente SQL*Plus (largura de 200 colunas, 50 linhas
-- por pagina, supressao de espacos a direita, formato de data com hora e minuto)
-- e define mascaras de apresentacao uniformes para identificadores, medidas,
-- valores monetarios e atributos alfanumericos em todas as consultas seguintes.
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 200
SET PAGESIZE 50
SET TRIMSPOOL ON
SET NULL '-'
ALTER SESSION SET NLS_DATE_FORMAT = 'DD-MM-YYYY HH24:MI';

COLUMN user_id               FORMAT 9999999
COLUMN loja_id               FORMAT 9999999
COLUMN id_vendedor           FORMAT 9999999
COLUMN num_licenca           FORMAT 9999999
COLUMN id_transacao          FORMAT 9999999
COLUMN categoria_id          FORMAT 9999999
COLUMN subcategoria_id       FORMAT 9999999
COLUMN cod_produto           FORMAT 9999999
COLUMN inspecao_id           FORMAT 9999999
COLUMN estoque_id            FORMAT 9999999
COLUMN rota_id               FORMAT 9999999
COLUMN ponto_id              FORMAT 9999999
COLUMN certificacao_id       FORMAT 9999999
COLUMN fornecedor_produto_id FORMAT 9999999
COLUMN estoque_vendedor_id   FORMAT 9999999
COLUMN produto_transacao_id  FORMAT 9999999
COLUMN transacao_licenca_id  FORMAT 9999999
COLUMN loja_origem_id        FORMAT 9999999
COLUMN loja_destino_id       FORMAT 9999999
COLUMN nuit_id               FORMAT 999999999
COLUMN quantidade            FORMAT 9999999
COLUMN sentido               FORMAT 99
COLUMN n_vendedores          FORMAT 9999
COLUMN tipo_inspecao         FORMAT A14
COLUMN entradas              FORMAT 9999999
COLUMN recebidas             FORMAT 9999999
COLUMN enviadas              FORMAT 9999999
COLUMN perdas                FORMAT 9999999
COLUMN vendas                FORMAT 9999999
COLUMN stock                 FORMAT 9999999
COLUMN area_ocupada          FORMAT 9990.99
COLUMN peso                  FORMAT 990.999
COLUMN valor_total           FORMAT 99999990.00
COLUMN valor_unitario        FORMAT 9999990.00
COLUMN preco_unitario        FORMAT 99999990
COLUMN nome                  FORMAT A25
COLUMN password              FORMAT A12
COLUMN tipo_user             FORMAT A9
COLUMN tipo_vendedor         FORMAT A14
COLUMN tipo                  FORMAT A15
COLUMN localizacao           FORMAT A24
COLUMN nuit                  FORMAT A10
COLUMN nr_telefone           FORMAT A11
COLUMN bairro                FORMAT A18
COLUMN nr_casa               FORMAT A8
COLUMN nr_alvara             FORMAT A14
COLUMN tipo_categoria        FORMAT A20
COLUMN tipo_subcategoria     FORMAT A22
COLUMN descricao             FORMAT A28
COLUMN local_fabrico         FORMAT A24
COLUMN marca                 FORMAT A16
COLUMN entidade_emissora     FORMAT A26
COLUMN dia                   FORMAT A10
COLUMN inicio                FORMAT A6
COLUMN fim                   FORMAT A6

-- =====================================================================
-- PARTE B - RELATORIO DE VOLUMETRIA E ESPACO FISICO EM DISCO
-- =====================================================================

-- ---------------------------------------------------------------------
-- CONSULTA AGREGADA: NUMERO DE LINHAS POR TABELA
-- O QUE FAZ POR COMPLETO:
-- Consolida a contagem exata de registos existentes em cada uma das 36 tabelas
-- do modelo de dados atraves de unioes (UNION ALL), permitindo verificar de imediato
-- o povoamento correto da base de dados e identificar rapidamente tabelas vazias.
-- ---------------------------------------------------------------------
PROMPT
PROMPT ======================================================================
PROMPT NUMERO DE LINHAS POR TABELA
PROMPT ======================================================================
COLUMN tabela FORMAT A24
COLUMN linhas FORMAT 9999999
SELECT 'USERS' AS tabela, COUNT(*) AS linhas FROM users
UNION ALL
SELECT 'AREA' AS tabela, COUNT(*) AS linhas FROM area
UNION ALL
SELECT 'LOJA' AS tabela, COUNT(*) AS linhas FROM loja
UNION ALL
SELECT 'VENDEDOR' AS tabela, COUNT(*) AS linhas FROM vendedor
UNION ALL
SELECT 'VENDEDOR_FIXO' AS tabela, COUNT(*) AS linhas FROM vendedor_fixo
UNION ALL
SELECT 'VENDEDOR_TEMPORARIO' AS tabela, COUNT(*) AS linhas FROM vendedor_temporario
UNION ALL
SELECT 'VENDEDOR_AMBULANTE' AS tabela, COUNT(*) AS linhas FROM vendedor_ambulante
UNION ALL
SELECT 'DATA_FIM' AS tabela, COUNT(*) AS linhas FROM data_fim
UNION ALL
SELECT 'REGISTRO' AS tabela, COUNT(*) AS linhas FROM registro
UNION ALL
SELECT 'DOCUMENTACAO' AS tabela, COUNT(*) AS linhas FROM documentacao
UNION ALL
SELECT 'DATA_VALIDADE' AS tabela, COUNT(*) AS linhas FROM data_validade
UNION ALL
SELECT 'LICENCA' AS tabela, COUNT(*) AS linhas FROM licenca
UNION ALL
SELECT 'DATA_VALIDADE_LICENCA' AS tabela, COUNT(*) AS linhas FROM data_validade_licenca
UNION ALL
SELECT 'CATEGORIA' AS tabela, COUNT(*) AS linhas FROM categoria
UNION ALL
SELECT 'SUBCATEGORIA' AS tabela, COUNT(*) AS linhas FROM subcategoria
UNION ALL
SELECT 'PRODUTO' AS tabela, COUNT(*) AS linhas FROM produto
UNION ALL
SELECT 'DESCRICAO' AS tabela, COUNT(*) AS linhas FROM descricao
UNION ALL
SELECT 'FORNECEDOR' AS tabela, COUNT(*) AS linhas FROM fornecedor
UNION ALL
SELECT 'CONTACTO' AS tabela, COUNT(*) AS linhas FROM contacto
UNION ALL
SELECT 'FORNECEDOR_PRODUTO' AS tabela, COUNT(*) AS linhas FROM fornecedor_produto
UNION ALL
SELECT 'CERTIFICACAO' AS tabela, COUNT(*) AS linhas FROM certificacao
UNION ALL
SELECT 'MOVIMENTACAO_ESTOQUE' AS tabela, COUNT(*) AS linhas FROM movimentacao_estoque
UNION ALL
SELECT 'PERDAS' AS tabela, COUNT(*) AS linhas FROM perdas
UNION ALL
SELECT 'TRANSFERENCIA' AS tabela, COUNT(*) AS linhas FROM transferencia
UNION ALL
SELECT 'ESTOQUE_VENDEDOR' AS tabela, COUNT(*) AS linhas FROM estoque_vendedor
UNION ALL
SELECT 'TRANSACAO' AS tabela, COUNT(*) AS linhas FROM transacao
UNION ALL
SELECT 'PRODUTO_TRANSACAO' AS tabela, COUNT(*) AS linhas FROM produto_transacao
UNION ALL
SELECT 'PRODUTOS_VENDIDOS' AS tabela, COUNT(*) AS linhas FROM produtos_vendidos
UNION ALL
SELECT 'HISTORICO' AS tabela, COUNT(*) AS linhas FROM historico
UNION ALL
SELECT 'TRANSACAO_LICENCA' AS tabela, COUNT(*) AS linhas FROM transacao_licenca
UNION ALL
SELECT 'ROTA' AS tabela, COUNT(*) AS linhas FROM rota
UNION ALL
SELECT 'HORARIO' AS tabela, COUNT(*) AS linhas FROM horario
UNION ALL
SELECT 'PONTO_VENDA' AS tabela, COUNT(*) AS linhas FROM ponto_venda
UNION ALL
SELECT 'INSPECAO' AS tabela, COUNT(*) AS linhas FROM inspecao
UNION ALL
SELECT 'RESULTADO' AS tabela, COUNT(*) AS linhas FROM resultado
UNION ALL
SELECT 'EVENTUAIS' AS tabela, COUNT(*) AS linhas FROM eventuais;

-- ---------------------------------------------------------------------
-- CONSULTA AGREGADA: ESPACO OCUPADO EM DISCO POR SEGMENTO (KB E BLOCOS)
-- O QUE FAZ POR COMPLETO:
-- Consulta o dicionario de dados USER_SEGMENTS para quantificar o consumo real
-- de armazenamento em disco alocado a cada segmento de tabela (em Kilobytes e blocos
-- Oracle de 8KB), ordenando do segmento mais pesado para o mais leve.
-- ---------------------------------------------------------------------
PROMPT
PROMPT ======================================================================
PROMPT ESPACO OCUPADO (em KB; so aparecem tabelas que ja tem segmento)
PROMPT ======================================================================
COLUMN segment_name FORMAT A26
COLUMN kb           FORMAT 999990.0
COLUMN blocos       FORMAT 999990
SELECT segment_name, ROUND(bytes / 1024, 1) AS kb, blocks AS blocos
  FROM user_segments
 WHERE segment_type = 'TABLE'
 ORDER BY bytes DESC, segment_name;

-- =====================================================================
-- PARTE C - CONTEUDO DETALHADO DAS TABELAS DO SISTEMA
-- =====================================================================

-- ---------------------------------------------------------------------
-- MODULO 1: ACESSO, AREAS FISICAS E LOJAS
-- O QUE FAZ POR COMPLETO:
-- Exibe todos os utilizadores de autenticacao com seus perfis (ADMIN ou LOJA),
-- o cadastro fisico das bancas e corredores do mercado com a capacidade maxima
-- de vendedores permitida, e a relacao das lojas ativas ligadas aos respetivos utilizadores.
-- ---------------------------------------------------------------------
PROMPT
PROMPT ######################################################################
PROMPT ACESSO E LOJAS
PROMPT ######################################################################

PROMPT
PROMPT --- USERS
SELECT * FROM users ORDER BY user_id;

PROMPT
PROMPT --- AREA
SELECT * FROM area ORDER BY localizacao;

PROMPT
PROMPT --- LOJA
SELECT * FROM loja ORDER BY loja_id;

-- ---------------------------------------------------------------------
-- MODULO 2: VENDEDORES, SUBTIPOS, REGISTO E LICENCAS MUNICIPAIS
-- O QUE FAZ POR COMPLETO:
-- Exibe os vendedores associados as suas lojas, a especializacao por subtipo
-- (Fixos, Temporarios e Ambulantes), os prazos contratuais de saida (DATA_FIM),
-- os registos civis e NUITs, os alvaras e datas de emissao/validade documental,
-- e o historico de concessoes e validades de licencas de operacao no mercado.
-- ---------------------------------------------------------------------
PROMPT
PROMPT ######################################################################
PROMPT VENDEDORES, REGISTO E LICENCAS
PROMPT ######################################################################

PROMPT
PROMPT --- VENDEDOR
SELECT * FROM vendedor ORDER BY id_vendedor;

PROMPT
PROMPT --- VENDEDOR_FIXO
SELECT * FROM vendedor_fixo ORDER BY id_vendedor;

PROMPT
PROMPT --- VENDEDOR_TEMPORARIO
SELECT * FROM vendedor_temporario ORDER BY id_vendedor;

PROMPT
PROMPT --- VENDEDOR_AMBULANTE
SELECT * FROM vendedor_ambulante ORDER BY id_vendedor;

PROMPT
PROMPT --- DATA_FIM
SELECT * FROM data_fim ORDER BY id_vendedor;

PROMPT
PROMPT --- REGISTRO
SELECT * FROM registro ORDER BY id_vendedor;

PROMPT
PROMPT --- DOCUMENTACAO
SELECT * FROM documentacao ORDER BY id_vendedor;

PROMPT
PROMPT --- DATA_VALIDADE
SELECT * FROM data_validade ORDER BY id_vendedor;

PROMPT
PROMPT --- LICENCA
SELECT * FROM licenca ORDER BY num_licenca;

PROMPT
PROMPT --- DATA_VALIDADE_LICENCA
SELECT * FROM data_validade_licenca ORDER BY num_licenca;

-- ---------------------------------------------------------------------
-- MODULO 3: CATALOGO DE PRODUTOS, FORNECEDORES E CERTIFICACOES
-- O QUE FAZ POR COMPLETO:
-- Apresenta o catalogo mercadologico classificado em categorias e subcategorias,
-- a tabela principal de artigos (PRODUTO) e respetivas fichas tecnicas (DESCRICAO),
-- os fornecedores externos com seus contactos telefonicos cadastrados, as relacoes
-- de fornecimento por produto e os certificados de higiene, saude e qualidade.
-- ---------------------------------------------------------------------
PROMPT
PROMPT ######################################################################
PROMPT PRODUTOS E FORNECEDORES
PROMPT ######################################################################

PROMPT
PROMPT --- CATEGORIA
SELECT * FROM categoria ORDER BY categoria_id;

PROMPT
PROMPT --- SUBCATEGORIA
SELECT * FROM subcategoria ORDER BY subcategoria_id;

PROMPT
PROMPT --- PRODUTO
SELECT * FROM produto ORDER BY cod_produto;

PROMPT
PROMPT --- DESCRICAO
SELECT * FROM descricao ORDER BY cod_produto;

PROMPT
PROMPT --- FORNECEDOR
SELECT * FROM fornecedor ORDER BY nuit_id;

PROMPT
PROMPT --- CONTACTO
SELECT * FROM contacto ORDER BY nuit_id;

PROMPT
PROMPT --- FORNECEDOR_PRODUTO
SELECT * FROM fornecedor_produto ORDER BY fornecedor_produto_id;

PROMPT
PROMPT --- CERTIFICACAO
SELECT * FROM certificacao ORDER BY certificacao_id;

-- ---------------------------------------------------------------------
-- MODULO 4: GESTAO DE ESTOQUE, PERDAS, TRANSFERENCIAS E ESTOQUE DE VENDEDORES
-- O QUE FAZ POR COMPLETO:
-- Exibe o saldo consolidado de inventario por loja e artigo (entradas, recebidas,
-- enviadas, perdas, vendas e saldo liquido), o detalhe de quebras e avarias registadas,
-- os registos de envio e recepcao entre lojas e a alocacao direta a ambulantes/fixos.
-- ---------------------------------------------------------------------
PROMPT
PROMPT ######################################################################
PROMPT ESTOQUE
PROMPT ######################################################################

PROMPT
PROMPT --- MOVIMENTACAO_ESTOQUE
SELECT * FROM movimentacao_estoque ORDER BY estoque_id;

PROMPT
PROMPT --- PERDAS
SELECT * FROM perdas ORDER BY estoque_id;

PROMPT
PROMPT --- TRANSFERENCIA
SELECT * FROM transferencia ORDER BY estoque_id;

PROMPT
PROMPT --- ESTOQUE_VENDEDOR
SELECT * FROM estoque_vendedor ORDER BY estoque_vendedor_id;

-- ---------------------------------------------------------------------
-- MODULO 5: VENDAS, ITENS DE TRANSACAO, PRODUTOS VENDIDOS E HISTORICO
-- O QUE FAZ POR COMPLETO:
-- Lista os cabecalhos de fatura e venda gerados no sistema, o detalhe dos artigos
-- comercializados com precos unitarios e quantidades, o acumulador de produtos
-- faturados, o historico de total transacionado por vendedor e o rastreio da
-- licenca municipal vinculada a cada operacao comercial efetuada.
-- ---------------------------------------------------------------------
PROMPT
PROMPT ######################################################################
PROMPT VENDAS
PROMPT ######################################################################

PROMPT
PROMPT --- TRANSACAO
SELECT * FROM transacao ORDER BY id_transacao;

PROMPT
PROMPT --- PRODUTO_TRANSACAO
SELECT * FROM produto_transacao ORDER BY produto_transacao_id;

PROMPT
PROMPT --- PRODUTOS_VENDIDOS
SELECT * FROM produtos_vendidos ORDER BY id_transacao;

PROMPT
PROMPT --- HISTORICO
SELECT * FROM historico ORDER BY id_vendedor;

PROMPT
PROMPT --- TRANSACAO_LICENCA
SELECT * FROM transacao_licenca ORDER BY transacao_licenca_id;

-- ---------------------------------------------------------------------
-- MODULO 6: ROTAS, ESCALAS HORARIAS E PONTOS DE VENDA DE AMBULANTES
-- O QUE FAZ POR COMPLETO:
-- Apresenta o mapeamento logistico dos vendedores ambulantes autorizados, incluindo
-- as rotas atribuidas, a escala semanal de circulacao com dias e horarios permitidos,
-- e os pontos estrategicos autorizados de paragem e venda ao publico.
-- ---------------------------------------------------------------------
PROMPT
PROMPT ######################################################################
PROMPT ROTAS DOS AMBULANTES
PROMPT ######################################################################

PROMPT
PROMPT --- ROTA
SELECT * FROM rota ORDER BY rota_id;

PROMPT
PROMPT --- HORARIO
SELECT * FROM horario ORDER BY rota_id;

PROMPT
PROMPT --- PONTO_VENDA
SELECT * FROM ponto_venda ORDER BY ponto_id;

-- ---------------------------------------------------------------------
-- MODULO 7: FISCALIZACAO MUNICIPAL, INSPECOES HIGIENO-SANITARIAS E OCORRENCIAS
-- O QUE FAZ POR COMPLETO:
-- Mostra o plano e historico de fiscalizacoes executadas sobre as lojas e bancas,
-- os pareceres tecnicos e notas de avaliacao atribuidas pelos inspetores sanitarios,
-- e o registo de infracoes eventuais ou nao conformidades detectadas no mercado.
-- ---------------------------------------------------------------------
PROMPT
PROMPT ######################################################################
PROMPT INSPECCOES
PROMPT ######################################################################

PROMPT
PROMPT --- INSPECAO
SELECT * FROM inspecao ORDER BY inspecao_id;

PROMPT
PROMPT --- RESULTADO
SELECT * FROM resultado ORDER BY inspecao_id;

PROMPT
PROMPT --- EVENTUAIS
SELECT * FROM eventuais ORDER BY inspecao_id;

SET FEEDBACK ON
SET ECHO ON
