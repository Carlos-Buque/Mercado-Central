-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 13 - SIMULACAO DE GESTAO ADMINISTRATIVA, CURSORES E REGRAS DE NEGOCIO
-- =====================================================================

-- ---------------------------------------------------------------------
-- SCRIPT: 13_simulacao_gestao13.sql
-- O QUE FAZ POR COMPLETO:
-- Executa uma simulacao abrangente e rigorosa de testes de gestao administrativa,
-- validacao de regras de negocio avancadas, emissao de relatorios via cursores
-- e deteccao de excecoes (ORA-20001 a ORA-20014) implementadas nos scripts 10, 11 e 12.
-- Esta estruturado em 7 Cenas de simulacao:
--   - CENA 1: Gestao de categorias e subcategorias com validacao de duplicados e nulos;
--   - CENA 2: Gestao de fornecedores, contactos, certificacoes sanitarias e eliminacao;
--   - CENA 3: Gestao logistica de rotas, escalas horarias e pontos de venda de ambulantes;
--   - CENA 4: Validacao da regra de bloqueio de vendas para vendedores com contrato terminado;
--   - CENA 5: Transferencia e desvinculacao de vendedores, renovacao e expirao de licencas;
--   - CENA 6: Seguranca de acessos (alteracao de password, edicao administrativa) e fecho de loja;
--   - CENA 7: Emissao de relatorios complexos com cursores (recibo, fecho do dia, alerta de licencas).
-- ---------------------------------------------------------------------

SET ECHO OFF
SET DEFINE OFF
SET SERVEROUTPUT ON SIZE 1000000
SET LINESIZE 200
SET PAGESIZE 60
SET FEEDBACK OFF

COLUMN vendedor         FORMAT A20
COLUMN localizacao      FORMAT A26
COLUMN tipo_categoria   FORMAT A22
COLUMN tipo_subcategoria FORMAT A20
COLUMN entidade_emissora FORMAT A26
COLUMN nome             FORMAT A26

VARIABLE v_cat        NUMBER
VARIABLE v_subcat     NUMBER
VARIABLE v_cert       NUMBER
VARIABLE v_rota       NUMBER
VARIABLE v_ponto1     NUMBER
VARIABLE v_ponto2     NUMBER
VARIABLE v_vend_tmp   NUMBER
VARIABLE v_lic_tmp    NUMBER
VARIABLE v_venda_tmp  NUMBER
VARIABLE v_loja_teste NUMBER
VARIABLE v_uid_loja01 NUMBER
VARIABLE v_uid_loja12 NUMBER

-- =====================================================================
-- CENA 1: CATEGORIAS E SUBCATEGORIAS
-- O QUE FAZ POR COMPLETO:
-- Testa o registo com sucesso de uma nova categoria ('Higiene e Limpeza') e subcategoria
-- ('Sabonetes'), seguido do teste de robustez que valida a rejeicao de categorias repetidas
-- (case-insensitive), subcategorias associadas a categorias inexistentes e nomes vazios ou nulos.
-- =====================================================================
PROMPT
PROMPT ======================================================================
PROMPT CENA 1 - CATEGORIAS E SUBCATEGORIAS
PROMPT ======================================================================
BEGIN
    pr_registar_categoria('Higiene e Limpeza', :v_cat);
    DBMS_OUTPUT.PUT_LINE('[OK] Categoria registada com id ' || :v_cat);
    pr_registar_subcategoria('Sabonetes', :v_cat, :v_subcat);
    DBMS_OUTPUT.PUT_LINE('[OK] Subcategoria Sabonetes registada com id ' || :v_subcat);
END;
/
DECLARE
    v_id NUMBER;
BEGIN
    pr_registar_categoria('higiene e limpeza', v_id);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] categoria repetida aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] categoria repetida -> ' || SQLERRM);
END;
/
DECLARE
    v_id NUMBER;
BEGIN
    pr_registar_subcategoria('Detergentes', 99, v_id);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] categoria inexistente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] categoria inexistente -> ' || SQLERRM);
