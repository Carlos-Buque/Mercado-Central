-- =====================================================================
-- ISCTEM - Base de Dados I - Sistema de Gestao de Mercado Central - Grupo 5
-- 02 - SCRIPT DE INSERCAO DE DADOS INICIAIS DE TESTE E POVOAMENTO
-- =====================================================================
SET ECHO OFF
SET DEFINE OFF

-- ------------------------------------------------------------------
-- SECÇÃO: AREA
-- O QUE FAZ POR COMPLETO:
-- Cadastra as localizacoes e corredores fisicos do mercado central (Frescos,
-- Cereais, Vestuario, Peixe, Bebidas e Utilidades) com as respetivas metragens
-- em metros quadrados, servindo de base para o cadastro das lojas.
-- ------------------------------------------------------------------
INSERT INTO area (localizacao, area_ocupada) VALUES ('Frescos/Corredor A', 12.5);
INSERT INTO area (localizacao, area_ocupada) VALUES ('Frescos/Corredor B', 10);
INSERT INTO area (localizacao, area_ocupada) VALUES ('Cereais/Corredor A', 15);
INSERT INTO area (localizacao, area_ocupada) VALUES ('Cereais/Corredor B', 14);
INSERT INTO area (localizacao, area_ocupada) VALUES ('Vestuario/Corredor A', 9.5);
INSERT INTO area (localizacao, area_ocupada) VALUES ('Vestuario/Corredor B', 11);
INSERT INTO area (localizacao, area_ocupada) VALUES ('Peixe/Corredor A', 8);
INSERT INTO area (localizacao, area_ocupada) VALUES ('Peixe/Corredor B', 8.5);
INSERT INTO area (localizacao, area_ocupada) VALUES ('Bebidas/Corredor A', 12);
INSERT INTO area (localizacao, area_ocupada) VALUES ('Bebidas/Corredor B', 10.5);
INSERT INTO area (localizacao, area_ocupada) VALUES ('Utilidades/Corredor A', 13);
INSERT INTO area (localizacao, area_ocupada) VALUES ('Utilidades/Corredor B', 9);

-- ------------------------------------------------------------------
-- SECÇÃO: USERS
-- O QUE FAZ POR COMPLETO:
-- Cria a conta mestre do Administrador ('admin' com perfil 'Adm') e 12 contas
-- de operadores de loja ('loja01' a 'loja12' com perfil 'Loja') utilizando a
-- sequencia seq_users para autenticacao no sistema.
-- ------------------------------------------------------------------
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'admin', 'Adm@2026', 'Adm');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja01', 'Loja01#26', 'Loja');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja02', 'Loja02#26', 'Loja');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja03', 'Loja03#26', 'Loja');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja04', 'Loja04#26', 'Loja');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja05', 'Loja05#26', 'Loja');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja06', 'Loja06#26', 'Loja');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja07', 'Loja07#26', 'Loja');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja08', 'Loja08#26', 'Loja');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja09', 'Loja09#26', 'Loja');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja10', 'Loja10#26', 'Loja');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja11', 'Loja11#26', 'Loja');
INSERT INTO users (user_id, nome, password, tipo_user) VALUES (seq_users.NEXTVAL, 'loja12', 'Loja12#26', 'Loja');

-- ------------------------------------------------------------------
-- SECÇÃO: LOJA
-- O QUE FAZ POR COMPLETO:
-- Regista 12 lojas fisicas numeradas de 1 a 12, associando cada uma a sua
-- localizacao em AREA e ao respetivo utilizador responsavel atraves de subquery.
-- ------------------------------------------------------------------
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Frescos/Corredor A', (SELECT user_id FROM users WHERE nome = 'loja01'));
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Frescos/Corredor B', (SELECT user_id FROM users WHERE nome = 'loja02'));
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Cereais/Corredor A', (SELECT user_id FROM users WHERE nome = 'loja03'));
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Cereais/Corredor B', (SELECT user_id FROM users WHERE nome = 'loja04'));
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Vestuario/Corredor A', (SELECT user_id FROM users WHERE nome = 'loja05'));
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Vestuario/Corredor B', (SELECT user_id FROM users WHERE nome = 'loja06'));
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Peixe/Corredor A', (SELECT user_id FROM users WHERE nome = 'loja07'));
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Peixe/Corredor B', (SELECT user_id FROM users WHERE nome = 'loja08'));
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Bebidas/Corredor A', (SELECT user_id FROM users WHERE nome = 'loja09'));
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Bebidas/Corredor B', (SELECT user_id FROM users WHERE nome = 'loja10'));
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Utilidades/Corredor A', (SELECT user_id FROM users WHERE nome = 'loja11'));
INSERT INTO loja (loja_id, localizacao, user_id) VALUES (seq_loja.NEXTVAL, 'Utilidades/Corredor B', (SELECT user_id FROM users WHERE nome = 'loja12'));

