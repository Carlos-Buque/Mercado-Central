-- =====================================================================
-- ISCTEM - Licenciatura em Engenharia Informatica - Base de Dados I
-- Sistema de Gestao de Mercado Central - Grupo 5
-- 01 - CRIACAO DE SEQUENCIAS, TABELAS, CONSTRAINTS E INDICES
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF

-- =====================================================================
-- 1. SEQUENCIAS
-- O QUE FAZ POR COMPLETO:
-- Cria todos os geradores automaticos de identificadores unicos (chaves primarias)
-- utilizados nas tabelas do sistema. O uso de NOCACHE garante numeracao estrita
-- sem saltos acidentais em caso de paragem da instancia da base de dados.
-- =====================================================================
CREATE SEQUENCE seq_users START WITH 2024001 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_loja START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_vendedor START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_licenca START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_transacao START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_categoria START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_subcategoria START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_produto START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_fornecedor_produto START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_certificacao START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_movimentacao_estoque START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_estoque_vendedor START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_produto_transacao START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_transacao_licenca START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_rota START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_ponto_venda START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;
CREATE SEQUENCE seq_inspecao START WITH 1 INCREMENT BY 1 MAXVALUE 9999999 NOCACHE;

-- =====================================================================
-- 2. TABELAS, CHAVES PRIMARIAS, UNIQUE E CHECK
-- =====================================================================

-- ---------------------------------------------------------------------
-- TABELA: AREA
-- O QUE FAZ POR COMPLETO:
-- Regista os espacos fisicos cadastrados no mercado central e a respetiva
-- metragem ocupada em metros quadrados. Possui a restricao ck_area_ocupada
-- que exige area estritamente superior a zero (> 0).
-- ---------------------------------------------------------------------
CREATE TABLE AREA (
       localizacao   VARCHAR2(100) NOT NULL,
       area_ocupada  NUMBER(8,2) NOT NULL
);

ALTER TABLE AREA
       ADD  ( CONSTRAINT pk_area PRIMARY KEY (localizacao) ) ;
ALTER TABLE AREA
       ADD  ( CONSTRAINT ck_area_ocupada CHECK (area_ocupada > 0) ) ;

-- ---------------------------------------------------------------------
-- TABELA: USERS
-- O QUE FAZ POR COMPLETO:
-- Armazena as contas de acesso e credenciais dos utilizadores do sistema.
-- Define o perfil de permissao ('Adm' para gestao global ou 'Loja' para
-- gestores de loja individual), com restricao de unicidade no nome de utilizador.
-- ---------------------------------------------------------------------
CREATE TABLE USERS (
       user_id       NUMBER(7) NOT NULL,
       nome          VARCHAR2(30) NOT NULL,
       password      VARCHAR2(60) NOT NULL,
       tipo_user     VARCHAR2(5) NOT NULL,
       data_created  DATE DEFAULT SYSDATE NOT NULL
);

ALTER TABLE USERS
       ADD  ( CONSTRAINT pk_users PRIMARY KEY (user_id) ) ;
ALTER TABLE USERS
       ADD  ( CONSTRAINT uq_users_nome UNIQUE (nome) ) ;
ALTER TABLE USERS
       ADD  ( CONSTRAINT ck_users_tipo CHECK (tipo_user IN ('Adm','Loja')) ) ;

-- ---------------------------------------------------------------------
-- TABELA: LOJA
-- O QUE FAZ POR COMPLETO:
-- Regista as lojas comerciais do mercado central. Relaciona a loja a um
-- utilizador obrigatorio e unico (relacao 1:1), a localizacao fisica em AREA
-- e ao apontador para a fiscalizacao tecnica mais recente (inspecao_id).
-- ---------------------------------------------------------------------
CREATE TABLE LOJA (
       loja_id      NUMBER(7) NOT NULL,
       localizacao  VARCHAR2(100) NOT NULL,
       inspecao_id  NUMBER(7) NULL,
       user_id      NUMBER(7) NOT NULL
);

ALTER TABLE LOJA
       ADD  ( CONSTRAINT pk_loja PRIMARY KEY (loja_id, localizacao) ) ;
ALTER TABLE LOJA
       ADD  ( CONSTRAINT uq_loja_id UNIQUE (loja_id) ) ;
ALTER TABLE LOJA
       ADD  ( CONSTRAINT uq_loja_user UNIQUE (user_id) ) ;

-- ---------------------------------------------------------------------
-- TABELA: VENDEDOR
-- O QUE FAZ POR COMPLETO:
-- Entidade base para todos os vendedores que operam no mercado, vinculando-os
-- a uma loja fisica contratante e classificando-os pelo tipo ('Fixo',
-- 'Temporario' ou 'Ambulante').
-- ---------------------------------------------------------------------
CREATE TABLE VENDEDOR (
       id_vendedor    NUMBER(7) NOT NULL,
       tipo_vendedor  VARCHAR2(15) NOT NULL,
       loja_id        NUMBER(7) NOT NULL
);

ALTER TABLE VENDEDOR
       ADD  ( CONSTRAINT pk_vendedor PRIMARY KEY (id_vendedor) ) ;
ALTER TABLE VENDEDOR
       ADD  ( CONSTRAINT ck_vendedor_tipo CHECK (tipo_vendedor IN ('Fixo','Temporario','Ambulante')) ) ;

-- ---------------------------------------------------------------------
-- TABELA: VENDEDOR_AMBULANTE
-- O QUE FAZ POR COMPLETO:
-- Subtipo especializado que identifica os vendedores que operam em itinerancia
-- ou venda ambulante, habilitando-os a possuir rotas, horarios e pontos de paragem.
-- ---------------------------------------------------------------------
CREATE TABLE VENDEDOR_AMBULANTE (
       id_vendedor  NUMBER(7) NOT NULL
);

ALTER TABLE VENDEDOR_AMBULANTE
       ADD  ( CONSTRAINT pk_vendedor_ambulante PRIMARY KEY (id_vendedor) ) ;