END;
/
DECLARE
    v_id NUMBER;
BEGIN
    pr_registar_categoria('   ', v_id);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] nome vazio aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] nome vazio -> ' || SQLERRM);
END;
/
COMMIT;

SELECT c.categoria_id, c.tipo_categoria, s.tipo_subcategoria
  FROM categoria c, subcategoria s
 WHERE s.categoria_id (+) = c.categoria_id AND c.categoria_id = :v_cat;

-- =====================================================================
-- CENA 2: FORNECEDORES E CERTIFICACOES
-- O QUE FAZ POR COMPLETO:
-- Regista um novo fornecedor com contactos e certificacoes de qualidade e saude.
-- Em seguida, testa as restricoes de negocio: NUIT duplicado, NUIT com menos de 9 digitos,
-- numero de telefone invalido, contacto duplicado, certificacao sem alvo (nem fornecedor nem produto),
-- e certificacao com data de validade retroativa. Por fim, tenta apagar fornecedor com compras
-- (bloqueado) e apaga fornecedor sem movimentacoes com limpeza em cascata de contactos e certificacoes.
-- =====================================================================
PROMPT
PROMPT ======================================================================
PROMPT CENA 2 - FORNECEDORES E CERTIFICACOES
PROMPT ======================================================================
BEGIN
    pr_registar_fornecedor(400999888, 'Higiene Total Lda', '846000111');
    DBMS_OUTPUT.PUT_LINE('[OK] Fornecedor 400999888 registado');
    pr_adicionar_contacto_fornecedor(400999888, '826000111');
    DBMS_OUTPUT.PUT_LINE('[OK] Segundo contacto adicionado');
    pr_registar_certificacao('Instituto de Qualidade', ADD_MONTHS(TRUNC(SYSDATE), 12), 400999888, NULL, :v_cert);
    DBMS_OUTPUT.PUT_LINE('[OK] Certificacao ' || :v_cert || ' do fornecedor registada');
    pr_registar_certificacao('Ministerio da Saude', ADD_MONTHS(TRUNC(SYSDATE), 6), NULL, 4, :v_cert);
    DBMS_OUTPUT.PUT_LINE('[OK] Certificacao ' || :v_cert || ' do produto 4 registada');
END;
/
BEGIN
    pr_registar_fornecedor(400999888, 'Outro Nome', '847000222');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] NUIT repetido aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] NUIT repetido -> ' || SQLERRM);
END;
/
BEGIN
    pr_registar_fornecedor(12345, 'Curto', '847000222');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] NUIT curto aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] NUIT invalido -> ' || SQLERRM);
END;
/
BEGIN
    pr_registar_fornecedor(400888777, 'Telefone Mau', '84abc');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] telefone invalido aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] telefone invalido -> ' || SQLERRM);
END;
/
BEGIN
    pr_adicionar_contacto_fornecedor(400999888, '846000111');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] contacto repetido aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] contacto repetido -> ' || SQLERRM);
END;
/
DECLARE
    v_id NUMBER;
BEGIN
    pr_registar_certificacao('Entidade X', ADD_MONTHS(TRUNC(SYSDATE), 6), NULL, NULL, v_id);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] certificacao sem alvo aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] sem fornecedor nem produto -> ' || SQLERRM);
END;
/
DECLARE
    v_id NUMBER;
BEGIN
    pr_registar_certificacao('Entidade X', TRUNC(SYSDATE) - 1, 400999888, NULL, v_id);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] certificacao expirada aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] certificacao ja expirada -> ' || SQLERRM);
END;
/
BEGIN
    pr_apagar_fornecedor(400234567);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] apagou fornecedor com compras');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] fornecedor com compras -> ' || SQLERRM);
END;
/
BEGIN
    pr_apagar_fornecedor(400999888);
    DBMS_OUTPUT.PUT_LINE('[OK] Fornecedor 400999888 (sem compras) apagado, com contactos e certificacao');
END;
/
COMMIT;