-- ------------------------------------------------------------------
-- SECÇÃO: VENDEDOR E SUBTIPOS
-- O QUE FAZ POR COMPLETO:
-- Cadastra 10 vendedores vinculados as respetivas lojas e insere nas tabelas de
-- subtipo especializado: vendedores 1-4 em VENDEDOR_FIXO; vendedores 5-7 em
-- VENDEDOR_TEMPORARIO com o seu periodo de contrato em DATA_FIM; e vendedores 8-10
-- em VENDEDOR_AMBULANTE.
-- ------------------------------------------------------------------
INSERT INTO vendedor (id_vendedor, tipo_vendedor, loja_id) VALUES (seq_vendedor.NEXTVAL, 'Fixo', 1);
INSERT INTO vendedor (id_vendedor, tipo_vendedor, loja_id) VALUES (seq_vendedor.NEXTVAL, 'Fixo', 2);
INSERT INTO vendedor (id_vendedor, tipo_vendedor, loja_id) VALUES (seq_vendedor.NEXTVAL, 'Fixo', 3);
INSERT INTO vendedor (id_vendedor, tipo_vendedor, loja_id) VALUES (seq_vendedor.NEXTVAL, 'Fixo', 4);
INSERT INTO vendedor (id_vendedor, tipo_vendedor, loja_id) VALUES (seq_vendedor.NEXTVAL, 'Temporario', 5);
INSERT INTO vendedor (id_vendedor, tipo_vendedor, loja_id) VALUES (seq_vendedor.NEXTVAL, 'Temporario', 6);
INSERT INTO vendedor (id_vendedor, tipo_vendedor, loja_id) VALUES (seq_vendedor.NEXTVAL, 'Temporario', 7);
INSERT INTO vendedor (id_vendedor, tipo_vendedor, loja_id) VALUES (seq_vendedor.NEXTVAL, 'Ambulante', 8);
INSERT INTO vendedor (id_vendedor, tipo_vendedor, loja_id) VALUES (seq_vendedor.NEXTVAL, 'Ambulante', 9);
INSERT INTO vendedor (id_vendedor, tipo_vendedor, loja_id) VALUES (seq_vendedor.NEXTVAL, 'Ambulante', 10);

INSERT INTO vendedor_fixo (id_vendedor) VALUES (1);
INSERT INTO vendedor_fixo (id_vendedor) VALUES (2);
INSERT INTO vendedor_fixo (id_vendedor) VALUES (3);
INSERT INTO vendedor_fixo (id_vendedor) VALUES (4);

INSERT INTO vendedor_temporario (id_vendedor) VALUES (5);
INSERT INTO vendedor_temporario (id_vendedor) VALUES (6);
INSERT INTO vendedor_temporario (id_vendedor) VALUES (7);

INSERT INTO data_fim (id_vendedor, data_inicio, data_fim) VALUES (5, DATE '2026-08-01', DATE '2026-12-31');
INSERT INTO data_fim (id_vendedor, data_inicio, data_fim) VALUES (6, DATE '2026-09-01', DATE '2026-11-30');
INSERT INTO data_fim (id_vendedor, data_inicio, data_fim) VALUES (7, DATE '2026-07-01', DATE '2027-01-31');

INSERT INTO vendedor_ambulante (id_vendedor) VALUES (8);
INSERT INTO vendedor_ambulante (id_vendedor) VALUES (9);
INSERT INTO vendedor_ambulante (id_vendedor) VALUES (10);

-- ------------------------------------------------------------------
-- SECÇÃO: REGISTRO
-- O QUE FAZ POR COMPLETO:
-- Insere os dados de identidade civil e fiscal de cada vendedor (nome completo,
-- NUIT de 9 digitos, data de nascimento e endereco residencial com bairro e casa).
-- ------------------------------------------------------------------
INSERT INTO registro (id_vendedor, nome, nuit, data_nascimento, bairro, nr_casa) VALUES (1, 'Joaquim Macuacua', '101234567', DATE '1980-03-12', 'Xipamanine', '12');
INSERT INTO registro (id_vendedor, nome, nuit, data_nascimento, bairro, nr_casa) VALUES (2, 'Amelia Nhaca', '102345678', DATE '1985-07-25', 'Mafalala', '45');
INSERT INTO registro (id_vendedor, nome, nuit, data_nascimento, bairro, nr_casa) VALUES (3, 'Fatima Sitoe', '103456789', DATE '1990-11-02', 'Chamanculo', '8');
INSERT INTO registro (id_vendedor, nome, nuit, data_nascimento, bairro, nr_casa) VALUES (4, 'Antonio Cossa', '104567890', DATE '1975-01-30', 'Maxaquene', '101');
INSERT INTO registro (id_vendedor, nome, nuit, data_nascimento, bairro, nr_casa) VALUES (5, 'Lurdes Chongo', '105678901', DATE '1995-05-18', 'Polana Canico', '23');
INSERT INTO registro (id_vendedor, nome, nuit, data_nascimento, bairro, nr_casa) VALUES (6, 'Samuel Mabunda', '106789012', DATE '1998-09-09', 'Hulene', '67');
INSERT INTO registro (id_vendedor, nome, nuit, data_nascimento, bairro, nr_casa) VALUES (7, 'Ines Tembe', '107890123', DATE '1992-12-21', 'Malhangalene', '5');
INSERT INTO registro (id_vendedor, nome, nuit, data_nascimento, bairro, nr_casa) VALUES (8, 'Rui Mondlane', '108901234', DATE '1988-04-04', 'Jardim', '34');
INSERT INTO registro (id_vendedor, nome, nuit, data_nascimento, bairro, nr_casa) VALUES (9, 'Celeste Guambe', '109012345', DATE '1983-08-15', 'Zimpeto', '90');
INSERT INTO registro (id_vendedor, nome, nuit, data_nascimento, bairro, nr_casa) VALUES (10, 'Domingos Muianga', '110123456', DATE '1991-06-27', 'Magoanine', '17');

