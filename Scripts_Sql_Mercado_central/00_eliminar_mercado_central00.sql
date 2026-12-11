-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 00 - ELIMINAR TODOS OS OBJECTOS (SCRIPT DE LIMPEZA GERAL DA BD)
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF
WHENEVER SQLERROR CONTINUE

-- ---------------------------------------------------------------------
-- 1. ELIMINACAO DE VIEWS
-- O QUE FAZ POR COMPLETO:
-- Remove todas as 18 views da base de dados antes da exclusao das tabelas
-- subjacentes. Isto evita erros de invalidacao ou referencias pendentes
-- durante a limpeza geral do esquema.
-- ---------------------------------------------------------------------
DROP VIEW vw_lojas_admin;
DROP VIEW vw_lojas_verificadas;
DROP VIEW vw_vendedores;
DROP VIEW vw_licencas_estado;
DROP VIEW vw_stock_produto;
DROP VIEW vw_produtos_alerta;
DROP VIEW vw_estoque_loja;
DROP VIEW vw_movimentos_loja;
DROP VIEW vw_movimentos_admin;
DROP VIEW vw_produtos_inspeccao;
DROP VIEW vw_fecho_dia;
DROP VIEW vw_venda_detalhe;
DROP VIEW vw_transacao_total;
DROP VIEW vw_historico_vendedor;
DROP VIEW vw_vendas_diarias;
DROP VIEW vw_top_produtos;
DROP VIEW vw_rotas_ambulantes;
DROP VIEW vw_pontos_venda;

-- ---------------------------------------------------------------------
-- 2. ELIMINACAO DE TRIGGERS
-- O QUE FAZ POR COMPLETO:
-- Remove todos os gatilhos (triggers) de regras de negocio e automacao
-- associados as tabelas do sistema, assegurando que nao sejam disparados
-- durante operacoes de eliminacao ou recriacao de estruturas.
-- ---------------------------------------------------------------------
DROP TRIGGER trg_users_bi;
DROP TRIGGER trg_users_bu_tipo;
DROP TRIGGER trg_users_bd;
DROP TRIGGER trg_loja_valida_user;
DROP TRIGGER trg_loja_bd;
DROP TRIGGER trg_produto_bd;
DROP TRIGGER trg_transacao_bd;
DROP TRIGGER trg_pt_valida;
DROP TRIGGER trg_pt_sincroniza;
DROP TRIGGER trg_transacao_valida_vendedor;
DROP TRIGGER trg_users_bu_password;

-- ---------------------------------------------------------------------
-- 3. ELIMINACAO DE PROCEDURES E FUNCOES
-- O QUE FAZ POR COMPLETO:
-- Remove da base de dados todos os subprogramas PL/SQL armazenados:
-- 35 procedures (operacoes do dia a dia, rotas, gestao e cursores) e as
-- 7 funcoes utilitarias de calculo e verificacao de integridade.
-- ---------------------------------------------------------------------
DROP PROCEDURE pr_login;
DROP PROCEDURE pr_registar_loja;
DROP PROCEDURE pr_registar_vendedor;
DROP PROCEDURE pr_registar_licenca;
DROP PROCEDURE pr_registar_produto;
DROP PROCEDURE pr_apagar_produto;
DROP PROCEDURE pr_registar_compra_fornecedor;
DROP PROCEDURE pr_iniciar_venda;
DROP PROCEDURE pr_adicionar_item_venda;
DROP PROCEDURE pr_remover_item_venda;
DROP PROCEDURE pr_cancelar_venda;
DROP PROCEDURE pr_registar_perda;
DROP PROCEDURE pr_transferir_estoque;
DROP PROCEDURE pr_registar_inspecao_loja;
DROP PROCEDURE pr_registar_inspecao_produto;
DROP PROCEDURE pr_registar_categoria;
DROP PROCEDURE pr_registar_subcategoria;
DROP PROCEDURE pr_registar_fornecedor;
DROP PROCEDURE pr_adicionar_contacto_fornecedor;
DROP PROCEDURE pr_registar_certificacao;
DROP PROCEDURE pr_apagar_fornecedor;
DROP PROCEDURE pr_registar_rota;
DROP PROCEDURE pr_adicionar_horario_rota;
DROP PROCEDURE pr_adicionar_ponto_venda;
DROP PROCEDURE pr_remover_ponto_venda;
DROP PROCEDURE pr_apagar_rota;
DROP PROCEDURE pr_transferir_vendedor;
DROP PROCEDURE pr_apagar_vendedor;
DROP PROCEDURE pr_renovar_licenca;
DROP PROCEDURE pr_apagar_loja;
DROP PROCEDURE pr_mudar_password;
DROP PROCEDURE pr_editar_user;
DROP PROCEDURE pr_imprimir_recibo;
DROP PROCEDURE pr_fecho_dia;
DROP PROCEDURE pr_avisar_licencas_expirar;