-- =====================================================================
-- CENA 3: ROTAS DO VENDEDOR AMBULANTE 8
-- O QUE FAZ POR COMPLETO:
-- Modela o ciclo logistico de um vendedor ambulante criando rota, horarios e pontos
-- de paragem autorizados. Testa o bloqueio de sobreposicao horaria na mesma rota,
-- rejeicao de dias de semana invalidos, formato de hora incorreto, hora de fim anterior
-- a de inicio, atribuicao indevida de rota a vendedor fixo, pontos de venda repetidos e
-- rotas inexistentes. Ao final, remove ponto de venda e apaga a rota em cascata.
-- =====================================================================
PROMPT
PROMPT ======================================================================
PROMPT CENA 3 - ROTAS DO VENDEDOR AMBULANTE 8
PROMPT ======================================================================
BEGIN
    pr_registar_rota(8, :v_rota);
    DBMS_OUTPUT.PUT_LINE('[OK] Rota ' || :v_rota || ' registada para o ambulante 8');
    pr_adicionar_horario_rota(:v_rota, 'Terca', '06:00', '09:00');
    pr_adicionar_horario_rota(:v_rota, 'Domingo', '08:00', '12:00');
    DBMS_OUTPUT.PUT_LINE('[OK] Horarios Terca 06:00-09:00 e Domingo 08:00-12:00');
    pr_adicionar_ponto_venda(:v_rota, 'Rotunda da Junta', :v_ponto1);
    pr_adicionar_ponto_venda(:v_rota, 'Paragem do Xipamanine', :v_ponto2);
    DBMS_OUTPUT.PUT_LINE('[OK] Pontos de venda ' || :v_ponto1 || ' e ' || :v_ponto2 || ' adicionados');
END;
/
BEGIN
    pr_adicionar_horario_rota(:v_rota, 'Segunda', '08:00', '12:00');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] horario sobreposto aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] sobrepoe a rota 1 de Segunda -> ' || SQLERRM);
END;
/
BEGIN
    pr_adicionar_horario_rota(:v_rota, 'Feriado', '08:00', '12:00');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] dia invalido aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] dia invalido -> ' || SQLERRM);
END;
/
BEGIN
    pr_adicionar_horario_rota(:v_rota, 'Quinta', '25:00', '26:00');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] hora invalida aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] hora invalida -> ' || SQLERRM);
END;
/
BEGIN
    pr_adicionar_horario_rota(:v_rota, 'Quinta', '12:00', '09:00');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] fim antes do inicio aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] fim antes do inicio -> ' || SQLERRM);
END;
/
DECLARE
    v_id NUMBER;
BEGIN
    pr_registar_rota(1, v_id);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] vendedor fixo ficou com rota');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] vendedor nao ambulante -> ' || SQLERRM);
END;
/
BEGIN
    pr_adicionar_ponto_venda(:v_rota, 'rotunda da junta', :v_ponto1);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] ponto repetido aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] ponto repetido -> ' || SQLERRM);
END;
/
BEGIN
    pr_adicionar_horario_rota(999, 'Quinta', '08:00', '09:00');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] rota inexistente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] rota inexistente -> ' || SQLERRM);
END;
/
COMMIT;

PROMPT Rotas e pontos de venda do ambulante 8:
SELECT rota_id, vendedor, dia, inicio, fim FROM vw_rotas_ambulantes WHERE id_vendedor = 8 ORDER BY rota_id, dia;
SELECT ponto_id, rota_id, localizacao FROM vw_pontos_venda WHERE id_vendedor = 8 ORDER BY rota_id, ponto_id;

BEGIN
    pr_remover_ponto_venda(:v_ponto2);
    DBMS_OUTPUT.PUT_LINE('[OK] Ponto ' || :v_ponto2 || ' removido');
    pr_apagar_rota(:v_rota);
    DBMS_OUTPUT.PUT_LINE('[OK] Rota ' || :v_rota || ' apagada com horarios e pontos de venda');
END;
/
COMMIT;