-- ------------------------------------------------------------------
-- SECÇÃO: DOCUMENTACAO E DATA_VALIDADE (ALVARA)
-- O QUE FAZ POR COMPLETO:
-- Atribui o numero de alvara comercial individual a cada vendedor em DOCUMENTACAO
-- e define o seu intervalo de vigencia (data_emissao e data_validade) em DATA_VALIDADE.
-- ------------------------------------------------------------------
INSERT INTO documentacao (id_vendedor, nr_alvara) VALUES (1, 'ALV-2026-001');
INSERT INTO documentacao (id_vendedor, nr_alvara) VALUES (2, 'ALV-2026-002');
INSERT INTO documentacao (id_vendedor, nr_alvara) VALUES (3, 'ALV-2026-003');
INSERT INTO documentacao (id_vendedor, nr_alvara) VALUES (4, 'ALV-2026-004');
INSERT INTO documentacao (id_vendedor, nr_alvara) VALUES (5, 'ALV-2026-005');
INSERT INTO documentacao (id_vendedor, nr_alvara) VALUES (6, 'ALV-2026-006');
INSERT INTO documentacao (id_vendedor, nr_alvara) VALUES (7, 'ALV-2026-007');
INSERT INTO documentacao (id_vendedor, nr_alvara) VALUES (8, 'ALV-2026-008');
INSERT INTO documentacao (id_vendedor, nr_alvara) VALUES (9, 'ALV-2026-009');
INSERT INTO documentacao (id_vendedor, nr_alvara) VALUES (10, 'ALV-2026-010');

INSERT INTO data_validade (id_vendedor, data_emissao, data_validade) VALUES (1, DATE '2025-01-15', DATE '2027-01-15');
INSERT INTO data_validade (id_vendedor, data_emissao, data_validade) VALUES (2, DATE '2025-01-15', DATE '2027-01-15');
INSERT INTO data_validade (id_vendedor, data_emissao, data_validade) VALUES (3, DATE '2025-01-15', DATE '2027-01-15');
INSERT INTO data_validade (id_vendedor, data_emissao, data_validade) VALUES (4, DATE '2025-01-15', DATE '2027-01-15');
INSERT INTO data_validade (id_vendedor, data_emissao, data_validade) VALUES (5, DATE '2025-01-15', DATE '2027-01-15');
INSERT INTO data_validade (id_vendedor, data_emissao, data_validade) VALUES (6, DATE '2026-01-15', DATE '2027-12-31');
INSERT INTO data_validade (id_vendedor, data_emissao, data_validade) VALUES (7, DATE '2026-01-15', DATE '2027-12-31');
INSERT INTO data_validade (id_vendedor, data_emissao, data_validade) VALUES (8, DATE '2026-01-15', DATE '2027-12-31');
INSERT INTO data_validade (id_vendedor, data_emissao, data_validade) VALUES (9, DATE '2026-01-15', DATE '2027-12-31');
INSERT INTO data_validade (id_vendedor, data_emissao, data_validade) VALUES (10, DATE '2026-01-15', DATE '2027-12-31');

-- ------------------------------------------------------------------
-- SECÇÃO: LICENCA E DATA_VALIDADE_LICENCA
-- O QUE FAZ POR COMPLETO:
-- Emite 15 licencas municipais (Ocupacao, Sanitaria e Comercial) distribuídas
-- pelos vendedores, definindo prazos validos e propositadamente prazos vencidos
-- para permitir a simulacao e teste de consultas de alertas.
-- ------------------------------------------------------------------
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Ocupacao', 1);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Sanitaria', 1);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Comercial', 1);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Ocupacao', 2);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Comercial', 2);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Sanitaria', 3);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Comercial', 3);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Ocupacao', 4);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Comercial', 5);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Sanitaria', 6);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Comercial', 7);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Comercial', 8);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Sanitaria', 9);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Comercial', 10);
INSERT INTO licenca (num_licenca, tipo, id_vendedor) VALUES (seq_licenca.NEXTVAL, 'Sanitaria', 8);

INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (1, DATE '2025-01-10', DATE '2027-01-10');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (2, DATE '2025-03-01', DATE '2026-03-01');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (3, DATE '2025-06-01', DATE '2027-06-01');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (4, DATE '2025-02-01', DATE '2027-02-01');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (5, DATE '2024-05-01', DATE '2026-05-01');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (6, DATE '2026-01-15', DATE '2027-01-15');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (7, DATE '2026-01-15', DATE '2028-01-15');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (8, DATE '2025-08-01', DATE '2027-08-01');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (9, DATE '2026-06-01', DATE '2026-12-31');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (10, DATE '2026-05-01', DATE '2026-11-30');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (11, DATE '2026-07-01', DATE '2026-12-31');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (12, DATE '2025-09-01', DATE '2027-09-01');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (13, DATE '2026-02-01', DATE '2027-02-01');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (14, DATE '2025-11-01', DATE '2026-11-01');
INSERT INTO data_validade_licenca (num_licenca, data_emissao, data_validade) VALUES (15, DATE '2026-01-10', DATE '2027-01-10');