-- ---------------------------------------------------------------------
-- TABELA: VENDEDOR_FIXO
-- O QUE FAZ POR COMPLETO:
-- Subtipo especializado que identifica os vendedores permanentes vinculados
-- a presenca continua no balcao de uma loja fixa.
-- ---------------------------------------------------------------------
CREATE TABLE VENDEDOR_FIXO (
       id_vendedor  NUMBER(7) NOT NULL
);

ALTER TABLE VENDEDOR_FIXO
       ADD  ( CONSTRAINT pk_vendedor_fixo PRIMARY KEY (id_vendedor) ) ;

-- ---------------------------------------------------------------------
-- TABELA: VENDEDOR_TEMPORARIO
-- O QUE FAZ POR COMPLETO:
-- Subtipo especializado para operadores sazonais ou temporarios, cujas vendas
-- ficam sujeitas ao periodo de vigencia do contrato em DATA_FIM.
-- ---------------------------------------------------------------------
CREATE TABLE VENDEDOR_TEMPORARIO (
       id_vendedor  NUMBER(7) NOT NULL
);

ALTER TABLE VENDEDOR_TEMPORARIO
       ADD  ( CONSTRAINT pk_vendedor_temporario PRIMARY KEY (id_vendedor) ) ;

-- ---------------------------------------------------------------------
-- TABELA: DATA_FIM
-- O QUE FAZ POR COMPLETO:
-- Armazena o periodo contratual (data_inicio e data_fim) exclusivo dos
-- vendedores temporarios, assegurando que data_fim seja posterior a data_inicio.
-- ---------------------------------------------------------------------
CREATE TABLE DATA_FIM (
       id_vendedor  NUMBER(7) NOT NULL,
       data_inicio  DATE NOT NULL,
       data_fim     DATE NOT NULL
);

ALTER TABLE DATA_FIM
       ADD  ( CONSTRAINT pk_data_fim PRIMARY KEY (id_vendedor) ) ;
ALTER TABLE DATA_FIM
       ADD  ( CONSTRAINT ck_datafim_datas CHECK (data_fim >= data_inicio) ) ;

-- ---------------------------------------------------------------------
-- TABELA: REGISTRO
-- O QUE FAZ POR COMPLETO:
-- Guarda os dados biográficos, fiscais e residenciais do vendedor: nome,
-- NUIT de 9 dígitos (com restrição UNIQUE), data de nascimento, bairro e casa.
-- ---------------------------------------------------------------------
CREATE TABLE REGISTRO (
       id_vendedor      NUMBER(7) NOT NULL,
       nome             VARCHAR2(50) NOT NULL,
       nuit             VARCHAR2(9) NOT NULL,
       data_nascimento  DATE NOT NULL,
       bairro           VARCHAR2(50) NOT NULL,
       nr_casa          VARCHAR2(10) NOT NULL
);

ALTER TABLE REGISTRO
       ADD  ( CONSTRAINT pk_registro PRIMARY KEY (id_vendedor) ) ;
ALTER TABLE REGISTRO
       ADD  ( CONSTRAINT uq_registro_nuit UNIQUE (nuit) ) ;
ALTER TABLE REGISTRO
       ADD  ( CONSTRAINT ck_registro_nuit CHECK (LENGTH(nuit) = 9) ) ;

-- ---------------------------------------------------------------------
-- TABELA: DOCUMENTACAO
-- O QUE FAZ POR COMPLETO:
-- Armazena o alvará comercial habilitante do vendedor, assegurando a unicidade
-- do número do documento através da constraint uq_documentacao_alvara.
-- ---------------------------------------------------------------------
CREATE TABLE DOCUMENTACAO (
       id_vendedor  NUMBER(7) NOT NULL,
       nr_alvara    VARCHAR2(20) NOT NULL
);

ALTER TABLE DOCUMENTACAO
       ADD  ( CONSTRAINT pk_documentacao PRIMARY KEY (id_vendedor) ) ;
ALTER TABLE DOCUMENTACAO
       ADD  ( CONSTRAINT uq_documentacao_alvara UNIQUE (nr_alvara) ) ;

-- ---------------------------------------------------------------------
-- TABELA: DATA_VALIDADE
-- O QUE FAZ POR COMPLETO:
-- Guarda o intervalo de vigência do alvará comercial (data de emissão e de
-- validade), garantindo que a validade seja estritamente posterior à emissão.
-- ---------------------------------------------------------------------
CREATE TABLE DATA_VALIDADE (
       id_vendedor    NUMBER(7) NOT NULL,
       data_emissao   DATE NOT NULL,
       data_validade  DATE NOT NULL
);

ALTER TABLE DATA_VALIDADE
       ADD  ( CONSTRAINT pk_data_validade PRIMARY KEY (id_vendedor) ) ;
ALTER TABLE DATA_VALIDADE
       ADD  ( CONSTRAINT ck_datavalidade_datas CHECK (data_validade > data_emissao) ) ;

-- ---------------------------------------------------------------------
-- TABELA: LICENCA
-- O QUE FAZ POR COMPLETO:
-- Cadastra as licenças municipais concedidas aos vendedores, classificadas
-- obrigatoriamente como 'Ocupacao', 'Sanitaria' ou 'Comercial'.
-- ---------------------------------------------------------------------
CREATE TABLE LICENCA (
       num_licenca  NUMBER(7) NOT NULL,
       tipo         VARCHAR2(10) NOT NULL,
       id_vendedor  NUMBER(7) NOT NULL
);

ALTER TABLE LICENCA
       ADD  ( CONSTRAINT pk_licenca PRIMARY KEY (num_licenca) ) ;
ALTER TABLE LICENCA
       ADD  ( CONSTRAINT ck_licenca_tipo CHECK (tipo IN ('Ocupacao','Sanitaria','Comercial')) ) ;

