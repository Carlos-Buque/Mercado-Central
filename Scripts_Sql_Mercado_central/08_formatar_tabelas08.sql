-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 08 - FORMATACAO DO SQL*PLUS PARA VISUALIZACAO TABULAR ORGANIZADA
-- =====================================================================

-- ---------------------------------------------------------------------
-- SCRIPT: 08_formatar_tabelas08.sql
-- O QUE FAZ POR COMPLETO:
-- Configura e padroniza todo o ambiente de sessao do utilitario Oracle SQL*Plus
-- para permitir a impressao alinhada, legivel e estruturada de consultas sobre
-- todas as tabelas e visoes do sistema de Gestao do Mercado Central.
-- Define a largura de linha (LINESIZE 200) para evitar quebras desordenadas,
-- o numero de linhas por pagina (PAGESIZE 50), suprime espacos em branco a
-- direita (TRIMSPOOL ON), define o formato de data padrao (DD-MM-YYYY HH24:MI)
-- e atribui mascaras de formato COLUMN uniformes para identificadores, medidas,
-- valores monetarios (MZN) e cadeias de texto alfanumericas.
-- ---------------------------------------------------------------------

-- =====================================================================
-- SECCAO 1: CONFIGURACOES DE AMBIENTE DA SESSAO SQL*PLUS
-- O QUE FAZ POR COMPLETO:
-- Desativa o eco de comandos e verificacoes intermediarias, fixa a largura de
-- linha e pagina para acomodar tabelas com muitas colunas sem truncamento ou quebra
-- indesejada, configura a representacao de valores nulos como traco ('-') e ajusta
-- a data do sistema para exibir dia, mes, ano e horario em formato de 24 horas.
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF
SET VERIFY OFF
SET LINESIZE 200
SET PAGESIZE 50
SET TRIMSPOOL ON
SET NULL '-'
ALTER SESSION SET NLS_DATE_FORMAT = 'DD-MM-YYYY HH24:MI';

-- =====================================================================
-- SECCAO 2: FORMATACAO DE COLUNAS NUMERICAS E IDENTIFICADORES (CHAVES PRIMARIAS E ESTRANGEIRAS)
-- O QUE FAZ POR COMPLETO:
-- Define o alinhamento e a mascara de exibicao para todos os identificadores inteiros
-- e chaves primarias/estrangeiras do modelo relacional (7 digitos para IDs de sistema,
-- 9 digitos para NUIT e documentos oficiais), quantidades inteiras de stock/venda,
-- contagens de vendedores, indicadores de sentido de inspecao e rotas.
-- =====================================================================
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
COLUMN entradas              FORMAT 9999999
COLUMN recebidas             FORMAT 9999999
COLUMN enviadas              FORMAT 9999999
COLUMN perdas                FORMAT 9999999
COLUMN vendas                FORMAT 9999999
COLUMN stock                 FORMAT 9999999

-- =====================================================================
-- SECCAO 3: FORMATACAO DE COLUNAS DE VALORES MONETARIOS, AREA E PESO
-- O QUE FAZ POR COMPLETO:
-- Estabelece as mascaras numericas com casas decimais para colunas de area fisica
-- ocupada em metros quadrados (area_ocupada), pesagem em quilogramas (peso),
-- preco unitario e valores monetarios totais em Meticais (MZN) com duas casas decimais.
-- =====================================================================
COLUMN area_ocupada          FORMAT 9990.99
COLUMN peso                  FORMAT 990.999
COLUMN valor_total           FORMAT 99999990.00
COLUMN valor_unitario        FORMAT 9999990.00
COLUMN preco_unitario        FORMAT 99999990

-- =====================================================================
-- SECCAO 4: FORMATACAO DE COLUNAS DE TEXTO E CADEIAS ALFANUMERICAS
-- O QUE FAZ POR COMPLETO:
-- Padroniza a largura maxima em caracteres de cada coluna de texto (A<tamanho>) para
-- evitar truncamento de nomes de utilizadores, tipos de vendedor, tipos de categoria,
-- nomes de fornecedores, descricoes detalhadas, moradas (bairro e casa), matriculas
-- ou numeros de alvara, contactos telefonicos, entidades certificadoras e horarios.
-- =====================================================================
COLUMN tipo_inspecao         FORMAT A14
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

SET ECHO ON