-- ------------------------------------------------------------------
-- SECÇÃO: CATEGORIA E SUBCATEGORIA
-- O QUE FAZ POR COMPLETO:
-- Cadastra 5 categorias principais (Alimentos Frescos, Bebidas, Cereais,
-- Vestuario, Utilidades) e 9 subcategorias especializadas (Frutas, Peixe,
-- Refrigerantes, Arroz, Farinha, Calcado, Panelas, etc.).
-- ------------------------------------------------------------------
INSERT INTO categoria (categoria_id, tipo_categoria) VALUES (seq_categoria.NEXTVAL, 'Alimentos Frescos');
INSERT INTO categoria (categoria_id, tipo_categoria) VALUES (seq_categoria.NEXTVAL, 'Bebidas');
INSERT INTO categoria (categoria_id, tipo_categoria) VALUES (seq_categoria.NEXTVAL, 'Cereais e Graos');
INSERT INTO categoria (categoria_id, tipo_categoria) VALUES (seq_categoria.NEXTVAL, 'Vestuario');
INSERT INTO categoria (categoria_id, tipo_categoria) VALUES (seq_categoria.NEXTVAL, 'Utilidades Domesticas');

INSERT INTO subcategoria (subcategoria_id, tipo_subcategoria, categoria_id) VALUES (seq_subcategoria.NEXTVAL, 'Frutas', 1);
INSERT INTO subcategoria (subcategoria_id, tipo_subcategoria, categoria_id) VALUES (seq_subcategoria.NEXTVAL, 'Hortalicas', 1);
INSERT INTO subcategoria (subcategoria_id, tipo_subcategoria, categoria_id) VALUES (seq_subcategoria.NEXTVAL, 'Peixe', 1);
INSERT INTO subcategoria (subcategoria_id, tipo_subcategoria, categoria_id) VALUES (seq_subcategoria.NEXTVAL, 'Refrigerantes', 2);
INSERT INTO subcategoria (subcategoria_id, tipo_subcategoria, categoria_id) VALUES (seq_subcategoria.NEXTVAL, 'Sumos', 2);
INSERT INTO subcategoria (subcategoria_id, tipo_subcategoria, categoria_id) VALUES (seq_subcategoria.NEXTVAL, 'Arroz', 3);
INSERT INTO subcategoria (subcategoria_id, tipo_subcategoria, categoria_id) VALUES (seq_subcategoria.NEXTVAL, 'Farinha', 3);
INSERT INTO subcategoria (subcategoria_id, tipo_subcategoria, categoria_id) VALUES (seq_subcategoria.NEXTVAL, 'Calcado', 4);
INSERT INTO subcategoria (subcategoria_id, tipo_subcategoria, categoria_id) VALUES (seq_subcategoria.NEXTVAL, 'Panelas', 5);

-- ------------------------------------------------------------------
-- SECÇÃO: PRODUTO E DESCRICAO
-- O QUE FAZ POR COMPLETO:
-- Cadastra 15 produtos do mercado em PRODUTO (definindo prazos de validade ou
-- NULL para nao pereciveis) e as respetivas caracteristicas em DESCRICAO
-- (descricao, marca, origem e peso unitario).
-- ------------------------------------------------------------------
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, DATE '2026-10-15', 1);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, DATE '2026-10-14', 1);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, DATE '2027-01-01', 1);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, DATE '2027-03-01', 2);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, DATE '2026-12-20', 2);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, DATE '2027-08-01', 3);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, DATE '2027-05-01', 3);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, DATE '2027-06-01', 3);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, NULL, 4);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, NULL, 4);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, NULL, 4);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, NULL, 5);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, NULL, 5);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, DATE '2027-02-01', 1);
INSERT INTO produto (cod_produto, prazo_validade, categoria_id) VALUES (seq_produto.NEXTVAL, DATE '2027-09-01', 2);

INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (1, 'Banana 1kg', 'Mocambique - Manica', 'Agro Machava', 1.0);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (2, 'Tomate 1kg', 'Mocambique - Boane', 'Agro Machava', 1.0);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (3, 'Peixe seco 1kg', 'Mocambique - Inhambane', 'Pescas do Indico', 1.0);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (4, 'Coca-Cola 500ml', 'Mocambique - Maputo', 'Coca-Cola', 0.5);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (5, 'Sumo de laranja 1L', 'Africa do Sul', 'Ceres', 1.0);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (6, 'Arroz 5kg', 'India', 'Tilda', 5.0);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (7, 'Farinha de milho 2kg', 'Mocambique - Beira', 'Sol', 2.0);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (8, 'Feijao nhemba 1kg', 'Mocambique - Nampula', 'Local', 1.0);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (9, 'Capulana', 'Mocambique - Maputo', 'Textil Mocambique', 0.4);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (10, 'Camisete de algodao', 'China', 'Generico', 0.25);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (11, 'Chinelos', 'China', 'Havaianas', 0.3);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (12, 'Panela de aluminio', 'Africa do Sul', 'Prestige', 1.2);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (13, 'Balde de plastico', 'Mocambique - Matola', 'Plasmoc', 0.6);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (14, 'Oleo alimentar 1L', 'Africa do Sul', 'Excella', 0.92);
INSERT INTO descricao (cod_produto, descricao, local_fabrico, marca, peso) VALUES (15, 'Agua mineral 1.5L', 'Mocambique - Namaacha', 'Namaacha', 1.5);

