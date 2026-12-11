-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 07 - SIMULACAO DE UM DIA NO MERCADO CENTRAL (OPERACAO DIARIA E STOCK POR LOJA)
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF
SET SERVEROUTPUT ON SIZE 1000000
SET LINESIZE 200
SET PAGESIZE 60
SET FEEDBACK OFF

COLUMN localizacao   FORMAT A22
COLUMN username      FORMAT A10
COLUMN vendedor      FORMAT A18
COLUMN descricao     FORMAT A24
COLUMN observacao    FORMAT A30
COLUMN estado        FORMAT A14
COLUMN alerta        FORMAT A18
COLUMN tipo          FORMAT A10
COLUMN resultado_inspecao FORMAT A14

VARIABLE v_loja_nova   NUMBER
VARIABLE v_vend_novo   NUMBER
VARIABLE v_lic         NUMBER
VARIABLE v_prod        NUMBER
VARIABLE v_prod_iog    NUMBER
VARIABLE v_prod_erro   NUMBER
VARIABLE v_venda1      NUMBER
VARIABLE v_venda2      NUMBER
VARIABLE v_insp        NUMBER

PROMPT
PROMPT ======================================================================
PROMPT CENA 1 - LOGIN (Administrador e User de Loja)
PROMPT ======================================================================
-- ---------------------------------------------------------------------
-- CENA 1: LOGIN E PERFIS DE ACESSO
-- O QUE FAZ POR COMPLETO:
-- Testa a procedure pr_login para autenticacao do Administrador ('admin') e de
-- um operador de loja ('loja01'). Demonstra que o administrador recebe p_loja_id
-- nulo (visao global de todas as lojas) e o operador recebe o ID da sua respetiva
-- loja. Em seguida, testa a rejeicao de credenciais incorretas (erro ORA-20001)
-- e consulta as views administrativas vw_lojas_admin e vw_lojas_verificadas.
-- ---------------------------------------------------------------------
DECLARE
    v_uid NUMBER; v_tipo VARCHAR2(5); v_lid NUMBER;
BEGIN
    pr_login('admin', 'Adm@2026', v_uid, v_tipo, v_lid);
    DBMS_OUTPUT.PUT_LINE('[OK] admin -> user ' || v_uid || ', tipo ' || v_tipo
        || ', loja ' || NVL(TO_CHAR(v_lid), '(nenhuma: ve todas as lojas)'));

    pr_login('loja01', 'Loja01#26', v_uid, v_tipo, v_lid);
    DBMS_OUTPUT.PUT_LINE('[OK] loja01 -> user ' || v_uid || ', tipo ' || v_tipo
        || ', loja ' || NVL(TO_CHAR(v_lid), '(nenhuma)'));
END;
/
BEGIN
    DECLARE v_uid NUMBER; v_tipo VARCHAR2(5); v_lid NUMBER;
    BEGIN
        pr_login('loja01', 'password-errada', v_uid, v_tipo, v_lid);
        DBMS_OUTPUT.PUT_LINE('[ATENCAO] login com password errada foi aceite');
    END;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] ' || SQLERRM);
END;
/
PROMPT
PROMPT Ecra do administrador: todas as lojas e o seu estado
SELECT loja_id, localizacao, username, n_vendedores, estado FROM vw_lojas_admin ORDER BY loja_id;
PROMPT Lojas verificadas (ultima inspeccao Conforme)
SELECT loja_id, localizacao, username, n_vendedores, data_inspecao FROM vw_lojas_verificadas ORDER BY loja_id;

