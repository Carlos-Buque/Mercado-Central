-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- MASTER SCRIPT - ORQUESTRACAO E EXECUCAO INTEGRAL DO PROJETO
-- =====================================================================

-- ---------------------------------------------------------------------
-- SCRIPT: executar_tudo01.sql
-- O QUE FAZ POR COMPLETO:
-- Orquestra a execucao sequencial, limpa e automatizada de todos os scripts
-- do Sistema de Gestao de Mercado Central, respeitando rigorosamente a arvore
-- de dependencias do modelo relacional e da camada procedural PL/SQL.
--
-- Instrucoes de execucao no terminal a partir do diretorio dos scripts:
--     sqlplus utilizador/password @executar_tudo01.sql
--
-- Sequencia de execucao:
--   1. 00_eliminar_mercado_central00.sql   -> Limpeza de objetos existentes
--   2. 01_criar_tabelas_mercado_central01.sql -> Criacao do esquema (sequencias, tabelas e indices)
--   3. 02_inserir_dados_mercado_central02.sql -> Carga de dados semente (utilizadores, lojas, artigos)
--   4. 03_views03.sql                     -> Criacao das 18 visoes analiticas e de negocio
--   5. 04_funcoes04.sql                   -> Criacao das 7 funcoes deterministas e de calculo
--   6. 05_procedures05.sql                -> Criacao das 15 procedures operacionais base
--   7. 06_triggers06.sql                  -> Criacao dos 9 triggers de integridade e auditoria
--   8. 10_procedures_gestao10.sql         -> Criacao das 17 procedures de administracao avancada
--   9. 11_procedures_cursores11.sql       -> Criacao das 3 procedures de relatorios com cursores
--  10. 12_triggers_regras12.sql           -> Criacao dos 2 triggers de regras contratuais e senhas
--  11. 07_simulacao_operacoes07.sql       -> Bateria de testes operacionais (Cenas 1 a 11)
--  12. 13_simulacao_gestao13.sql          -> Bateria de testes administrativos (Cenas 1 a 7)
--
-- Nota: Os scripts '08_formatar_tabelas08.sql' e '09_ver_tabelas09.sql' destinam-se
-- a auditoria e inspecao visual pontual, podendo ser executados a parte apos esta carga.
-- ---------------------------------------------------------------------

-- =====================================================================
-- ETAPA 1: ELIMINACAO E LIMPEZA PREVIA
-- O QUE FAZ POR COMPLETO:
-- Remove com seguranca todos os objetos previamente existentes no esquema,
-- tratando dependencias circulares e restricoes de chave estrangeira.
-- =====================================================================
@00_eliminar_mercado_central00.sql

-- =====================================================================
-- ETAPA 2: CRIACAO DO ESQUEMA RELACIONAL (DDL)
-- O QUE FAZ POR COMPLETO:
-- Cria todas as sequencias numericas, tabelas com chaves primarias, chaves
-- estrangeiras, restricoes de verificacao (CHECK) e indices de pesquisa otimizada.
-- =====================================================================
@01_criar_tabelas_mercado_central01.sql

-- =====================================================================
-- ETAPA 3: INSERCAO DE DADOS SEMENTE (DML)
-- O QUE FAZ POR COMPLETO:
-- Efetua o povoamento inicial de dados mestre do mercado: perfis de utilizador,
-- sectores, lojas, vendedores por categoria, catalogo e inventario inicial.
-- =====================================================================
@02_inserir_dados_mercado_central02.sql

-- =====================================================================
-- ETAPA 4: CRIACAO DAS VISOES (VIEWS)
-- O QUE FAZ POR COMPLETO:
-- Compila as 18 visoes de negocio que agregam metricas operacionais,
-- historicos de vendas, controlo de stock, rotas e conformidade de licencas.
-- =====================================================================
@03_views03.sql

-- =====================================================================
-- ETAPA 5: CRIACAO DE FUNCOES PL/SQL
-- O QUE FAZ POR COMPLETO:
-- Compila as 7 funcoes armazenadas responsaveis pela verificacao de existencia
-- de entidades, validade temporal de licencas, saldo em armazem e totais de venda.
-- =====================================================================
@04_funcoes04.sql

-- =====================================================================
-- ETAPA 6: CRIACAO DE PROCEDURES OPERACIONAIS BASE
-- O QUE FAZ POR COMPLETO:
-- Compila as 15 procedures PL/SQL que realizam autenticacao, entradas e quebras
-- de inventario, transferencias interlojas, cobrancas e fluxo completo de vendas.
-- =====================================================================
@05_procedures05.sql

-- =====================================================================
-- ETAPA 7: CRIACAO DE TRIGGERS OPERACIONAIS
-- O QUE FAZ POR COMPLETO:
-- Ativa os 9 gatilhos de base de dados que garantem atualizacao automatica de
-- estoques, recalculo de saldos, validacao de precos e consistencia temporal.
-- =====================================================================
@06_triggers06.sql

-- =====================================================================
-- ETAPA 8: CRIACAO DE PROCEDURES DE GESTAO ADMINISTRATIVA
-- O QUE FAZ POR COMPLETO:
-- Compila as 17 procedures responsaveis pela gestao do catalogo, fornecedores,
-- certificacoes sanitarias, logistica de rotas e administracao de utilizadores.
-- =====================================================================
@10_procedures_gestao10.sql

-- =====================================================================
-- ETAPA 9: CRIACAO DE PROCEDURES COM CURSORES EXPLICITOS
-- O QUE FAZ POR COMPLETO:
-- Compila as 3 procedures de relatorios avancados baseadas em cursores:
-- impressao de taloes de venda, fecho de caixa diario e avisos de licencas a expirar.
-- =====================================================================
@11_procedures_cursores11.sql

-- =====================================================================
-- ETAPA 10: CRIACAO DE TRIGGERS DE REGRAS DE NEGOCIO AVANCADAS
-- O QUE FAZ POR COMPLETO:
-- Ativa os gatilhos que barram vendas por vendedores com contrato expirado
-- e obrigam ao comprimento de politicas de complexidade e tamanho de palavras-passe.
-- =====================================================================
@12_triggers_regras12.sql

-- =====================================================================
-- ETAPA 11: SIMULACAO DE OPERACOES DIARIAS
-- O QUE FAZ POR COMPLETO:
-- Executa a bateria de 11 cenarios reais de teste cobrindo autenticacao,
-- abastecimento, avarias, transferencias, vendas e deteccao de excecoes previstas.
-- =====================================================================
@07_simulacao_operacoes07.sql

-- =====================================================================
-- ETAPA 12: SIMULACAO DE GESTAO ADMINISTRATIVA E CURSORES
-- O QUE FAZ POR COMPLETO:
-- Executa a bateria de 7 cenarios de gestao testando integridade de categorias,
-- fornecedores, rotas, licencas, seguranca de utilizadores e emissao de relatorios.
-- =====================================================================
@13_simulacao_gestao13.sql