DROP FUNCTION fn_loja_existe;
DROP FUNCTION fn_vendedor_existe;
DROP FUNCTION fn_produto_existe;
DROP FUNCTION fn_fornecedor_existe;
DROP FUNCTION fn_licenca_valida;
DROP FUNCTION fn_stock_loja;
DROP FUNCTION fn_total_venda;

-- ---------------------------------------------------------------------
-- 4. ELIMINACAO DE TABELAS
-- O QUE FAZ POR COMPLETO:
-- Remove todas as tabelas fisicas do esquema do mercado central. Utiliza
-- a clausula CASCADE CONSTRAINTS para anular automaticamente todas as chaves
-- estrangeiras dependentes, e a clausula PURGE para liberar o espaco em disco
-- imediatamente sem mover as tabelas para a lixeira (Recycle Bin).
-- ---------------------------------------------------------------------
DROP TABLE eventuais CASCADE CONSTRAINTS PURGE;
DROP TABLE resultado CASCADE CONSTRAINTS PURGE;
DROP TABLE inspecao CASCADE CONSTRAINTS PURGE;
DROP TABLE ponto_venda CASCADE CONSTRAINTS PURGE;
DROP TABLE horario CASCADE CONSTRAINTS PURGE;
DROP TABLE rota CASCADE CONSTRAINTS PURGE;
DROP TABLE transacao_licenca CASCADE CONSTRAINTS PURGE;
DROP TABLE historico CASCADE CONSTRAINTS PURGE;
DROP TABLE produtos_vendidos CASCADE CONSTRAINTS PURGE;
DROP TABLE produto_transacao CASCADE CONSTRAINTS PURGE;
DROP TABLE estoque_vendedor CASCADE CONSTRAINTS PURGE;
DROP TABLE transferencia CASCADE CONSTRAINTS PURGE;
DROP TABLE perdas CASCADE CONSTRAINTS PURGE;
DROP TABLE movimentacao_estoque CASCADE CONSTRAINTS PURGE;
DROP TABLE certificacao CASCADE CONSTRAINTS PURGE;
DROP TABLE fornecedor_produto CASCADE CONSTRAINTS PURGE;
DROP TABLE contacto CASCADE CONSTRAINTS PURGE;
DROP TABLE fornecedor CASCADE CONSTRAINTS PURGE;
DROP TABLE descricao CASCADE CONSTRAINTS PURGE;
DROP TABLE produto CASCADE CONSTRAINTS PURGE;
DROP TABLE subcategoria CASCADE CONSTRAINTS PURGE;
DROP TABLE categoria CASCADE CONSTRAINTS PURGE;
DROP TABLE transacao CASCADE CONSTRAINTS PURGE;
DROP TABLE data_validade_licenca CASCADE CONSTRAINTS PURGE;
DROP TABLE licenca CASCADE CONSTRAINTS PURGE;
DROP TABLE data_validade CASCADE CONSTRAINTS PURGE;
DROP TABLE documentacao CASCADE CONSTRAINTS PURGE;
DROP TABLE registro CASCADE CONSTRAINTS PURGE;
DROP TABLE data_fim CASCADE CONSTRAINTS PURGE;
DROP TABLE vendedor_temporario CASCADE CONSTRAINTS PURGE;
DROP TABLE vendedor_fixo CASCADE CONSTRAINTS PURGE;
DROP TABLE vendedor_ambulante CASCADE CONSTRAINTS PURGE;
DROP TABLE vendedor CASCADE CONSTRAINTS PURGE;
DROP TABLE loja CASCADE CONSTRAINTS PURGE;
DROP TABLE users CASCADE CONSTRAINTS PURGE;
DROP TABLE area CASCADE CONSTRAINTS PURGE;

-- ---------------------------------------------------------------------
-- 5. ELIMINACAO DE SEQUENCIAS
-- O QUE FAZ POR COMPLETO:
-- Remove todos os geradores de sequencia numerica (sequences) responsaveis
-- pelas chaves primarias das tabelas do sistema, permitindo que na proxima
-- execucao da instalacao as sequencias sejam reiniciadas a partir do valor base.
-- ---------------------------------------------------------------------
DROP SEQUENCE seq_users;
DROP SEQUENCE seq_loja;
DROP SEQUENCE seq_vendedor;
DROP SEQUENCE seq_licenca;
DROP SEQUENCE seq_transacao;
DROP SEQUENCE seq_categoria;
DROP SEQUENCE seq_subcategoria;
DROP SEQUENCE seq_produto;
DROP SEQUENCE seq_fornecedor_produto;
DROP SEQUENCE seq_certificacao;
DROP SEQUENCE seq_movimentacao_estoque;
DROP SEQUENCE seq_estoque_vendedor;
DROP SEQUENCE seq_produto_transacao;
DROP SEQUENCE seq_transacao_licenca;
DROP SEQUENCE seq_rota;
DROP SEQUENCE seq_ponto_venda;
DROP SEQUENCE seq_inspecao;

PROMPT Todos os objectos eliminados.
SET ECHO ON