PROMPT
PROMPT ======================================================================
PROMPT CENA 2 - REGISTAR UMA LOJA NOVA (user + loja) e regras User/Loja
PROMPT ======================================================================
-- ---------------------------------------------------------------------
-- CENA 2: REGISTO DE NOVA LOJA E REGRAS DE INTEGRIDADE
-- O QUE FAZ POR COMPLETO:
-- Demonstra a criacao atomica de uma nova loja e respetivo utilizador atraves
-- de pr_registar_loja. Em seguida, valida e comprova os seguintes bloqueios:
--   1. Rejeicao de nome de utilizador duplicado (-20010).
--   2. Rejeicao de localizacao fisica ja ocupada por outra loja (-20010).
--   3. Rejeicao de localizacao nova sem metragem de area (> 0) (-20006).
--   4. Bloqueio por trigger contra atribuir lojas a contas de Administrador (-20011).
--   5. Bloqueio contra lojas orfas de utilizador.
--   6. Regra 1:1 de utilizador por loja.
--   7. Protecao contra exclusao de utilizador com loja e loja com vendedores.
-- ---------------------------------------------------------------------
BEGIN
    pr_registar_loja('loja13', 'Loja13#26', 'Frescos/Corredor C', 11.5, :v_loja_nova);
    DBMS_OUTPUT.PUT_LINE('[OK] Loja registada com id ' || :v_loja_nova || ' (e user loja13)');
END;
/
BEGIN
    pr_registar_loja('loja13', 'Outra#2026', 'Peixe/Corredor C', 9, :v_loja_nova);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] aceitou user duplicado');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] nome duplicado -> ' || SQLERRM);
END;
/
BEGIN
    pr_registar_loja('loja14', 'Loja14#26', 'Frescos/Corredor A', NULL, :v_loja_nova);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] aceitou localizacao ocupada');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] localizacao ocupada -> ' || SQLERRM);
END;
/
BEGIN
    pr_registar_loja('loja14', 'Loja14#26', 'Peixe/Corredor C', NULL, :v_loja_nova);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] aceitou localizacao nova sem area');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] localizacao nova sem area -> ' || SQLERRM);
END;
/
PROMPT
PROMPT Tentar ligar uma loja ao ADMIN com INSERT directo:
BEGIN
    INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Peixe/Corredor A', (SELECT user_id FROM users WHERE nome = 'admin'));
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] o Adm ficou com uma loja');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] trigger trg_loja_valida_user -> ' || SQLERRM);
END;
/
PROMPT Tentar criar uma loja SEM user:
BEGIN
    INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Peixe/Corredor A', NULL);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] criou loja sem user');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] loja sem user -> ' || SQLERRM);
END;
/
PROMPT Tentar dar a loja 1 o user da loja 2 (um user so gere uma loja):
BEGIN
    UPDATE loja SET user_id = (SELECT user_id FROM users WHERE nome = 'loja02') WHERE loja_id = 1;
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] duas lojas com o mesmo user');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] UNIQUE(user_id) -> ' || SQLERRM);
END;
/
PROMPT Tentar apagar o user da loja 1 e depois a propria loja 1:
BEGIN
    DELETE FROM users WHERE nome = 'loja01';
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] apagou user com loja');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] trg_users_bd -> ' || SQLERRM);
END;
/
BEGIN
    DELETE FROM loja WHERE loja_id = 1;
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] apagou loja com vendedor');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] trg_loja_bd -> ' || SQLERRM);
END;
/
COMMIT;

PROMPT
PROMPT ======================================================================
PROMPT CENA 3 - REGISTAR VENDEDOR NA LOJA NOVA (e a regra da licenca)
PROMPT ======================================================================
-- ---------------------------------------------------------------------
-- CENA 3: REGISTO DE VENDEDOR E CONDICAO DE LICENCIAMENTO
-- O QUE FAZ POR COMPLETO:
-- Regista um novo vendedor ('Helena Bila') na loja recem-criada atraves de
-- pr_registar_vendedor. Comprova que uma loja pode ter mais de um vendedor
-- cadastrado. Demonstra a regra do enunciado de que nenhum vendedor pode iniciar
-- vendas sem possuir pelo menos uma licenca municipal valida, testando o bloqueio
-- antes da emissao e o sucesso da abertura de venda apos a execucao de
-- pr_registar_licenca.
-- ---------------------------------------------------------------------
BEGIN
    pr_registar_vendedor(:v_loja_nova, 'Fixo', 'Helena Bila', '111222333', DATE '1990-04-10',
                         'Alto Mae', '21', 'ALV-2026-011', DATE '2026-10-01', DATE '2028-10-01',
                         NULL, NULL, :v_vend_novo);
    DBMS_OUTPUT.PUT_LINE('[OK] Vendedor registado com id ' || :v_vend_novo || ' na loja ' || :v_loja_nova);