-- ---------------------------------------------------------------------
-- TABELA: DATA_VALIDADE_LICENCA
-- O QUE FAZ POR COMPLETO:
-- Regista os períodos de vigência legal de cada licença municipal, exigindo
-- validade posterior à data de emissão.
-- ---------------------------------------------------------------------
CREATE TABLE DATA_VALIDADE_LICENCA (
       num_licenca    NUMBER(7) NOT NULL,
       data_emissao   DATE NOT NULL,
       data_validade  DATE NOT NULL
);

ALTER TABLE DATA_VALIDADE_LICENCA
       ADD  ( CONSTRAINT pk_data_validade_licenca PRIMARY KEY (num_licenca) ) ;
ALTER TABLE DATA_VALIDADE_LICENCA
       ADD  ( CONSTRAINT ck_datavallic_datas CHECK (data_validade > data_emissao) ) ;

-- ---------------------------------------------------------------------
-- TABELA: TRANSACAO
-- O QUE FAZ POR COMPLETO:
-- Cabeçalho mestre de cada venda realizada no mercado central. Guarda a data,
-- o vendedor responsável e o valor total acumulado (sempre >= 0).
-- ---------------------------------------------------------------------
CREATE TABLE TRANSACAO (
       id_transacao  NUMBER(7) NOT NULL,
       data          DATE DEFAULT SYSDATE NOT NULL,
       id_vendedor   NUMBER(7) NOT NULL,
       valor_total   NUMBER(12,2) DEFAULT 0 NOT NULL
);

ALTER TABLE TRANSACAO
       ADD  ( CONSTRAINT pk_transacao PRIMARY KEY (id_transacao) ) ;
ALTER TABLE TRANSACAO
       ADD  ( CONSTRAINT ck_transacao_total CHECK (valor_total >= 0) ) ;

-- ---------------------------------------------------------------------
-- TABELA: CATEGORIA
-- O QUE FAZ POR COMPLETO:
-- Classificação principal dos produtos comercializados no mercado (ex.: Frutas,
-- Legumes, Laticínios, Carnes), com garantia de unicidade de nomenclatura.
-- ---------------------------------------------------------------------
CREATE TABLE CATEGORIA (
       categoria_id    NUMBER(7) NOT NULL,
       tipo_categoria  VARCHAR2(50) NOT NULL
);

ALTER TABLE CATEGORIA
       ADD  ( CONSTRAINT pk_categoria PRIMARY KEY (categoria_id) ) ;
ALTER TABLE CATEGORIA
       ADD  ( CONSTRAINT uq_categoria_tipo UNIQUE (tipo_categoria) ) ;

-- ---------------------------------------------------------------------
-- TABELA: SUBCATEGORIA
-- O QUE FAZ POR COMPLETO:
-- Especialização das categorias principais para detalhamento do catálogo
-- de artigos, associada a uma categoria pai.
-- ---------------------------------------------------------------------
CREATE TABLE SUBCATEGORIA (
       subcategoria_id    NUMBER(7) NOT NULL,
       tipo_subcategoria  VARCHAR2(50) NOT NULL,
       categoria_id       NUMBER(7) NOT NULL
);

ALTER TABLE SUBCATEGORIA
       ADD  ( CONSTRAINT pk_subcategoria PRIMARY KEY (subcategoria_id) ) ;
ALTER TABLE SUBCATEGORIA
       ADD  ( CONSTRAINT uq_subcategoria UNIQUE (tipo_subcategoria) ) ;

-- ---------------------------------------------------------------------
-- TABELA: PRODUTO
-- O QUE FAZ POR COMPLETO:
-- Registo mestre de catálogo de cada produto. Armazena o prazo de validade,
-- a categoria correspondente e os apontadores para a fiscalização mais recente
-- (inspecao_id) e última movimentação.
-- ---------------------------------------------------------------------
CREATE TABLE PRODUTO (
       cod_produto     NUMBER(7) NOT NULL,
       prazo_validade  DATE NULL,
       categoria_id    NUMBER(7) NOT NULL,
       inspecao_id     NUMBER(7) NULL,
       estoque_id      NUMBER(7) NULL
);

ALTER TABLE PRODUTO
       ADD  ( CONSTRAINT pk_produto PRIMARY KEY (cod_produto) ) ;

-- ---------------------------------------------------------------------
-- TABELA: DESCRICAO
-- O QUE FAZ POR COMPLETO:
-- Armazena as propriedades físicas e descritivas dos produtos: designação,
-- marca, país/local de fabricação e peso unitário em kg (deve ser > 0).
-- ---------------------------------------------------------------------
CREATE TABLE DESCRICAO (
       cod_produto    NUMBER(7) NOT NULL,
       descricao      VARCHAR2(100) NOT NULL,
       local_fabrico  VARCHAR2(100) NOT NULL,
       marca          VARCHAR2(50) NOT NULL,
       peso           NUMBER(10,3) NOT NULL
);

ALTER TABLE DESCRICAO
       ADD  ( CONSTRAINT pk_descricao PRIMARY KEY (cod_produto) ) ;
ALTER TABLE DESCRICAO
       ADD  ( CONSTRAINT ck_descricao_peso CHECK (peso > 0) ) ;

-- ---------------------------------------------------------------------
-- TABELA: FORNECEDOR
-- O QUE FAZ POR COMPLETO:
-- Regista as entidades fornecedoras parceiras do mercado, identificadas pelo
-- NUIT de 9 dígitos e nome comercial.
-- ---------------------------------------------------------------------
CREATE TABLE FORNECEDOR (
       nuit_id  NUMBER(9) NOT NULL,
       nome     VARCHAR2(50) NOT NULL
);

ALTER TABLE FORNECEDOR
       ADD  ( CONSTRAINT pk_fornecedor PRIMARY KEY (nuit_id) ) ;
ALTER TABLE FORNECEDOR
       ADD  ( CONSTRAINT ck_fornecedor_nuit CHECK (nuit_id BETWEEN 100000000 AND 999999999) ) ;