-- ------------------------------------------------------------------
-- SECÇÃO: FORNECEDOR E CONTACTO
-- O QUE FAZ POR COMPLETO:
-- Regista 5 entidades fornecedoras parceiras e os seus respetivos contactos
-- telefonicos de 9 digitos na tabela CONTACTO.
-- ------------------------------------------------------------------
INSERT INTO fornecedor (nuit_id, nome) VALUES (400123456, 'Agro Machava Lda');
INSERT INTO fornecedor (nuit_id, nome) VALUES (400234567, 'Distribuidora Maputo SA');
INSERT INTO fornecedor (nuit_id, nome) VALUES (400345678, 'Pescas do Indico Lda');
INSERT INTO fornecedor (nuit_id, nome) VALUES (400456789, 'Textil Mocambique SA');
INSERT INTO fornecedor (nuit_id, nome) VALUES (400567890, 'Importadora Sul Lda');

INSERT INTO contacto (nuit_id, nr_telefone) VALUES (400123456, '841234567');
INSERT INTO contacto (nuit_id, nr_telefone) VALUES (400123456, '821234567');
INSERT INTO contacto (nuit_id, nr_telefone) VALUES (400234567, '842345678');
INSERT INTO contacto (nuit_id, nr_telefone) VALUES (400345678, '843456789');
INSERT INTO contacto (nuit_id, nr_telefone) VALUES (400456789, '844567890');
INSERT INTO contacto (nuit_id, nr_telefone) VALUES (400567890, '845678901');
INSERT INTO contacto (nuit_id, nr_telefone) VALUES (400567890, '825678901');

-- ------------------------------------------------------------------
-- SECÇÃO: FORNECEDOR_PRODUTO
-- O QUE FAZ POR COMPLETO:
-- Regista as compras comerciais efetuadas aos fornecedores com data, quantidade
-- e associacao do NUIT do fornecedor e codigo do produto.
-- ------------------------------------------------------------------
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400123456, 1, 200, DATE '2026-08-24');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400123456, 2, 150, DATE '2026-08-24');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400123456, 8, 100, DATE '2026-08-20');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400234567, 4, 300, DATE '2026-08-30');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400234567, 5, 120, DATE '2026-08-30');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400234567, 15, 250, DATE '2026-09-01');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400345678, 3, 80, DATE '2026-09-03');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400456789, 9, 100, DATE '2026-09-01');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400456789, 10, 150, DATE '2026-09-01');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400567890, 6, 200, DATE '2026-08-27');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400567890, 7, 120, DATE '2026-08-27');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400567890, 11, 100, DATE '2026-09-02');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400567890, 12, 60, DATE '2026-09-04');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400234567, 14, 90, DATE '2026-09-05');
INSERT INTO fornecedor_produto (fornecedor_produto_id, nuit_id, cod_produto, quantidade, data) VALUES (seq_fornecedor_produto.NEXTVAL, 400123456, 13, 70, DATE '2026-09-06');

-- ------------------------------------------------------------------
-- SECÇÃO: CERTIFICACAO
-- O QUE FAZ POR COMPLETO:
-- Cadastra as certificacoes de qualidade e seguranca alimentar emitidas pelo
-- Ministerio da Saude, INNOQ e Direccao de Agricultura para produtos e fornecedores.
-- ------------------------------------------------------------------
INSERT INTO certificacao (certificacao_id, entidade_emissora, validade, nuit_id, cod_produto) VALUES (seq_certificacao.NEXTVAL, 'Ministerio da Saude', DATE '2027-05-30', 400123456, NULL);
INSERT INTO certificacao (certificacao_id, entidade_emissora, validade, nuit_id, cod_produto) VALUES (seq_certificacao.NEXTVAL, 'INNOQ', DATE '2027-03-15', NULL, 4);
INSERT INTO certificacao (certificacao_id, entidade_emissora, validade, nuit_id, cod_produto) VALUES (seq_certificacao.NEXTVAL, 'Ministerio da Saude', DATE '2026-11-30', 400345678, NULL);
INSERT INTO certificacao (certificacao_id, entidade_emissora, validade, nuit_id, cod_produto) VALUES (seq_certificacao.NEXTVAL, 'INNOQ', DATE '2027-09-01', NULL, 6);
INSERT INTO certificacao (certificacao_id, entidade_emissora, validade, nuit_id, cod_produto) VALUES (seq_certificacao.NEXTVAL, 'INNOQ', DATE '2026-12-31', 400234567, 15);
INSERT INTO certificacao (certificacao_id, entidade_emissora, validade, nuit_id, cod_produto) VALUES (seq_certificacao.NEXTVAL, 'Direccao de Agricultura', DATE '2026-10-20', NULL, 2);