-- =====================================================================
-- CENA 4: VENDEDOR TEMPORARIO COM CONTRATO TERMINADO
-- O QUE FAZ POR COMPLETO:
-- Regista um vendedor temporario na loja 12 cuja data de fim de contrato expirou
-- no dia anterior (SYSDATE - 1), atribuindo-lhe uma licenca formal valida.
-- Testa o trigger trg_transacao_valida_vendedor ao tentar iniciar uma venda com este
-- vendedor, comprovando que o sistema impede a operacao comercial devido a expiracao contratual.
-- =====================================================================
PROMPT
PROMPT ======================================================================
PROMPT CENA 4 - VENDEDOR TEMPORARIO COM CONTRATO TERMINADO
PROMPT ======================================================================
BEGIN
    pr_registar_vendedor(12, 'Temporario', 'Samuel Chongo', '555666777', DATE '1992-05-20',
                         'Malhangalene', '14', 'ALV-2026-050', DATE '2026-01-01', DATE '2028-01-01',
                         TRUNC(SYSDATE) - 30, TRUNC(SYSDATE) - 1, :v_vend_tmp);
    DBMS_OUTPUT.PUT_LINE('[OK] Vendedor temporario ' || :v_vend_tmp || ' registado na loja 12 (contrato terminou ontem)');
    pr_registar_licenca(:v_vend_tmp, 'Comercial', TRUNC(SYSDATE) - 60, ADD_MONTHS(TRUNC(SYSDATE), 12), :v_lic_tmp);
    DBMS_OUTPUT.PUT_LINE('[OK] Licenca ' || :v_lic_tmp || ' registada (valida)');
END;
/
BEGIN
    pr_iniciar_venda(:v_vend_tmp, :v_venda_tmp);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] vendeu com o contrato terminado');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] trg_transacao_valida_vendedor -> ' || SQLERRM);
END;
/
COMMIT;

-- =====================================================================
-- CENA 5: GERIR VENDEDORES E LICENCAS
-- O QUE FAZ POR COMPLETO:
-- Simula a gestao de lotacao de vendedores: transfere o vendedor temporario entre lojas,
-- comprova que uma loja pode acolher multiplos vendedores, impede a transferencia para
-- a propria loja de origem, rejeita lojas inexistentes e bloqueia a transferencia de
-- vendedores com historico consolidado de vendas. Em seguida, renova licencas, rejeita
-- datas retroativas e apaga vendedores sem vendas removendo em cascata as suas licencas.
-- =====================================================================
PROMPT
PROMPT ======================================================================
PROMPT CENA 5 - GERIR VENDEDORES E LICENCAS
PROMPT ======================================================================
BEGIN
    pr_transferir_vendedor(:v_vend_tmp, 11);
    DBMS_OUTPUT.PUT_LINE('[OK] Vendedor ' || :v_vend_tmp || ' transferido da loja 12 para a loja 11');
END;
/
PROMPT Uma loja pode ter varios vendedores: a loja 1 ja tem um e recebe este tambem.
BEGIN
    pr_transferir_vendedor(:v_vend_tmp, 1);
    DBMS_OUTPUT.PUT_LINE('[OK] Vendedor ' || :v_vend_tmp || ' passou para a loja 1 (que ja tinha outro vendedor)');
END;
/
BEGIN
    pr_transferir_vendedor(:v_vend_tmp, 1);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] transferiu para a loja onde ja estava');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] ja pertence a essa loja -> ' || SQLERRM);
END;
/
BEGIN
    pr_transferir_vendedor(:v_vend_tmp, 999);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] transferiu para loja inexistente');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] loja inexistente -> ' || SQLERRM);
END;
/
PROMPT O vendedor 1 ja tem vendas na loja 1: nao pode mudar de loja (o stock ficaria errado).
BEGIN
    pr_transferir_vendedor(1, 2);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] transferiu vendedor com vendas');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] vendedor com vendas -> ' || SQLERRM);