-- ---------------------------------------------------------------------
-- TABELA: CONTACTO
-- O QUE FAZ POR COMPLETO:
-- Regista os números de telefone dos fornecedores (cada um com 9 dígitos),
-- permitindo múltiplos telefones por fornecedor.
-- ---------------------------------------------------------------------
CREATE TABLE CONTACTO (
       nuit_id      NUMBER(9) NOT NULL,
       nr_telefone  VARCHAR2(9) NOT NULL
);

ALTER TABLE CONTACTO
       ADD  ( CONSTRAINT pk_contacto PRIMARY KEY (nuit_id, nr_telefone) ) ;
ALTER TABLE CONTACTO
       ADD  ( CONSTRAINT ck_contacto_telefone CHECK (LENGTH(nr_telefone) = 9) ) ;

-- ---------------------------------------------------------------------
-- TABELA: FORNECEDOR_PRODUTO
-- O QUE FAZ POR COMPLETO:
-- Auditoria comercial de abastecimento: regista compras de mercadorias
-- efetuadas aos fornecedores com data e quantidade positiva (> 0).
-- ---------------------------------------------------------------------
CREATE TABLE FORNECEDOR_PRODUTO (
       fornecedor_produto_id  NUMBER(7) NOT NULL,
       nuit_id                NUMBER(9) NOT NULL,
       cod_produto            NUMBER(7) NOT NULL,
       quantidade             NUMBER(7) NOT NULL,
       data                   DATE DEFAULT SYSDATE NOT NULL
);

ALTER TABLE FORNECEDOR_PRODUTO
       ADD  ( CONSTRAINT pk_fornecedor_produto PRIMARY KEY (fornecedor_produto_id) ) ;
ALTER TABLE FORNECEDOR_PRODUTO
       ADD  ( CONSTRAINT ck_fornprod_qtd CHECK (quantidade > 0) ) ;

-- ---------------------------------------------------------------------
-- TABELA: CERTIFICACAO
-- O QUE FAZ POR COMPLETO:
-- Armazena os certificados sanitários ou de qualidade, vinculados ao fornecedor,
-- ao produto ou a ambos, garantindo que pelo menos um dos alvos seja preenchido.
-- ---------------------------------------------------------------------
CREATE TABLE CERTIFICACAO (
       certificacao_id    NUMBER(7) NOT NULL,
       entidade_emissora  VARCHAR2(50) NOT NULL,
       validade           DATE NOT NULL,
       nuit_id            NUMBER(9) NULL,
       cod_produto        NUMBER(7) NULL
);

ALTER TABLE CERTIFICACAO
       ADD  ( CONSTRAINT pk_certificacao PRIMARY KEY (certificacao_id) ) ;
ALTER TABLE CERTIFICACAO
       ADD  ( CONSTRAINT ck_certificacao_alvo CHECK (nuit_id IS NOT NULL OR cod_produto IS NOT NULL) ) ;

-- ---------------------------------------------------------------------
-- TABELA: MOVIMENTACAO_ESTOQUE
-- O QUE FAZ POR COMPLETO:
-- Registo unificado de movimentações de inventário das lojas: 'Entrada',
-- 'Saida', 'Transferencia' ou 'Perda', com carimbo temporal e quantidade.
-- ---------------------------------------------------------------------
CREATE TABLE MOVIMENTACAO_ESTOQUE (
       estoque_id   NUMBER(7) NOT NULL,
       tipo         VARCHAR2(15) NOT NULL,
       data         DATE DEFAULT SYSDATE NOT NULL,
       loja_id      NUMBER(7) NOT NULL,
       cod_produto  NUMBER(7) NULL,
       quantidade   NUMBER(7) NULL,
       nuit_id      NUMBER(9) NULL
);

ALTER TABLE MOVIMENTACAO_ESTOQUE
       ADD  ( CONSTRAINT pk_movimentacao_estoque PRIMARY KEY (estoque_id) ) ;
ALTER TABLE MOVIMENTACAO_ESTOQUE
       ADD  ( CONSTRAINT ck_estoque_tipo CHECK (tipo IN ('Entrada','Saida','Transferencia','Perda')) ) ;
ALTER TABLE MOVIMENTACAO_ESTOQUE
       ADD  ( CONSTRAINT ck_estoque_quantidade CHECK (quantidade IS NULL OR quantidade > 0) ) ;

-- ---------------------------------------------------------------------
-- TABELA: PERDAS
-- O QUE FAZ POR COMPLETO:
-- Regista quebras de stock (mercadorias danificadas, deterioradas ou roubadas),
-- vinculadas ao movimento correspondente em MOVIMENTACAO_ESTOQUE.
-- ---------------------------------------------------------------------
CREATE TABLE PERDAS (
       estoque_id  NUMBER(7) NOT NULL,
       quantidade  NUMBER(7) NULL
);

ALTER TABLE PERDAS
       ADD  ( CONSTRAINT pk_perdas PRIMARY KEY (estoque_id) ) ;
ALTER TABLE PERDAS
       ADD  ( CONSTRAINT ck_perdas_qtd CHECK (quantidade IS NULL OR quantidade > 0) ) ;

-- ---------------------------------------------------------------------
-- TABELA: TRANSFERENCIA
-- O QUE FAZ POR COMPLETO:
-- Modela as trocas de stock entre duas lojas distintas (loja_origem <> loja_destino),
-- associando a quantidade transferida ao movimento mestre.
-- ---------------------------------------------------------------------
CREATE TABLE TRANSFERENCIA (
       estoque_id       NUMBER(7) NOT NULL,
       loja_origem_id   NUMBER(7) NOT NULL,
       loja_destino_id  NUMBER(7) NOT NULL,
       quantidade       NUMBER(7) NOT NULL
);

ALTER TABLE TRANSFERENCIA
       ADD  ( CONSTRAINT pk_transferencia PRIMARY KEY (estoque_id) ) ;
ALTER TABLE TRANSFERENCIA
       ADD  ( CONSTRAINT ck_transf_lojas CHECK (loja_origem_id <> loja_destino_id) ) ;
ALTER TABLE TRANSFERENCIA
       ADD  ( CONSTRAINT ck_transf_qtd CHECK (quantidade > 0) ) ;