END;
/
PROMPT Uma loja pode ter VARIOS vendedores: segundo vendedor na mesma loja nova.
DECLARE
    v_id NUMBER;
BEGIN
    pr_registar_vendedor(:v_loja_nova, 'Fixo', 'Marcos Nhantumbo', '111222334', DATE '1993-02-14',
                         'Central', '10', 'ALV-2026-012', DATE '2026-10-01', DATE '2028-10-01',
                         NULL, NULL, v_id);
    DBMS_OUTPUT.PUT_LINE('[OK] Segundo vendedor da loja ' || :v_loja_nova || ' registado com id ' || v_id);
END;
/
PROMPT
PROMPT Tentativa de vender SEM licenca valida (deve ser recusada):
DECLARE
    v_venda NUMBER;
BEGIN
    pr_iniciar_venda(:v_vend_novo, v_venda);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] vendedor sem licenca conseguiu vender');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] fn_licenca_valida -> ' || SQLERRM);
END;
/
PROMPT
PROMPT Registar licenca comercial para a Helena:
BEGIN
    pr_registar_licenca(:v_vend_novo, 'Comercial', DATE '2026-10-01', DATE '2027-10-01', :v_lic);
    DBMS_OUTPUT.PUT_LINE('[OK] Licenca ' || :v_lic || ' registada');
END;
/
BEGIN
    pr_registar_licenca(:v_vend_novo, 'Comercial', DATE '2026-10-01', DATE '2028-10-01', :v_lic);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] segunda licenca do mesmo tipo aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] licenca repetida -> ' || SQLERRM);
END;
/
BEGIN
    pr_registar_licenca(:v_vend_novo, 'Comercial', DATE '2025-01-01', DATE '2025-06-01', :v_lic);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] licenca expirada aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] licenca expirada -> ' || SQLERRM);
END;
/
COMMIT;
SELECT id_vendedor, nome, tipo_vendedor, loja_id, licencas_validas FROM vw_vendedores WHERE id_vendedor = :v_vend_novo;

PROMPT
PROMPT ======================================================================
PROMPT CENA 4 - REGISTAR PRODUTOS (e erros de registo)
PROMPT ======================================================================
-- ---------------------------------------------------------------------
-- CENA 4: CATALOGO DE PRODUTOS E REGRAS DE VALIDACAO
-- O QUE FAZ POR COMPLETO:
-- Utiliza pr_registar_produto para cadastrar novos artigos no mercado central
-- ('Cebola 1kg', 'Iogurte natural 500ml' e um artigo de teste por engano).
-- Testa e comprova a rejeicao de produtos duplicados (mesma descricao e marca),
-- categorias inexistentes, peso unitario invalido (zero ou negativo) e produtos
-- com prazo de validade ja expirado no momento do registo.
-- ---------------------------------------------------------------------
BEGIN
    pr_registar_produto('Cebola 1kg', 'Mocambique - Boane', 'Agro Machava', 1.0, 1, ADD_MONTHS(TRUNC(SYSDATE), 1), :v_prod);
    DBMS_OUTPUT.PUT_LINE('[OK] Produto Cebola registado com codigo ' || :v_prod);
    pr_registar_produto('Iogurte natural 500ml', 'Mocambique - Maputo', 'Danone', 0.5, 1, ADD_MONTHS(TRUNC(SYSDATE), 1), :v_prod_iog);
    DBMS_OUTPUT.PUT_LINE('[OK] Produto Iogurte registado com codigo ' || :v_prod_iog);
    pr_registar_produto('Cebola 1kk (engano)', 'Mocambique - Boane', 'Agro Machava', 1.0, 1, NULL, :v_prod_erro);
    DBMS_OUTPUT.PUT_LINE('[OK] Produto registado por engano, codigo ' || :v_prod_erro);
END;
/
DECLARE
    v_cod NUMBER;
BEGIN
    pr_registar_produto('Cebola 1kg', 'Mocambique - Boane', 'Agro Machava', 1.0, 1, NULL, v_cod);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] produto duplicado aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] produto duplicado -> ' || SQLERRM);