-- ------------------------------------------------------------------
-- SECÇÃO: MOVIMENTACAO_ESTOQUE, PERDAS E TRANSFERENCIA
-- O QUE FAZ POR COMPLETO:
-- Regista 28 movimentacoes fisicas de estoque: Entradas por compras distribuidas
-- pelas lojas, 2 registos de Perda (armazenados em PERDAS) e 3 registos de
-- Transferencia direta entre lojas (armazenados em TRANSFERENCIA).
-- ------------------------------------------------------------------
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-20', 3, 8, 50, 400123456);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-20', 6, 8, 50, 400123456);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-24', 1, 1, 200, 400123456);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-24', 1, 2, 75, 400123456);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-24', 8, 2, 75, 400123456);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-27', 3, 6, 100, 400567890);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-27', 6, 6, 100, 400567890);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-27', 3, 7, 60, 400567890);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-27', 6, 7, 60, 400567890);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-30', 2, 4, 150, 400234567);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-30', 10, 4, 150, 400234567);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-08-30', 2, 5, 120, 400234567);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-09-01', 2, 15, 125, 400234567);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-09-01', 10, 15, 125, 400234567);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-09-01', 4, 9, 50, 400456789);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-09-01', 5, 9, 50, 400456789);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-09-01', 4, 10, 75, 400456789);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-09-01', 5, 10, 75, 400456789);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-09-02', 4, 11, 100, 400567890);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-09-03', 8, 3, 80, 400345678);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-09-04', 9, 12, 60, 400567890);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-09-05', 1, 14, 90, 400234567);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Entrada', DATE '2026-09-06', 9, 13, 70, 400123456);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Perda', DATE '2026-09-18', 1, 2, 5, NULL);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Perda', DATE '2026-09-20', 1, 1, 8, NULL);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Transferencia', DATE '2026-09-22', 3, 6, 20, NULL);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Transferencia', DATE '2026-09-23', 2, 4, 10, NULL);
INSERT INTO movimentacao_estoque (estoque_id, tipo, data, loja_id, cod_produto, quantidade, nuit_id) VALUES (seq_movimentacao_estoque.NEXTVAL, 'Transferencia', DATE '2026-09-24', 4, 9, 15, NULL);

INSERT INTO perdas (estoque_id, quantidade) VALUES (24, 5);
INSERT INTO perdas (estoque_id, quantidade) VALUES (25, 8);

INSERT INTO transferencia (estoque_id, loja_origem_id, loja_destino_id, quantidade) VALUES (26, 3, 11, 20);
INSERT INTO transferencia (estoque_id, loja_origem_id, loja_destino_id, quantidade) VALUES (27, 2, 12, 10);
INSERT INTO transferencia (estoque_id, loja_origem_id, loja_destino_id, quantidade) VALUES (28, 4, 11, 15);

-- ------------------------------------------------------------------
-- SECÇÃO: TRANSACAO E PRODUTO_TRANSACAO (VENDAS)
-- O QUE FAZ POR COMPLETO:
-- Regista 12 transacoes de venda e as respetivas linhas de produto com
-- quantidade e preco unitario em PRODUTO_TRANSACAO.
-- ------------------------------------------------------------------
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-09-01', 1);
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-09-02', 2);
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-09-03', 3);
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-09-05', 4);
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-09-10', 1);
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-09-12', 8);
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-09-15', 9);
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-09-20', 10);
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-09-25', 5);
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-10-01', 6);
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-10-03', 2);
INSERT INTO transacao (id_transacao, data, id_vendedor) VALUES (seq_transacao.NEXTVAL, DATE '2026-10-05', 1);

INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 1, 1, 10, 60);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 1, 2, 5, 45);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 2, 4, 12, 50);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 2, 5, 6, 70);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 3, 6, 3, 450);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 3, 7, 4, 180);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 3, 8, 2, 120);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 4, 9, 5, 350);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 4, 10, 8, 300);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 4, 11, 6, 150);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 5, 1, 8, 60);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 5, 14, 3, 200);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 6, 3, 10, 250);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 6, 2, 4, 45);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 7, 12, 3, 400);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 7, 13, 5, 120);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 8, 15, 20, 35);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 8, 4, 10, 50);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 9, 10, 4, 300);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 9, 9, 2, 350);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 10, 6, 2, 450);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 10, 8, 5, 120);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 10, 7, 3, 180);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 11, 5, 10, 70);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 11, 15, 12, 35);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 12, 1, 6, 60);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 12, 2, 8, 45);
INSERT INTO produto_transacao (produto_transacao_id, id_transacao, cod_produto, quantidade, preco_unitario) VALUES (seq_produto_transacao.NEXTVAL, 12, 14, 2, 200);

-- ------------------------------------------------------------------
-- SECÇÃO: SINCRONIZACAO DE TOTAL E HISTORICO
-- O QUE FAZ POR COMPLETO:
-- Atualiza o valor_total de cada cabecalho em TRANSACAO com base nos subtotais
-- reais de PRODUTO_TRANSACAO e popula a tabela HISTORICO com as vendas de cada vendedor.
-- ------------------------------------------------------------------
UPDATE transacao t SET valor_total = (SELECT SUM(pt.quantidade * pt.preco_unitario) FROM produto_transacao pt WHERE pt.id_transacao = t.id_transacao);

INSERT INTO historico (id_vendedor, produto_transacao_id, quantidade, valor_unitario)
SELECT t.id_vendedor, pt.produto_transacao_id, pt.quantidade, pt.preco_unitario
FROM produto_transacao pt, transacao t
WHERE t.id_transacao = pt.id_transacao;