-- ---------------------------------------------------------------------
-- TABELA: ESTOQUE_VENDEDOR
-- O QUE FAZ POR COMPLETO:
-- Vincula movimentos de stock aos vendedores responsáveis quando aplicável.
-- ---------------------------------------------------------------------
CREATE TABLE ESTOQUE_VENDEDOR (
       estoque_vendedor_id  NUMBER(7) NOT NULL,
       estoque_id           NUMBER(7) NOT NULL,
       id_vendedor          NUMBER(7) NOT NULL
);

ALTER TABLE ESTOQUE_VENDEDOR
       ADD  ( CONSTRAINT pk_estoque_vendedor PRIMARY KEY (estoque_vendedor_id) ) ;
ALTER TABLE ESTOQUE_VENDEDOR
       ADD  ( CONSTRAINT uq_estoque_vendedor UNIQUE (estoque_id, id_vendedor) ) ;

-- ---------------------------------------------------------------------
-- TABELA: PRODUTO_TRANSACAO
-- O QUE FAZ POR COMPLETO:
-- Linhas de itens de cada venda: armazena produto, venda associada, quantidade
-- vendida e preço unitário praticado (ambos estritamente positivos).
-- ---------------------------------------------------------------------
CREATE TABLE PRODUTO_TRANSACAO (
       produto_transacao_id  NUMBER(7) NOT NULL,
       cod_produto           NUMBER(7) NOT NULL,
       id_transacao          NUMBER(7) NOT NULL,
       quantidade            NUMBER(7) NOT NULL,
       preco_unitario        NUMBER(11) NOT NULL
);

ALTER TABLE PRODUTO_TRANSACAO
       ADD  ( CONSTRAINT pk_produto_transacao PRIMARY KEY (produto_transacao_id) ) ;
ALTER TABLE PRODUTO_TRANSACAO
       ADD  ( CONSTRAINT uq_produto_transacao UNIQUE (id_transacao, cod_produto) ) ;
ALTER TABLE PRODUTO_TRANSACAO
       ADD  ( CONSTRAINT ck_prodtrans_qtd CHECK (quantidade > 0) ) ;
ALTER TABLE PRODUTO_TRANSACAO
       ADD  ( CONSTRAINT ck_prodtrans_preco CHECK (preco_unitario > 0) ) ;

-- ---------------------------------------------------------------------
-- TABELA: PRODUTOS_VENDIDOS
-- O QUE FAZ POR COMPLETO:
-- Tabela associativa mantida pelos triggers para mapear de forma desnormalizada
-- a relação N:M entre transações e produtos comercializados.
-- ---------------------------------------------------------------------
CREATE TABLE PRODUTOS_VENDIDOS (
       id_transacao  NUMBER(7) NOT NULL,
       cod_produto   NUMBER(7) NOT NULL
);

ALTER TABLE PRODUTOS_VENDIDOS
       ADD  ( CONSTRAINT pk_produtos_vendidos PRIMARY KEY (id_transacao, cod_produto) ) ;

-- ---------------------------------------------------------------------
-- TABELA: HISTORICO
-- O QUE FAZ POR COMPLETO:
-- Regista o histórico de produção de vendas atribuído individualmente a cada
-- vendedor para apuração de produtividade e comissões.
-- ---------------------------------------------------------------------
CREATE TABLE HISTORICO (
       id_vendedor           NUMBER(7) NOT NULL,
       produto_transacao_id  NUMBER(7) NOT NULL,
       quantidade            NUMBER(7) NOT NULL,
       valor_unitario        NUMBER(11,2) NOT NULL
);

ALTER TABLE HISTORICO
       ADD  ( CONSTRAINT pk_historico PRIMARY KEY (id_vendedor, produto_transacao_id) ) ;
ALTER TABLE HISTORICO
       ADD  ( CONSTRAINT ck_historico_qtd CHECK (quantidade > 0) ) ;
ALTER TABLE HISTORICO
       ADD  ( CONSTRAINT ck_historico_valor CHECK (valor_unitario > 0) ) ;

-- ---------------------------------------------------------------------
-- TABELA: TRANSACAO_LICENCA
-- O QUE FAZ POR COMPLETO:
-- Associa cada venda às licenças municipais que se encontravam válidas no momento
-- exato da operação, garantindo comprovação de regularidade fiscal.
-- ---------------------------------------------------------------------
CREATE TABLE TRANSACAO_LICENCA (
       transacao_licenca_id  NUMBER(7) NOT NULL,
       id_transacao          NUMBER(7) NOT NULL,
       num_licenca           NUMBER(7) NOT NULL
);

ALTER TABLE TRANSACAO_LICENCA
       ADD  ( CONSTRAINT pk_transacao_licenca PRIMARY KEY (transacao_licenca_id) ) ;
ALTER TABLE TRANSACAO_LICENCA
       ADD  ( CONSTRAINT uq_transacao_licenca UNIQUE (id_transacao, num_licenca) ) ;

-- ---------------------------------------------------------------------
-- TABELA: ROTA
-- O QUE FAZ POR COMPLETO:
-- Regista os itinerários comerciais pertencentes aos vendedores ambulantes.
-- ---------------------------------------------------------------------
CREATE TABLE ROTA (
       rota_id      NUMBER(7) NOT NULL,
       id_vendedor  NUMBER(7) NOT NULL
);

ALTER TABLE ROTA
       ADD  ( CONSTRAINT pk_rota PRIMARY KEY (rota_id) ) ;

-- ---------------------------------------------------------------------
-- TABELA: HORARIO
-- O QUE FAZ POR COMPLETO:
-- Define a escala semanal das rotas: dia da semana, hora de início e de fim,
-- exigindo que o horário de término seja posterior ao de início.
-- ---------------------------------------------------------------------
CREATE TABLE HORARIO (
       rota_id  NUMBER(7) NOT NULL,
       dia      VARCHAR2(15) NOT NULL,
       inicio   VARCHAR2(5) NOT NULL,
       fim      VARCHAR2(5) NOT NULL
);