END;
/
DECLARE
    v_cod NUMBER;
BEGIN
    pr_registar_produto('Produto X', 'Local', 'Marca', 1.0, 99, NULL, v_cod);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] categoria inexistente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] categoria inexistente -> ' || SQLERRM);
END;
/
DECLARE
    v_cod NUMBER;
BEGIN
    pr_registar_produto('Produto Y', 'Local', 'Marca', 0, 1, NULL, v_cod);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] peso zero aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] peso invalido -> ' || SQLERRM);
END;
/
DECLARE
    v_cod NUMBER;
BEGIN
    pr_registar_produto('Produto Z', 'Local', 'Marca', 1, 1, TRUNC(SYSDATE) - 1, v_cod);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] produto ja expirado aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] prazo ja expirado -> ' || SQLERRM);
END;
/
COMMIT;

PROMPT
PROMPT ======================================================================
PROMPT CENA 5 - COMPRAS A FORNECEDORES (a loja 2 compra e fica com o stock)
PROMPT ======================================================================
-- ---------------------------------------------------------------------
-- CENA 5: ABASTECIMENTO E ENTRADA DE STOCK POR LOJA
-- O QUE FAZ POR COMPLETO:
-- Simula o abastecimento da Loja 2 atraves de pr_registar_compra_fornecedor,
-- registando compras de Cebola e Iogurte junto ao fornecedor homologado.
-- Comprova que o stock da Loja 2 e incrementado, enquanto a Loja 1 permanece
-- com saldo zero (isolamento de inventario entre lojas). Testa erros de
-- fornecedor inexistente, produto inexistente e quantidade de compra negativa.
-- ---------------------------------------------------------------------
BEGIN
    pr_registar_compra_fornecedor(400123456, :v_prod, 100, 2);
    pr_registar_compra_fornecedor(400123456, :v_prod_iog, 20, 2);
    DBMS_OUTPUT.PUT_LINE('[OK] Stock da loja 2: Cebola = ' || fn_stock_loja(2, :v_prod)
        || ', Iogurte = ' || fn_stock_loja(2, :v_prod_iog));
    DBMS_OUTPUT.PUT_LINE('     Stock da loja 1 (nao comprou nada): Cebola = ' || fn_stock_loja(1, :v_prod));
END;
/
BEGIN
    pr_registar_compra_fornecedor(999999999, :v_prod, 10, 2);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] fornecedor inexistente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] fornecedor inexistente -> ' || SQLERRM);
END;
/
BEGIN
    pr_registar_compra_fornecedor(400123456, 99999, 10, 2);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] produto inexistente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] produto inexistente -> ' || SQLERRM);
END;
/
BEGIN
    pr_registar_compra_fornecedor(400123456, :v_prod, -5, 2);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] quantidade negativa aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] quantidade negativa -> ' || SQLERRM);
END;
/
COMMIT;

PROMPT
PROMPT ======================================================================
PROMPT CENA 6 - VENDAS AOS CLIENTES (vendedor 2, loja 2)
PROMPT ======================================================================
-- ---------------------------------------------------------------------
-- CENA 6: VENDA AO PUBLICO E CONTROLO CONCORRENCIAL DE STOCK
-- O QUE FAZ POR COMPLETO:
-- Simula uma operacao de venda realizada pelo vendedor 2 na loja 2.
-- Utiliza pr_iniciar_venda e pr_adicionar_item_venda, demonstrando a acumulação
-- automatica de quantidades quando o mesmo item e bipado duas vezes. Comprova o
-- bloqueio FOR UPDATE, rejeicao de vendas sem stock na loja, recusa de precos
-- unitarios divergentes para o mesmo item e bloqueio sanitario absoluto contra
-- a venda e compra de produtos expirados.
-- ---------------------------------------------------------------------
BEGIN
    pr_iniciar_venda(2, :v_venda1);
    DBMS_OUTPUT.PUT_LINE('[OK] Venda ' || :v_venda1 || ' iniciada pelo vendedor 2');
    pr_adicionar_item_venda(:v_venda1, :v_prod, 10, 40);
    pr_adicionar_item_venda(:v_venda1, 5, 6, 70);
    pr_adicionar_item_venda(:v_venda1, 5, 2, 70);
    DBMS_OUTPUT.PUT_LINE('[OK] Itens adicionados (o Sumo, produto 5, foi pedido 2 vezes: soma 8)');
    DBMS_OUTPUT.PUT_LINE('     Total calculado pela funcao: ' || fn_total_venda(:v_venda1));