-- ------------------------------------------------------------------
-- SECÇÃO: TRANSACAO_LICENCA
-- O QUE FAZ POR COMPLETO:
-- Vincula as transacoes concluidas as respetivas licencas municipais validas
-- do vendedor no ato da venda para comprovacao de regularidade.
-- ------------------------------------------------------------------
INSERT INTO transacao_licenca (transacao_licenca_id, id_transacao, num_licenca) VALUES (seq_transacao_licenca.NEXTVAL, 1, 1);
INSERT INTO transacao_licenca (transacao_licenca_id, id_transacao, num_licenca) VALUES (seq_transacao_licenca.NEXTVAL, 1, 3);
INSERT INTO transacao_licenca (transacao_licenca_id, id_transacao, num_licenca) VALUES (seq_transacao_licenca.NEXTVAL, 2, 4);
INSERT INTO transacao_licenca (transacao_licenca_id, id_transacao, num_licenca) VALUES (seq_transacao_licenca.NEXTVAL, 3, 6);
INSERT INTO transacao_licenca (transacao_licenca_id, id_transacao, num_licenca) VALUES (seq_transacao_licenca.NEXTVAL, 3, 7);
INSERT INTO transacao_licenca (transacao_licenca_id, id_transacao, num_licenca) VALUES (seq_transacao_licenca.NEXTVAL, 4, 8);
INSERT INTO transacao_licenca (transacao_licenca_id, id_transacao, num_licenca) VALUES (seq_transacao_licenca.NEXTVAL, 6, 12);
INSERT INTO transacao_licenca (transacao_licenca_id, id_transacao, num_licenca) VALUES (seq_transacao_licenca.NEXTVAL, 7, 13);
INSERT INTO transacao_licenca (transacao_licenca_id, id_transacao, num_licenca) VALUES (seq_transacao_licenca.NEXTVAL, 8, 14);
INSERT INTO transacao_licenca (transacao_licenca_id, id_transacao, num_licenca) VALUES (seq_transacao_licenca.NEXTVAL, 12, 3);

-- ------------------------------------------------------------------
-- SECÇÃO: ROTA, HORARIO E PONTO_VENDA
-- O QUE FAZ POR COMPLETO:
-- Cadastra 4 rotas de ambulantes, 8 escalas de horario semanais e 8 pontos
-- fisicos de venda estrategicos de paragem dos vendedores ambulantes.
-- ------------------------------------------------------------------
INSERT INTO rota (rota_id, id_vendedor) VALUES (seq_rota.NEXTVAL, 8);
INSERT INTO rota (rota_id, id_vendedor) VALUES (seq_rota.NEXTVAL, 8);
INSERT INTO rota (rota_id, id_vendedor) VALUES (seq_rota.NEXTVAL, 9);
INSERT INTO rota (rota_id, id_vendedor) VALUES (seq_rota.NEXTVAL, 10);

INSERT INTO horario (rota_id, dia, inicio, fim) VALUES (1, 'Segunda', '06:00', '10:00');
INSERT INTO horario (rota_id, dia, inicio, fim) VALUES (1, 'Quarta', '06:00', '10:00');
INSERT INTO horario (rota_id, dia, inicio, fim) VALUES (2, 'Sexta', '14:00', '18:00');
INSERT INTO horario (rota_id, dia, inicio, fim) VALUES (2, 'Sabado', '14:00', '17:00');
INSERT INTO horario (rota_id, dia, inicio, fim) VALUES (3, 'Terca', '07:00', '12:00');
INSERT INTO horario (rota_id, dia, inicio, fim) VALUES (3, 'Quinta', '07:00', '12:00');
INSERT INTO horario (rota_id, dia, inicio, fim) VALUES (4, 'Sabado', '06:30', '11:30');
INSERT INTO horario (rota_id, dia, inicio, fim) VALUES (4, 'Domingo', '08:00', '12:00');

INSERT INTO ponto_venda (ponto_id, localizacao, rota_id) VALUES (seq_ponto_venda.NEXTVAL, 'Paragem do Jardim', 1);
INSERT INTO ponto_venda (ponto_id, localizacao, rota_id) VALUES (seq_ponto_venda.NEXTVAL, 'Escola Josina Machel', 1);
INSERT INTO ponto_venda (ponto_id, localizacao, rota_id) VALUES (seq_ponto_venda.NEXTVAL, 'Hospital Central', 2);
INSERT INTO ponto_venda (ponto_id, localizacao, rota_id) VALUES (seq_ponto_venda.NEXTVAL, 'Rotunda do Museu', 2);
INSERT INTO ponto_venda (ponto_id, localizacao, rota_id) VALUES (seq_ponto_venda.NEXTVAL, 'Mercado do Zimpeto', 3);
INSERT INTO ponto_venda (ponto_id, localizacao, rota_id) VALUES (seq_ponto_venda.NEXTVAL, 'Terminal de Chapas Zimpeto', 3);
INSERT INTO ponto_venda (ponto_id, localizacao, rota_id) VALUES (seq_ponto_venda.NEXTVAL, 'Praia da Costa do Sol', 4);
INSERT INTO ponto_venda (ponto_id, localizacao, rota_id) VALUES (seq_ponto_venda.NEXTVAL, 'Largo da Catembe', 4);