ALTER TABLE HORARIO
       ADD  ( CONSTRAINT pk_horario PRIMARY KEY (rota_id, dia, inicio) ) ;
ALTER TABLE HORARIO
       ADD  ( CONSTRAINT ck_horario_dia CHECK (dia IN ('Segunda','Terca','Quarta','Quinta','Sexta','Sabado','Domingo')) ) ;
ALTER TABLE HORARIO
       ADD  ( CONSTRAINT ck_horario_ordem CHECK (fim > inicio) ) ;

-- ---------------------------------------------------------------------
-- TABELA: PONTO_VENDA
-- O QUE FAZ POR COMPLETO:
-- Mapeia os pontos geográficos ou locais de paragem onde os ambulantes podem
-- efetuar vendas durante o itinerário da rota.
-- ---------------------------------------------------------------------
CREATE TABLE PONTO_VENDA (
       ponto_id     NUMBER(7) NOT NULL,
       localizacao  VARCHAR2(80) NOT NULL,
       rota_id      NUMBER(7) NOT NULL
);

ALTER TABLE PONTO_VENDA
       ADD  ( CONSTRAINT pk_ponto_venda PRIMARY KEY (ponto_id) ) ;

-- ---------------------------------------------------------------------
-- TABELA: INSPECAO
-- O QUE FAZ POR COMPLETO:
-- Registo mestre de atos de fiscalização municipal ou interna, com data e
-- classificação do tipo ('Sanitaria' ou 'Conformidade').
-- ---------------------------------------------------------------------
CREATE TABLE INSPECAO (
       inspecao_id  NUMBER(7) NOT NULL,
       data         DATE NOT NULL,
       tipo         VARCHAR2(15) NOT NULL
);

ALTER TABLE INSPECAO
       ADD  ( CONSTRAINT pk_inspecao PRIMARY KEY (inspecao_id) ) ;
ALTER TABLE INSPECAO
       ADD  ( CONSTRAINT ck_inspecao_tipo CHECK (tipo IN ('Sanitaria','Conformidade')) ) ;

-- ---------------------------------------------------------------------
-- TABELA: RESULTADO
-- O QUE FAZ POR COMPLETO:
-- Guarda o parecer técnico oficial de cada inspeção ('Conforme' ou 'Nao conforme').
-- ---------------------------------------------------------------------
CREATE TABLE RESULTADO (
       inspecao_id  NUMBER(7) NOT NULL,
       tipo         VARCHAR2(15) NOT NULL
);

ALTER TABLE RESULTADO
       ADD  ( CONSTRAINT pk_resultado PRIMARY KEY (inspecao_id) ) ;
ALTER TABLE RESULTADO
       ADD  ( CONSTRAINT ck_resultado_tipo CHECK (tipo IN ('Conforme','Nao conforme')) ) ;

-- ---------------------------------------------------------------------
-- TABELA: EVENTUAIS
-- O QUE FAZ POR COMPLETO:
-- Guarda a descrição detalhada das irregularidades ou anomalias detetadas
-- durante fiscalizações que apresentem parecer de não conformidade.
-- ---------------------------------------------------------------------
CREATE TABLE EVENTUAIS (
       inspecao_id  NUMBER(7) NOT NULL,
       descricao    VARCHAR2(100) NULL
);

ALTER TABLE EVENTUAIS
       ADD  ( CONSTRAINT pk_eventuais PRIMARY KEY (inspecao_id) ) ;

-- =====================================================================
-- 3. CHAVES ESTRANGEIRAS (FOREIGN KEYS)
-- O QUE FAZ POR COMPLETO:
-- Estabelece as regras de integridade referencial entre as entidades do mercado,
-- configurando exclusoes em cascata (ON DELETE CASCADE) onde a dependencia for
-- total (ex.: dados biograficos, subtipos de vendedores e licencas).
-- =====================================================================
ALTER TABLE LOJA
       ADD  ( CONSTRAINT fk_loja_area FOREIGN KEY (localizacao)
                             REFERENCES AREA (localizacao) ) ;

ALTER TABLE LOJA
       ADD  ( CONSTRAINT fk_loja_inspecao FOREIGN KEY (inspecao_id)
                             REFERENCES INSPECAO (inspecao_id) ) ;

ALTER TABLE LOJA
       ADD  ( CONSTRAINT fk_loja_users FOREIGN KEY (user_id)
                             REFERENCES USERS (user_id) ) ;

ALTER TABLE VENDEDOR
       ADD  ( CONSTRAINT fk_vendedor_loja FOREIGN KEY (loja_id)
                             REFERENCES LOJA (loja_id) ) ;

ALTER TABLE REGISTRO
       ADD  ( CONSTRAINT fk_registro_vendedor FOREIGN KEY (id_vendedor)
                             REFERENCES VENDEDOR (id_vendedor) ON DELETE CASCADE ) ;

ALTER TABLE DOCUMENTACAO
       ADD  ( CONSTRAINT fk_documentacao_vendedor FOREIGN KEY (id_vendedor)
                             REFERENCES VENDEDOR (id_vendedor) ON DELETE CASCADE ) ;

ALTER TABLE LICENCA
       ADD  ( CONSTRAINT fk_licenca_vendedor FOREIGN KEY (id_vendedor)
                             REFERENCES VENDEDOR (id_vendedor) ON DELETE CASCADE ) ;

ALTER TABLE TRANSACAO
       ADD  ( CONSTRAINT fk_transacao_vendedor FOREIGN KEY (id_vendedor)
                             REFERENCES VENDEDOR (id_vendedor) ) ;

ALTER TABLE SUBCATEGORIA
       ADD  ( CONSTRAINT fk_subcategoria_categoria FOREIGN KEY (categoria_id)
                             REFERENCES CATEGORIA (categoria_id) ) ;

ALTER TABLE PRODUTO
       ADD  ( CONSTRAINT fk_produto_categoria FOREIGN KEY (categoria_id)
                             REFERENCES CATEGORIA (categoria_id) ) ;

