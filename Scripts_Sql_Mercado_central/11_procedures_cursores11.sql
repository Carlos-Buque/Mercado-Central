-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 11 - PROCEDURES COM CURSORES (relatorios formatados e processamento em lote)
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF

-- ---------------------------------------------------------------------
-- 1. RECIBO DE UMA VENDA
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_imprimir_recibo
-- O QUE FAZ POR COMPLETO:
-- Gera e imprime no terminal (via DBMS_OUTPUT) o recibo comercial detalhado de
-- uma venda especificada por p_id_transacao. Obtem o cabecalho da transacao
-- (data e hora, numero da loja, nome do vendedor e valor total) e utiliza um
-- cursor explicito com parametro (c_itens) para percorrer cada item da venda
-- na tabela PRODUTO_TRANSACAO associado a tabela DESCRICAO. Formata e apresenta
-- as colunas alinhadas com produto, quantidade, preco unitario e subtotal,
-- indicando a contagem de itens processados e o valor total final faturado.
-- Lanca erro ORA-20008 caso a transacao de venda nao exista.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_imprimir_recibo (
    p_id_transacao IN NUMBER
) IS
    CURSOR c_itens (p_id NUMBER) IS
        SELECT pt.cod_produto,
               NVL(d.descricao, '(sem descricao)') AS descricao,
               pt.quantidade,
               pt.preco_unitario,
               pt.quantidade * pt.preco_unitario AS subtotal
          FROM produto_transacao pt, descricao d
         WHERE pt.id_transacao = p_id
           AND d.cod_produto (+) = pt.cod_produto
         ORDER BY pt.produto_transacao_id;

    r_item      c_itens%ROWTYPE;
    v_data      DATE;
    v_vendedor  VARCHAR2(50);
    v_loja      NUMBER;
    v_total     NUMBER;
BEGIN
    BEGIN
        SELECT t.data, NVL(r.nome, '-'), v.loja_id, t.valor_total
          INTO v_data, v_vendedor, v_loja, v_total
          FROM transacao t, vendedor v, registro r
         WHERE t.id_transacao = p_id_transacao
           AND v.id_vendedor = t.id_vendedor
           AND r.id_vendedor (+) = v.id_vendedor;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20008, 'A venda ' || p_id_transacao || ' nao existe.');
    END;

    DBMS_OUTPUT.PUT_LINE('==========================================================');
    DBMS_OUTPUT.PUT_LINE('MERCADO CENTRAL - RECIBO DA VENDA ' || p_id_transacao);
    DBMS_OUTPUT.PUT_LINE('Data: ' || TO_CHAR(v_data, 'DD/MM/YYYY HH24:MI')
        || '   Loja: ' || v_loja || '   Vendedor: ' || v_vendedor);
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE(RPAD('Produto', 28) || LPAD('Qtd', 6) || LPAD('Preco', 10) || LPAD('Subtotal', 12));

    OPEN c_itens(p_id_transacao);
    LOOP
        FETCH c_itens INTO r_item;
        EXIT WHEN c_itens%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(RPAD(SUBSTR(r_item.descricao, 1, 27), 28)
            || LPAD(TO_CHAR(r_item.quantidade), 6)
            || LPAD(TO_CHAR(r_item.preco_unitario), 10)
            || LPAD(TO_CHAR(r_item.subtotal), 12));
    END LOOP;

    IF c_itens%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('(venda sem itens)');
    END IF;
    DBMS_OUTPUT.PUT_LINE('Itens: ' || c_itens%ROWCOUNT);
    CLOSE c_itens;

    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE(RPAD('TOTAL', 44) || LPAD(TO_CHAR(v_total), 12));
    DBMS_OUTPUT.PUT_LINE('==========================================================');
END pr_imprimir_recibo;
/