END;
/
PROMPT Total gravado pelo trigger na transacao (deve ser igual a 960):
SELECT id_transacao, valor_total, n_itens FROM vw_transacao_total WHERE id_transacao = :v_venda1;
PROMPT Erros possiveis ao vender:
BEGIN
    pr_adicionar_item_venda(:v_venda1, 99999, 1, 10);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] vendeu produto inexistente');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] produto inexistente -> ' || SQLERRM);
END;
/
BEGIN
    pr_adicionar_item_venda(:v_venda1, 5, 0, 70);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] quantidade zero aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] quantidade zero -> ' || SQLERRM);
END;
/
BEGIN
    pr_adicionar_item_venda(:v_venda1, 5, 1000000, 70);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] vendeu mais do que o stock da loja');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] stock insuficiente -> ' || SQLERRM);
END;
/
PROMPT O produto 7 so existe noutras lojas (o stock dele na loja 2 e 0):
BEGIN
    pr_adicionar_item_venda(:v_venda1, 7, 1, 50);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] vendeu um produto que a loja nao tem');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] produto sem stock nesta loja -> ' || SQLERRM);
END;
/
BEGIN
    pr_adicionar_item_venda(:v_venda1, 5, 1, 75);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] preco diferente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] preco diferente na mesma venda -> ' || SQLERRM);
END;
/
BEGIN
    pr_adicionar_item_venda(999999, 5, 1, 70);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] venda inexistente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] venda inexistente -> ' || SQLERRM);
END;
/
PROMPT
PROMPT O iogurte passa o prazo de validade (simulacao: prazo = ontem) e alguem tenta vende-lo:
UPDATE produto SET prazo_validade = TRUNC(SYSDATE) - 1 WHERE cod_produto = :v_prod_iog;
BEGIN
    pr_adicionar_item_venda(:v_venda1, :v_prod_iog, 2, 30);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] vendeu produto expirado');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] trigger trg_pt_valida -> ' || SQLERRM);
END;
/
BEGIN
    pr_registar_compra_fornecedor(400123456, :v_prod_iog, 10, 2);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] comprou stock de produto expirado');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] compra de produto expirado -> ' || SQLERRM);
END;
/
COMMIT;

PROMPT
PROMPT ======================================================================
PROMPT CENA 7 - TRANSFERENCIA ENTRE LOJAS (troca) e CORRECCOES DE VENDAS
PROMPT ======================================================================
-- ---------------------------------------------------------------------
-- CENA 7: TRANSFERENCIA DE STOCK E CANCELAMENTO DE VENDAS
-- O QUE FAZ POR COMPLETO:
-- Demonstra a transferencia atomica de 30 unidades de Cebola da loja 2 para a
-- loja nova (pr_transferir_estoque), comprovando que o stock da origem baixa e o
-- do destino sobe num unico registo. Em seguida, testa alteracoes em vendas
-- abertas com pr_remover_item_venda e pr_cancelar_venda, e comprova que vendas
-- de dias anteriores permanecem bloqueadas contra cancelamento ou alteracao.
-- ---------------------------------------------------------------------
PROMPT A loja 2 envia 30 cebolas a loja nova: UM registo, e as duas lojas ficam com o stock certo.
BEGIN
    DBMS_OUTPUT.PUT_LINE('Antes:  loja 2 = ' || fn_stock_loja(2, :v_prod)
        || ' | loja nova = ' || fn_stock_loja(:v_loja_nova, :v_prod));
    pr_transferir_estoque(2, :v_loja_nova, :v_prod, 30);
    DBMS_OUTPUT.PUT_LINE('Depois: loja 2 = ' || fn_stock_loja(2, :v_prod)
        || ' | loja nova = ' || fn_stock_loja(:v_loja_nova, :v_prod));