END;
/
PROMPT A licenca 2 do script de dados esta expirada. Renovar:
BEGIN
    pr_renovar_licenca(2, ADD_MONTHS(TRUNC(SYSDATE), 12));
    DBMS_OUTPUT.PUT_LINE('[OK] Licenca 2 renovada por mais 12 meses');
END;
/
BEGIN
    pr_renovar_licenca(2, TRUNC(SYSDATE) + 5);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] validade anterior a actual aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] validade nao posterior -> ' || SQLERRM);
END;
/
BEGIN
    pr_renovar_licenca(99999, ADD_MONTHS(TRUNC(SYSDATE), 12));
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] licenca inexistente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] licenca inexistente -> ' || SQLERRM);
END;
/
BEGIN
    pr_apagar_vendedor(1);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] apagou vendedor com vendas');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] vendedor com vendas -> ' || SQLERRM);
END;
/
BEGIN
    pr_apagar_vendedor(:v_vend_tmp);
    DBMS_OUTPUT.PUT_LINE('[OK] Vendedor ' || :v_vend_tmp || ' (sem vendas) apagado com as suas licencas');
END;
/
BEGIN
    pr_apagar_vendedor(:v_vend_tmp);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] apagou vendedor que ja nao existia');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] vendedor inexistente -> ' || SQLERRM);
END;
/
COMMIT;

-- =====================================================================
-- CENA 6: MUDAR PASSWORD E APAGAR LOJA
-- O QUE FAZ POR COMPLETO:
-- Recupera os IDs gerados de utilizador para 'loja01' e 'loja12'.
-- Valida a politica de seguranca da procedure pr_mudar_password: senha atual errada,
-- senha atual em falta, senha nova curta (disparada pelo trigger trg_users_bu_password)
-- e senha nova igual a antiga. Realiza alteracao com sucesso, testa novo login e restaura a senha.
-- Valida pr_editar_user pelo administrador e testa pr_apagar_loja impedindo a exclusao
-- de lojas com movimentacoes de stock e permitindo o encerramento limpo de lojas de teste.
-- =====================================================================
PROMPT
PROMPT ======================================================================
PROMPT CENA 6 - MUDAR PASSWORD E APAGAR LOJA
PROMPT ======================================================================
BEGIN
    SELECT user_id INTO :v_uid_loja01 FROM users WHERE nome = 'loja01';
    SELECT user_id INTO :v_uid_loja12 FROM users WHERE nome = 'loja12';
END;
/
BEGIN
    pr_mudar_password(:v_uid_loja01, 'errada', 'NovaPass#1');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] mudou password com a actual errada');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] password actual errada -> ' || SQLERRM);
END;
/
BEGIN
    pr_mudar_password(:v_uid_loja01, NULL, 'NovaPass#9');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] mudou password sem indicar a actual');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] password actual em falta -> ' || SQLERRM);
END;
/
BEGIN
    pr_mudar_password(:v_uid_loja01, 'Loja01#26', 'abc');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] password curta aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] password curta (trigger) -> ' || SQLERRM);
END;
/
BEGIN
    pr_mudar_password(:v_uid_loja01, 'Loja01#26', 'Loja01#26');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] password igual aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] password igual -> ' || SQLERRM);
END;
/
DECLARE
    v_uid NUMBER; v_tipo VARCHAR2(5); v_lid NUMBER;
BEGIN
    pr_mudar_password(:v_uid_loja01, 'Loja01#26', 'NovaPass#1');
    DBMS_OUTPUT.PUT_LINE('[OK] Password do user ' || :v_uid_loja01 || ' (loja01) alterada');
    pr_login('loja01', 'NovaPass#1', v_uid, v_tipo, v_lid);
    DBMS_OUTPUT.PUT_LINE('[OK] Login com a password nova -> loja ' || v_lid);
    pr_mudar_password(:v_uid_loja01, 'NovaPass#1', 'Loja01#26');
    DBMS_OUTPUT.PUT_LINE('[OK] Password reposta ao valor original');
END;
/
COMMIT;