-- ---------------------------------------------------------------------
-- 2. FECHO DO DIA
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_fecho_dia
-- O QUE FAZ POR COMPLETO:
-- Emite o relatorio executivo de fecho de caixa do mercado para uma determinada
-- data (p_dia, por defeito a data atual TRUNC(SYSDATE)). Utiliza um cursor
-- explicito parametrizado (c_lojas) que agrupa as transacoes por loja, calculando
-- o numero total de vendas e o montante global faturado por cada loja fisica.
-- Calcula os totais consolidados do mercado (vendas gerais, receita global e
-- quantidade de lojas com atividade) e consulta o produto mais vendido no dia
-- em volume de unidades comercializadas.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_fecho_dia (
    p_dia IN DATE DEFAULT TRUNC(SYSDATE)
) IS
    CURSOR c_lojas (p_data DATE) IS
        SELECT l.loja_id,
               l.localizacao,
               COUNT(t.id_transacao) AS n_vendas,
               NVL(SUM(t.valor_total), 0) AS total
          FROM loja l, vendedor v, transacao t
         WHERE v.loja_id (+) = l.loja_id
           AND t.id_vendedor (+) = v.id_vendedor
           AND t.data (+) >= p_data
           AND t.data (+) < p_data + 1
         GROUP BY l.loja_id, l.localizacao
         ORDER BY l.loja_id;

    r_loja       c_lojas%ROWTYPE;
    v_dia        DATE := TRUNC(p_dia);
    v_vendas_ger NUMBER := 0;
    v_total_ger  NUMBER := 0;
    v_lojas_com  NUMBER := 0;
    v_prod       VARCHAR2(60);
    v_qtd        NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('==========================================================');
    DBMS_OUTPUT.PUT_LINE('FECHO DO DIA ' || TO_CHAR(v_dia, 'DD/MM/YYYY'));
    DBMS_OUTPUT.PUT_LINE('==========================================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('Loja', 6) || RPAD('Localizacao', 26) || LPAD('Vendas', 8) || LPAD('Total', 14));

    OPEN c_lojas(v_dia);
    LOOP
        FETCH c_lojas INTO r_loja;
        EXIT WHEN c_lojas%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(RPAD(TO_CHAR(r_loja.loja_id), 6)
            || RPAD(SUBSTR(r_loja.localizacao, 1, 25), 26)
            || LPAD(TO_CHAR(r_loja.n_vendas), 8)
            || LPAD(TO_CHAR(r_loja.total), 14));

        v_vendas_ger := v_vendas_ger + r_loja.n_vendas;
        v_total_ger  := v_total_ger + r_loja.total;
        IF r_loja.n_vendas > 0 THEN
            v_lojas_com := v_lojas_com + 1;
        END IF;
    END LOOP;
    CLOSE c_lojas;

    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Total do mercado: ' || v_vendas_ger || ' vendas, valor ' || v_total_ger
        || ', em ' || v_lojas_com || ' lojas.');

    BEGIN
        SELECT descricao, qtd
          INTO v_prod, v_qtd
          FROM (SELECT NVL(d.descricao, 'Produto ' || pt.cod_produto) AS descricao,
                       SUM(pt.quantidade) AS qtd
                  FROM produto_transacao pt, transacao t, descricao d
                 WHERE pt.id_transacao = t.id_transacao
                   AND d.cod_produto (+) = pt.cod_produto
                   AND t.data >= v_dia
                   AND t.data < v_dia + 1
                 GROUP BY NVL(d.descricao, 'Produto ' || pt.cod_produto)
                 ORDER BY SUM(pt.quantidade) DESC)
         WHERE ROWNUM = 1;
        DBMS_OUTPUT.PUT_LINE('Produto mais vendido: ' || v_prod || ' (' || v_qtd || ' unidades).');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Nao houve vendas neste dia.');
    END;
    DBMS_OUTPUT.PUT_LINE('==========================================================');
END pr_fecho_dia;
/

-- ---------------------------------------------------------------------
-- 3. AVISO DE LICENCAS EXPIRADAS OU A EXPIRAR
-- ---------------------------------------------------------------------
-- PROCEDURE: pr_avisar_licencas_expirar
-- O QUE FAZ POR COMPLETO:
-- Realiza a inspecao preventiva e auditoria do estado das licencas de todos
-- os vendedores do mercado central. Utiliza um cursor explicito com parametro
-- (c_lic) para recuperar todas as licencas cuja data de validade seja menor ou
-- igual a data atual acrescida do limite de alerta (p_dias, por defeito 30 dias).
-- Para cada licenca, calcula a diferenca de dias em relacao a hoje, classifica
-- como expirada ou a expirar, verifica se o vendedor ficou totalmente desprovido
-- de licenca valida (bloqueio de operacao via fn_licenca_valida) e emite alertas
-- formatados no console com as contagens estatisticas finais.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_avisar_licencas_expirar (
    p_dias IN NUMBER DEFAULT 30
) IS
    CURSOR c_lic (p_limite NUMBER) IS
        SELECT li.num_licenca,
               li.tipo,
               li.id_vendedor,
               NVL(r.nome, '-') AS nome,
               dl.data_validade
          FROM licenca li, data_validade_licenca dl, registro r
         WHERE dl.num_licenca = li.num_licenca
           AND r.id_vendedor (+) = li.id_vendedor
           AND dl.data_validade <= TRUNC(SYSDATE) + p_limite
         ORDER BY dl.data_validade, li.num_licenca;

    r_lic        c_lic%ROWTYPE;
    v_dias       NUMBER;
    v_expiradas  NUMBER := 0;
    v_a_expirar  NUMBER := 0;
    v_texto      VARCHAR2(120);
    v_bloqueio   VARCHAR2(60);
BEGIN
    IF p_dias IS NULL OR p_dias < 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'O numero de dias deve ser zero ou maior.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('==========================================================');
    DBMS_OUTPUT.PUT_LINE('AVISO DE LICENCAS (expiradas ou a expirar em ' || p_dias || ' dias)');
    DBMS_OUTPUT.PUT_LINE('==========================================================');

    OPEN c_lic(p_dias);
    LOOP
        FETCH c_lic INTO r_lic;
        EXIT WHEN c_lic%NOTFOUND;

        v_dias := TRUNC(r_lic.data_validade) - TRUNC(SYSDATE);
        IF v_dias < 0 THEN
            v_texto := 'EXPIRADA ha ' || ABS(v_dias) || ' dias';
            v_expiradas := v_expiradas + 1;
        ELSE
            v_texto := 'expira em ' || v_dias || ' dias';
            v_a_expirar := v_a_expirar + 1;
        END IF;

        IF fn_licenca_valida(r_lic.id_vendedor) = 0 THEN
            v_bloqueio := ' -> SEM LICENCA VALIDA: nao pode vender';
        ELSE
            v_bloqueio := '';
        END IF;

        DBMS_OUTPUT.PUT_LINE('Licenca ' || r_lic.num_licenca || ' (' || r_lic.tipo || ') do vendedor '
            || r_lic.id_vendedor || ' ' || r_lic.nome || ': ' || v_texto || v_bloqueio);
    END LOOP;

    IF c_lic%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Nenhuma licenca expirada ou a expirar.');
    END IF;
    CLOSE c_lic;

    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Expiradas: ' || v_expiradas || '   A expirar: ' || v_a_expirar);
    DBMS_OUTPUT.PUT_LINE('==========================================================');
END pr_avisar_licencas_expirar;
/

PROMPT Procedures com cursores criadas.
SET ECHO ON