ALTER TABLE PRODUTO
       ADD  ( CONSTRAINT fk_produto_inspecao FOREIGN KEY (inspecao_id)
                             REFERENCES INSPECAO (inspecao_id) ) ;

ALTER TABLE PRODUTO
       ADD  ( CONSTRAINT fk_produto_estoque FOREIGN KEY (estoque_id)
                             REFERENCES MOVIMENTACAO_ESTOQUE (estoque_id) ) ;

ALTER TABLE DESCRICAO
       ADD  ( CONSTRAINT fk_descricao_produto FOREIGN KEY (cod_produto)
                             REFERENCES PRODUTO (cod_produto) ON DELETE CASCADE ) ;

ALTER TABLE CONTACTO
       ADD  ( CONSTRAINT fk_contacto_fornecedor FOREIGN KEY (nuit_id)
                             REFERENCES FORNECEDOR (nuit_id) ON DELETE CASCADE ) ;

ALTER TABLE FORNECEDOR_PRODUTO
       ADD  ( CONSTRAINT fk_fornprod_fornecedor FOREIGN KEY (nuit_id)
                             REFERENCES FORNECEDOR (nuit_id) ) ;

ALTER TABLE FORNECEDOR_PRODUTO
       ADD  ( CONSTRAINT fk_fornprod_produto FOREIGN KEY (cod_produto)
                             REFERENCES PRODUTO (cod_produto) ) ;

ALTER TABLE CERTIFICACAO
       ADD  ( CONSTRAINT fk_certificacao_fornecedor FOREIGN KEY (nuit_id)
                             REFERENCES FORNECEDOR (nuit_id) ) ;

ALTER TABLE CERTIFICACAO
       ADD  ( CONSTRAINT fk_certificacao_produto FOREIGN KEY (cod_produto)
                             REFERENCES PRODUTO (cod_produto) ) ;

ALTER TABLE MOVIMENTACAO_ESTOQUE
       ADD  ( CONSTRAINT fk_movestoque_loja FOREIGN KEY (loja_id)
                             REFERENCES LOJA (loja_id) ) ;

ALTER TABLE MOVIMENTACAO_ESTOQUE
       ADD  ( CONSTRAINT fk_movestoque_produto FOREIGN KEY (cod_produto)
                             REFERENCES PRODUTO (cod_produto) ) ;

ALTER TABLE MOVIMENTACAO_ESTOQUE
       ADD  ( CONSTRAINT fk_movestoque_fornecedor FOREIGN KEY (nuit_id)
                             REFERENCES FORNECEDOR (nuit_id) ) ;

ALTER TABLE PERDAS
       ADD  ( CONSTRAINT fk_perdas_movestoque FOREIGN KEY (estoque_id)
                             REFERENCES MOVIMENTACAO_ESTOQUE (estoque_id) ON DELETE CASCADE ) ;

ALTER TABLE TRANSFERENCIA
       ADD  ( CONSTRAINT fk_transf_movestoque FOREIGN KEY (estoque_id)
                             REFERENCES MOVIMENTACAO_ESTOQUE (estoque_id) ON DELETE CASCADE ) ;

ALTER TABLE TRANSFERENCIA
       ADD  ( CONSTRAINT fk_transf_origem FOREIGN KEY (loja_origem_id)
                             REFERENCES LOJA (loja_id) ) ;

ALTER TABLE TRANSFERENCIA
       ADD  ( CONSTRAINT fk_transf_destino FOREIGN KEY (loja_destino_id)
                             REFERENCES LOJA (loja_id) ) ;

ALTER TABLE ESTOQUE_VENDEDOR
       ADD  ( CONSTRAINT fk_estvend_movestoque FOREIGN KEY (estoque_id)
                             REFERENCES MOVIMENTACAO_ESTOQUE (estoque_id) ON DELETE CASCADE ) ;

ALTER TABLE ESTOQUE_VENDEDOR
       ADD  ( CONSTRAINT fk_estvend_vendedor FOREIGN KEY (id_vendedor)
                             REFERENCES VENDEDOR (id_vendedor) ) ;

ALTER TABLE PRODUTO_TRANSACAO
       ADD  ( CONSTRAINT fk_prodtrans_produto FOREIGN KEY (cod_produto)
                             REFERENCES PRODUTO (cod_produto) ) ;

ALTER TABLE PRODUTO_TRANSACAO
       ADD  ( CONSTRAINT fk_prodtrans_transacao FOREIGN KEY (id_transacao)
                             REFERENCES TRANSACAO (id_transacao) ON DELETE CASCADE ) ;

ALTER TABLE HISTORICO
       ADD  ( CONSTRAINT fk_historico_vendedor FOREIGN KEY (id_vendedor)
                             REFERENCES VENDEDOR (id_vendedor) ) ;

ALTER TABLE HISTORICO
       ADD  ( CONSTRAINT fk_historico_prodtrans FOREIGN KEY (produto_transacao_id)
                             REFERENCES PRODUTO_TRANSACAO (produto_transacao_id) ON DELETE CASCADE ) ;

ALTER TABLE TRANSACAO_LICENCA
       ADD  ( CONSTRAINT fk_translic_transacao FOREIGN KEY (id_transacao)
                             REFERENCES TRANSACAO (id_transacao) ON DELETE CASCADE ) ;

ALTER TABLE TRANSACAO_LICENCA
       ADD  ( CONSTRAINT fk_translic_licenca FOREIGN KEY (num_licenca)
                             REFERENCES LICENCA (num_licenca) ) ;

ALTER TABLE HORARIO
       ADD  ( CONSTRAINT fk_horario_rota FOREIGN KEY (rota_id)
                             REFERENCES ROTA (rota_id) ON DELETE CASCADE ) ;

ALTER TABLE PONTO_VENDA
       ADD  ( CONSTRAINT fk_pontovenda_rota FOREIGN KEY (rota_id)
                             REFERENCES ROTA (rota_id) ON DELETE CASCADE ) ;