END;
/
COMMIT;
PROMPT Agora o vendedor novo (loja nova) ja pode vender cebola. Cliente muda de ideias:
BEGIN
    pr_iniciar_venda(:v_vend_novo, :v_venda2);
    pr_adicionar_item_venda(:v_venda2, :v_prod, 5, 40);
    DBMS_OUTPUT.PUT_LINE('[OK] Venda ' || :v_venda2 || ' com total ' || fn_total_venda(:v_venda2));
    pr_remover_item_venda(:v_venda2, :v_prod);
    DBMS_OUTPUT.PUT_LINE('[OK] Item removido: total agora ' || fn_total_venda(:v_venda2));
    pr_adicionar_item_venda(:v_venda2, :v_prod, 3, 40);
    DBMS_OUTPUT.PUT_LINE('[OK] Novo item adicionado: total ' || fn_total_venda(:v_venda2));
END;
/
BEGIN
    pr_remover_item_venda(:v_venda2, 5);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] removeu item que nao estava na venda');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] item inexistente -> ' || SQLERRM);
END;
/
PROMPT O cliente desistiu: cancelar a venda inteira.
BEGIN
    pr_cancelar_venda(:v_venda2);
    DBMS_OUTPUT.PUT_LINE('[OK] Venda ' || :v_venda2 || ' cancelada');
END;
/
SELECT COUNT(*) AS venda2_ainda_existe FROM transacao WHERE id_transacao = :v_venda2;
PROMPT Vendas de dias anteriores (venda 1 do script de dados) nao se alteram:
BEGIN
    pr_cancelar_venda(1);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] cancelou venda antiga');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] venda antiga -> ' || SQLERRM);
END;
/
BEGIN
    pr_remover_item_venda(1, 1);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] alterou venda antiga');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] item de venda antiga -> ' || SQLERRM);
END;
/
COMMIT;

PROMPT
PROMPT ======================================================================
PROMPT CENA 8 - PERDAS E ERROS DE TRANSFERENCIA
PROMPT ======================================================================
-- ---------------------------------------------------------------------
-- CENA 8: REGISTO DE PERDAS E REGRAS DE TRANSFERENCIA
-- O QUE FAZ POR COMPLETO:
-- Testa o registo de quebras e avarias de mercadoria atraves de pr_registar_perda,
-- recalculando o saldo restante na loja. Comprova a rejeicao de perdas superiores
-- ao stock fisico disponivel, rejeicao de transferencias com quantidade maior que
-- o saldo, rejeicao de transferencias para a mesma loja e lojas inexistentes.
-- ---------------------------------------------------------------------
BEGIN
    pr_registar_perda(:v_prod, 2, 5);
    pr_registar_perda(:v_prod, 2, 2);
    DBMS_OUTPUT.PUT_LINE('[OK] Perdas da Cebola na loja 2: 5 + 2');
    DBMS_OUTPUT.PUT_LINE('     Stock da loja 2 = ' || fn_stock_loja(2, :v_prod)
        || ' (100 comprados - 10 vendidos - 30 enviados - 7 perdidos = 53)');
    DBMS_OUTPUT.PUT_LINE('     Stock da loja nova = ' || fn_stock_loja(:v_loja_nova, :v_prod) || ' (as 30 recebidas)');
END;
/
BEGIN
    pr_registar_perda(:v_prod, 2, 100000);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] perdeu mais do que o stock');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] perda maior que stock -> ' || SQLERRM);
END;
/
BEGIN
    pr_transferir_estoque(2, :v_loja_nova, :v_prod, 100000);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] transferiu mais do que o stock');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] transferencia maior que stock -> ' || SQLERRM);
END;
/
BEGIN
    pr_transferir_estoque(2, 2, :v_prod, 1);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] transferiu para a mesma loja');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] mesma loja -> ' || SQLERRM);
END;
/
BEGIN
    pr_transferir_estoque(2, 999, :v_prod, 1);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] loja de destino inexistente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] destino inexistente -> ' || SQLERRM);