-- ------------------------------------------------------------------
-- SECÇÃO: INSPECAO, RESULTADO E EVENTUAIS
-- O QUE FAZ POR COMPLETO:
-- Cadastra 10 atos de fiscalizacao tecnica e sanitaria, com pareceres Conforme
-- ou Nao conforme e as respetivas ocorrencias descritivas em EVENTUAIS.
-- ------------------------------------------------------------------
INSERT INTO inspecao (inspecao_id, data, tipo) VALUES (seq_inspecao.NEXTVAL, DATE '2026-07-10', 'Sanitaria');
INSERT INTO inspecao (inspecao_id, data, tipo) VALUES (seq_inspecao.NEXTVAL, DATE '2026-07-10', 'Sanitaria');
INSERT INTO inspecao (inspecao_id, data, tipo) VALUES (seq_inspecao.NEXTVAL, DATE '2026-07-15', 'Conformidade');
INSERT INTO inspecao (inspecao_id, data, tipo) VALUES (seq_inspecao.NEXTVAL, DATE '2026-08-01', 'Sanitaria');
INSERT INTO inspecao (inspecao_id, data, tipo) VALUES (seq_inspecao.NEXTVAL, DATE '2026-08-01', 'Sanitaria');
INSERT INTO inspecao (inspecao_id, data, tipo) VALUES (seq_inspecao.NEXTVAL, DATE '2026-08-12', 'Conformidade');
INSERT INTO inspecao (inspecao_id, data, tipo) VALUES (seq_inspecao.NEXTVAL, DATE '2026-08-20', 'Sanitaria');
INSERT INTO inspecao (inspecao_id, data, tipo) VALUES (seq_inspecao.NEXTVAL, DATE '2026-09-05', 'Sanitaria');
INSERT INTO inspecao (inspecao_id, data, tipo) VALUES (seq_inspecao.NEXTVAL, DATE '2026-09-18', 'Conformidade');
INSERT INTO inspecao (inspecao_id, data, tipo) VALUES (seq_inspecao.NEXTVAL, DATE '2026-09-28', 'Sanitaria');

INSERT INTO resultado (inspecao_id, tipo) VALUES (1, 'Conforme');
INSERT INTO resultado (inspecao_id, tipo) VALUES (2, 'Nao conforme');
INSERT INTO resultado (inspecao_id, tipo) VALUES (3, 'Conforme');
INSERT INTO resultado (inspecao_id, tipo) VALUES (4, 'Nao conforme');
INSERT INTO resultado (inspecao_id, tipo) VALUES (5, 'Conforme');
INSERT INTO resultado (inspecao_id, tipo) VALUES (6, 'Conforme');
INSERT INTO resultado (inspecao_id, tipo) VALUES (7, 'Nao conforme');
INSERT INTO resultado (inspecao_id, tipo) VALUES (8, 'Conforme');
INSERT INTO resultado (inspecao_id, tipo) VALUES (9, 'Nao conforme');

INSERT INTO eventuais (inspecao_id, descricao) VALUES (2, 'Falta de higienizacao das bancadas');
INSERT INTO eventuais (inspecao_id, descricao) VALUES (4, 'Produto com sinais de deterioracao');
INSERT INTO eventuais (inspecao_id, descricao) VALUES (7, 'Armazenamento sem refrigeracao adequada');
INSERT INTO eventuais (inspecao_id, descricao) VALUES (9, 'Area ocupada acima do limite licenciado');

-- ------------------------------------------------------------------
-- SECÇÃO: PRODUTOS_VENDIDOS
-- O QUE FAZ POR COMPLETO:
-- Popula a tabela associativa PRODUTOS_VENDIDOS a partir das linhas de itens
-- registadas na tabela PRODUTO_TRANSACAO.
-- ------------------------------------------------------------------
INSERT INTO produtos_vendidos (id_transacao, cod_produto)
SELECT id_transacao, cod_produto FROM produto_transacao;

-- ------------------------------------------------------------------
-- SECÇÃO: ATRIBUICAO DE INSPECOES RECENTES (LOJA E PRODUTO)
-- O QUE FAZ POR COMPLETO:
-- Atualiza as lojas e produtos para apontarem para as suas fiscalizacoes
-- mais recentes (LOJA.inspecao_id e PRODUTO.inspecao_id), refletindo o estado
-- nas consultas administrativas.
-- ------------------------------------------------------------------
UPDATE loja SET inspecao_id = 1 WHERE loja_id = 1;
UPDATE loja SET inspecao_id = 2 WHERE loja_id = 2;
UPDATE loja SET inspecao_id = 3 WHERE loja_id = 3;
UPDATE loja SET inspecao_id = 6 WHERE loja_id = 4;
UPDATE loja SET inspecao_id = 9 WHERE loja_id = 5;
UPDATE loja SET inspecao_id = 10 WHERE loja_id = 6;
UPDATE loja SET inspecao_id = 8 WHERE loja_id = 7;
UPDATE loja SET inspecao_id = 7 WHERE loja_id = 8;

UPDATE produto SET inspecao_id = 8 WHERE cod_produto = 1;
UPDATE produto SET inspecao_id = 4 WHERE cod_produto = 2;
UPDATE produto SET inspecao_id = 5 WHERE cod_produto = 3;
UPDATE produto SET inspecao_id = 6 WHERE cod_produto = 9;

COMMIT;
PROMPT Dados inseridos.
SET ECHO ON

SELECT 'USERS' tabela, COUNT(*) n FROM users UNION ALL
SELECT 'LOJA', COUNT(*) FROM loja UNION ALL
SELECT 'VENDEDOR', COUNT(*) FROM vendedor UNION ALL
SELECT 'LICENCA', COUNT(*) FROM licenca UNION ALL
SELECT 'PRODUTO', COUNT(*) FROM produto UNION ALL
SELECT 'TRANSACAO', COUNT(*) FROM transacao UNION ALL
SELECT 'PRODUTO_TRANSACAO', COUNT(*) FROM produto_transacao UNION ALL
SELECT 'MOVIMENTACAO_ESTOQUE', COUNT(*) FROM movimentacao_estoque UNION ALL
SELECT 'HISTORICO', COUNT(*) FROM historico UNION ALL
SELECT 'PRODUTOS_VENDIDOS', COUNT(*) FROM produtos_vendidos;