ALTER TABLE RESULTADO
       ADD  ( CONSTRAINT fk_resultado_inspecao FOREIGN KEY (inspecao_id)
                             REFERENCES INSPECAO (inspecao_id) ON DELETE CASCADE ) ;

ALTER TABLE EVENTUAIS
       ADD  ( CONSTRAINT fk_eventuais_inspecao FOREIGN KEY (inspecao_id)
                             REFERENCES INSPECAO (inspecao_id) ON DELETE CASCADE ) ;

ALTER TABLE VENDEDOR_AMBULANTE
       ADD  ( CONSTRAINT fk_ambulante_vendedor FOREIGN KEY (id_vendedor)
                             REFERENCES VENDEDOR (id_vendedor) ON DELETE CASCADE ) ;

ALTER TABLE VENDEDOR_FIXO
       ADD  ( CONSTRAINT fk_fixo_vendedor FOREIGN KEY (id_vendedor)
                             REFERENCES VENDEDOR (id_vendedor) ON DELETE CASCADE ) ;

ALTER TABLE VENDEDOR_TEMPORARIO
       ADD  ( CONSTRAINT fk_temporario_vendedor FOREIGN KEY (id_vendedor)
                             REFERENCES VENDEDOR (id_vendedor) ON DELETE CASCADE ) ;

ALTER TABLE ROTA
       ADD  ( CONSTRAINT fk_rota_ambulante FOREIGN KEY (id_vendedor)
                             REFERENCES VENDEDOR_AMBULANTE (id_vendedor) ) ;

ALTER TABLE DATA_FIM
       ADD  ( CONSTRAINT fk_datafim_temporario FOREIGN KEY (id_vendedor)
                             REFERENCES VENDEDOR_TEMPORARIO (id_vendedor) ON DELETE CASCADE ) ;

ALTER TABLE DATA_VALIDADE
       ADD  ( CONSTRAINT fk_datavalidade_documentacao FOREIGN KEY (id_vendedor)
                             REFERENCES DOCUMENTACAO (id_vendedor) ON DELETE CASCADE ) ;

ALTER TABLE DATA_VALIDADE_LICENCA
       ADD  ( CONSTRAINT fk_datavallic_licenca FOREIGN KEY (num_licenca)
                             REFERENCES LICENCA (num_licenca) ON DELETE CASCADE ) ;

ALTER TABLE PRODUTOS_VENDIDOS
       ADD  ( CONSTRAINT fk_prodvend_transacao FOREIGN KEY (id_transacao)
                             REFERENCES TRANSACAO (id_transacao) ) ;

ALTER TABLE PRODUTOS_VENDIDOS
       ADD  ( CONSTRAINT fk_prodvend_produto FOREIGN KEY (cod_produto)
                             REFERENCES PRODUTO (cod_produto) ) ;

-- =====================================================================
-- 4. INDICES
-- O QUE FAZ POR COMPLETO:
-- Cria indices secundários sobre chaves estrangeiras e colunas de consulta
-- frequente (loja_id, datas de transacao e validade, cod_produto, categorias),
-- otimizando o plano de execucao de queries, juncoes e relatorios.
-- =====================================================================
CREATE INDEX ix_vendedor_loja ON VENDEDOR (loja_id);
CREATE INDEX ix_loja_area ON LOJA (localizacao);
CREATE INDEX ix_loja_inspecao ON LOJA (inspecao_id);
CREATE INDEX ix_licenca_vendedor ON LICENCA (id_vendedor);
CREATE INDEX ix_datavallic_validade ON DATA_VALIDADE_LICENCA (data_validade);
CREATE INDEX ix_transacao_vendedor ON TRANSACAO (id_vendedor);
CREATE INDEX ix_transacao_data ON TRANSACAO (data);
CREATE INDEX ix_subcategoria_categoria ON SUBCATEGORIA (categoria_id);
CREATE INDEX ix_produto_categoria ON PRODUTO (categoria_id);
CREATE INDEX ix_produto_inspecao ON PRODUTO (inspecao_id);
CREATE INDEX ix_produto_estoque ON PRODUTO (estoque_id);
CREATE INDEX ix_produto_prazo ON PRODUTO (prazo_validade);
CREATE INDEX ix_fornprod_fornecedor ON FORNECEDOR_PRODUTO (nuit_id);
CREATE INDEX ix_fornprod_produto ON FORNECEDOR_PRODUTO (cod_produto);
CREATE INDEX ix_certificacao_fornecedor ON CERTIFICACAO (nuit_id);
CREATE INDEX ix_certificacao_produto ON CERTIFICACAO (cod_produto);
CREATE INDEX ix_estoque_loja_data ON MOVIMENTACAO_ESTOQUE (loja_id, data);
CREATE INDEX ix_mov_produto ON MOVIMENTACAO_ESTOQUE (cod_produto, loja_id);
CREATE INDEX ix_mov_fornecedor ON MOVIMENTACAO_ESTOQUE (nuit_id);
CREATE INDEX ix_transf_origem ON TRANSFERENCIA (loja_origem_id);
CREATE INDEX ix_transf_destino ON TRANSFERENCIA (loja_destino_id);
CREATE INDEX ix_estvend_vendedor ON ESTOQUE_VENDEDOR (id_vendedor);
CREATE INDEX ix_prodtrans_produto ON PRODUTO_TRANSACAO (cod_produto);
CREATE INDEX ix_historico_prodtrans ON HISTORICO (produto_transacao_id);
CREATE INDEX ix_translic_licenca ON TRANSACAO_LICENCA (num_licenca);
CREATE INDEX ix_ponto_rota ON PONTO_VENDA (rota_id);
CREATE INDEX ix_rota_ambulante ON ROTA (id_vendedor);
CREATE INDEX ix_prodvend_produto ON PRODUTOS_VENDIDOS (cod_produto);

COMMIT;
PROMPT Tabelas, sequencias e indices criados.
SET ECHO ON