PROMPT
PROMPT O Adm edita o user da loja 12 (loja12): nome e password.
BEGIN
    pr_editar_user(:v_uid_loja12, 'loja12novo', 'NovaPass#2');
    DBMS_OUTPUT.PUT_LINE('[OK] User ' || :v_uid_loja12 || ' passou a chamar-se loja12novo e tem password nova');
    pr_editar_user(:v_uid_loja12, 'loja12', 'Loja12#26');
    DBMS_OUTPUT.PUT_LINE('[OK] User ' || :v_uid_loja12 || ' reposto (loja12 / Loja12#26)');
END;
/
BEGIN
    pr_editar_user(:v_uid_loja12, 'admin', NULL);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] nome de outro user aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] nome ja usado -> ' || SQLERRM);
END;
/
BEGIN
    pr_editar_user(999, 'qualquer', NULL);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] user inexistente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] user inexistente -> ' || SQLERRM);
END;
/
BEGIN
    pr_editar_user(:v_uid_loja12, NULL, 'abc');
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] password curta aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] password curta (trigger) -> ' || SQLERRM);
END;
/
COMMIT;

PROMPT
PROMPT Apagar a loja 11 (recebeu transferencias de estoque) e uma loja de teste sem historico:
BEGIN
    pr_apagar_loja(11);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] apagou loja com movimentos');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] loja com historico -> ' || SQLERRM);
END;
/
BEGIN
    pr_apagar_loja(999);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] apagou loja inexistente');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] loja inexistente -> ' || SQLERRM);
END;
/
BEGIN
    pr_registar_loja('lojateste', 'Teste#2026', 'Teste/Corredor Z', 5, :v_loja_teste);
    DBMS_OUTPUT.PUT_LINE('[OK] Loja de teste ' || :v_loja_teste || ' criada (com o user lojateste)');
    pr_apagar_loja(:v_loja_teste);
    DBMS_OUTPUT.PUT_LINE('[OK] Loja de teste apagada, e o user lojateste tambem');
END;
/
SELECT COUNT(*) AS user_lojateste_ainda_existe FROM users WHERE nome = 'lojateste';
COMMIT;

-- =====================================================================
-- CENA 7: CURSORES - RECIBO, FECHO DO DIA E AVISO DE LICENCAS
-- O QUE FAZ POR COMPLETO:
-- Executa e testa as tres procedures de relatorios baseadas em cursores explicitos:
--   1. pr_imprimir_recibo: formata o cabecalho, detalhe dos produtos vendidos, totalizador
--      e identificacao da licenca municipal da venda 1; valida a excecao para venda inexistente;
--   2. pr_fecho_dia: totaliza o volume financeiro e quantidade de transacoes por loja para
--      uma data historica especifica e para o dia de hoje (SYSDATE por omissao);
--   3. pr_avisar_licencas_expirar: percorre e sinaliza todas as licencas municipais que
--      expiram na janela temporal dos proximos 60 dias ou que ja se encontram vencidas.
-- =====================================================================
PROMPT
PROMPT ======================================================================
PROMPT CENA 7 - CURSORES: recibo, fecho do dia e aviso de licencas
PROMPT ======================================================================
PROMPT Recibo da venda 1 (do script de dados):
BEGIN
    pr_imprimir_recibo(1);
END;
/
BEGIN
    pr_imprimir_recibo(999999);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] recibo de venda inexistente');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] venda inexistente -> ' || SQLERRM);
END;
/
PROMPT Fecho do dia mais recente com vendas:
DECLARE
    v_ultimo DATE;
BEGIN
    SELECT TRUNC(MAX(data)) INTO v_ultimo FROM transacao;
    pr_fecho_dia(v_ultimo);
END;
/
PROMPT Fecho do dia de hoje (por defeito):
BEGIN
    pr_fecho_dia;
END;
/
PROMPT Aviso de licencas (proximos 60 dias):
BEGIN
    pr_avisar_licencas_expirar(60);
END;
/

PROMPT
PROMPT Simulacao de gestao concluida.
COMMIT;
SET FEEDBACK ON
SET ECHO ON