END;
/
BEGIN
    pr_transferir_estoque(2, :v_loja_nova, 99999, 1);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] produto inexistente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] produto inexistente -> ' || SQLERRM);
END;
/
COMMIT;

PROMPT
PROMPT ======================================================================
PROMPT CENA 9 - APAGAR PRODUTOS
PROMPT ======================================================================
-- ---------------------------------------------------------------------
-- CENA 9: ELIMINACAO DE PRODUTOS E INTEGRIDADE REFERENCIAL
-- O QUE FAZ POR COMPLETO:
-- Demonstra a exclusao bem-sucedida de um produto cadastrado por engano
-- (pr_apagar_produto). Em contrapartida, comprova que os triggers de integridade
-- bloqueiam a eliminacao de produtos que ja tenham historico de vendas ou que
-- possuam compras a fornecedores cadastradas.
-- ---------------------------------------------------------------------
BEGIN
    pr_apagar_produto(:v_prod_erro);
    DBMS_OUTPUT.PUT_LINE('[OK] Produto ' || :v_prod_erro || ' (registado por engano) apagado');
END;
/
BEGIN
    pr_apagar_produto(:v_prod_erro);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] apagou produto que ja nao existia');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] produto inexistente -> ' || SQLERRM);
END;
/
BEGIN
    pr_apagar_produto(4);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] apagou produto com vendas');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] produto com vendas -> ' || SQLERRM);
END;
/
BEGIN
    pr_apagar_produto(:v_prod_iog);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] apagou produto com compras a fornecedor');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] produto com compras -> ' || SQLERRM);
END;
/
COMMIT;

PROMPT
PROMPT ======================================================================
PROMPT CENA 10 - INSPECCOES (o administrador verifica as lojas)
PROMPT ======================================================================
-- ---------------------------------------------------------------------
-- CENA 10: FISCALIZACAO SANITARIA E DE CONFORMIDADE
-- O QUE FAZ POR COMPLETO:
-- Simula a atuacao da fiscalizacao municipal registando inspecoes em lojas
-- (pr_registar_inspecao_loja) e produtos (pr_registar_inspecao_produto).
-- Comprova a exigencia obrigatoria de descricao circunstanciada caso o parecer
-- seja 'Nao conforme' e demonstra a atualizacao automatica das views de controle
-- vw_produtos_inspeccao, vw_lojas_verificadas e vw_lojas_admin.
-- ---------------------------------------------------------------------
BEGIN
    pr_registar_inspecao_loja(1, 'Sanitaria', 'Nao conforme', 'Bancada sem higienizacao', :v_insp);
    DBMS_OUTPUT.PUT_LINE('[OK] Loja 1 inspeccionada (Nao conforme), inspeccao ' || :v_insp);
    pr_registar_inspecao_loja(:v_loja_nova, 'Conformidade', 'Conforme', NULL, :v_insp);
    DBMS_OUTPUT.PUT_LINE('[OK] Loja ' || :v_loja_nova || ' inspeccionada (Conforme), inspeccao ' || :v_insp);
END;
/
BEGIN
    pr_registar_inspecao_loja(2, 'Sanitaria', 'Nao conforme', NULL, :v_insp);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] Nao conforme sem descricao aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] sem descricao -> ' || SQLERRM);
END;
/
PROMPT Inspeccao de produtos (regularidade):
BEGIN
    pr_registar_inspecao_produto(:v_prod, 'Sanitaria', 'Conforme', NULL, :v_insp);
    DBMS_OUTPUT.PUT_LINE('[OK] Produto ' || :v_prod || ' inspeccionado (Conforme), inspeccao ' || :v_insp);
    pr_registar_inspecao_produto(:v_prod_iog, 'Sanitaria', 'Nao conforme', 'Produto fora do prazo na prateleira', :v_insp);
    DBMS_OUTPUT.PUT_LINE('[OK] Produto ' || :v_prod_iog || ' inspeccionado (Nao conforme), inspeccao ' || :v_insp);
END;
/
BEGIN
    pr_registar_inspecao_produto(99999, 'Sanitaria', 'Conforme', NULL, :v_insp);
    DBMS_OUTPUT.PUT_LINE('[ATENCAO] inspeccao de produto inexistente aceite');
EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[ERRO ESPERADO] produto inexistente -> ' || SQLERRM);
END;
/
COMMIT;
SELECT cod_produto, descricao, tipo_inspecao, resultado_inspecao, observacao FROM vw_produtos_inspeccao
 WHERE cod_produto IN (:v_prod, :v_prod_iog) ORDER BY cod_produto;
PROMPT
PROMPT Lojas verificadas depois das inspeccoes:
SELECT loja_id, localizacao, username, n_vendedores, data_inspecao FROM vw_lojas_verificadas ORDER BY loja_id;
PROMPT Todas as lojas e o estado:
SELECT loja_id, localizacao, n_vendedores, estado, observacao FROM vw_lojas_admin ORDER BY loja_id;

PROMPT
PROMPT ======================================================================
PROMPT CENA 11 - RELATORIOS DE FIM DO DIA
PROMPT ======================================================================
-- ---------------------------------------------------------------------
-- CENA 11: RELATORIOS CONSOLIDADOS E PAINEL DE GESTAO
-- O QUE FAZ POR COMPLETO:
-- Executa a consulta completa aos relatorios e views operacionais do mercado:
-- vendas do dia por loja (vw_vendas_diarias), detalhe da transacao (vw_venda_detalhe),
-- historico individual do vendedor (vw_historico_vendedor), fecho de caixa analitico
-- (vw_fecho_dia), inventario detalhado (vw_estoque_loja), auditoria de movimentos
-- pelo Administrador (vw_movimentos_admin), alertas de estoque e validade
-- (vw_produtos_alerta), situacao de licencas (vw_licencas_estado) e top produtos.
-- ---------------------------------------------------------------------
PROMPT Vendas de hoje por loja:
SELECT dia, loja_id, n_vendas, total_vendido FROM vw_vendas_diarias WHERE dia = TRUNC(SYSDATE);
PROMPT Detalhe da venda 1 do dia:
SELECT cod_produto, descricao, quantidade, preco_unitario, subtotal FROM vw_venda_detalhe WHERE id_transacao = :v_venda1;
PROMPT Historico do vendedor 2 (so a venda de hoje):
SELECT id_transacao, cod_produto, descricao, quantidade, subtotal FROM vw_historico_vendedor WHERE id_vendedor = 2 AND id_transacao = :v_venda1;
PROMPT Fecho do dia da loja 2 (o que vendeu, produto a produto):
SELECT dia, loja_id, cod_produto, descricao, quantidade, total FROM vw_fecho_dia WHERE dia = TRUNC(SYSDATE) ORDER BY loja_id, cod_produto;
PROMPT Stock da Cebola em cada loja (a transferencia aparece em "enviadas" e "recebidas"):
SELECT loja_id, cod_produto, descricao, entradas, recebidas, enviadas, perdas, vendas, stock FROM vw_estoque_loja
 WHERE cod_produto = :v_prod ORDER BY loja_id;
PROMPT Movimentos de estoque de hoje, como o ADMINISTRADOR os ve:
SELECT estoque_id, tipo, loja_id, loja_destino_id, cod_produto, descricao, quantidade FROM vw_movimentos_admin
 WHERE data >= TRUNC(SYSDATE) ORDER BY estoque_id;
PROMPT Alertas de produtos por loja (expirados / a expirar / stock baixo):
SELECT loja_id, cod_produto, descricao, prazo_validade, stock, alerta FROM vw_produtos_alerta ORDER BY loja_id, alerta, cod_produto;
PROMPT Licencas expiradas ou a expirar:
SELECT num_licenca, tipo, vendedor, data_validade, estado FROM vw_licencas_estado WHERE estado <> 'Valida' ORDER BY data_validade;
PROMPT Top 5 produtos mais vendidos:
SELECT * FROM (SELECT cod_produto, descricao, qtd_vendida, receita FROM vw_top_produtos ORDER BY qtd_vendida DESC) WHERE ROWNUM <= 5;

COMMIT;
PROMPT
PROMPT Simulacao concluida.
SET FEEDBACK ON
SET ECHO ON
