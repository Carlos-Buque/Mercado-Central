# Sistema de Gestão do Mercado Central

**ISCTEM · Base de Dados I · Grupo 5**

## Português

### Essência do trabalho

O Mercado Central reúne lojas e vendedores com diferentes formas de operação. Este projeto modela e implementa um sistema para acompanhar o funcionamento do mercado: quem vende, onde trabalha, que produtos comercializa, como o stock circula e se as lojas e os produtos cumprem os requisitos de inspeção e certificação.

A aplicação tem dois perfis. O **Administrador** acompanha a conformidade do mercado e gere lojas, inspeções, produtos, fornecedores, certificações e rotas. O perfil **Loja** gere as operações da sua própria loja: vendedores e licenças, produtos, stock, fornecedores, vendas e fecho diário. As regras de negócio e a integridade dos dados são implementadas sobretudo na base de dados Oracle, com tabelas, vistas, funções, procedures e triggers.

Em resumo, o fluxo técnico é:

```text
Utilizador → React/Vite → API REST Spring Boot → Oracle (SQL e PL/SQL)
```

### Enunciado

O enunciado propõe um sistema que regista vendedores fixos, temporários e ambulantes; licenças obrigatórias; lojas e rotas de venda; produtos e categorias; fornecedores; movimentos de stock; transações de venda; inspeções e certificações. Pede também a implementação das tabelas Oracle, dados de demonstração e consultas úteis para o funcionamento quotidiano do mercado.

![Enunciado do trabalho: Sistema de Gestão do Mercado Central](Enunciado.jpg)

### Modelo de dados

O diagrama abaixo apresenta o modelo relacional normalizado e as relações entre as principais entidades do sistema. Abra o ficheiro no [diagrams.net](https://app.diagrams.net/) para explorar ou editar o diagrama.

[Abrir ou descarregar o diagrama Draw.io](Base%20de%20dados%201%20G5%20-%20Normalizado.drawio)

### Como executar e usar a aplicação

#### 1. Preparar a base de dados

É necessário ter uma instância Oracle acessível e o SQL*Plus instalado. A partir da pasta dos scripts, execute:

```bash
cd Scripts_Sql_Mercado_central
sqlplus utilizador/password @executar_tudo01.sql
```

O script mestre executa os scripts de criação, carga de dados, vistas, funções, procedures, triggers e simulações pela ordem necessária. **Atenção:** começa por executar `00_eliminar_mercado_central00.sql`, que remove os objetos do projeto existentes no esquema Oracle antes de os criar novamente.

#### 2. Configurar e iniciar a API

Configure as credenciais e o endereço da base de dados Oracle nas propriedades da aplicação do backend. Consulte o [README do backend](BackEnd_Sgmc/README.md) para os requisitos do Oracle, configuração, detalhes de autenticação e endpoints.

Na pasta `BackEnd_Sgmc`, inicie a API:

```bash
./mvnw spring-boot:run
```

A API usa a porta `3001` por omissão. Pode verificar a ligação ao backend e à base de dados em `http://localhost:3001/api/saude`.

#### 3. Iniciar a interface

Numa segunda janela de terminal:

```bash
cd Front_back/sgms_2
npm install
npm run dev
```

Abra o endereço apresentado pelo Vite (normalmente `http://localhost:5173`). O Vite encaminha os pedidos `/api` para o backend em `http://localhost:3001`.

#### 4. Entrar e trabalhar

Use uma das contas de demonstração carregadas pelos scripts SQL:

| Perfil | Utilizador | Palavra-passe |
|---|---|---|
| Administrador | `admin` | `Adm@2026` |
| Loja | `loja01` | `Loja01#26` |

O administrador trabalha no painel de gestão e conformidade. A conta de loja acede às operações da sua loja; os dados e as permissões são limitados à loja associada à conta. Existem também contas `loja02` a `loja12`, com palavras-passe no formato `LojaNN#26` (por exemplo, `loja02` / `Loja02#26`).

#### Componentes do repositório

- [`Scripts_Sql_Mercado_central/`](Scripts_Sql_Mercado_central/): modelo, dados de demonstração, lógica PL/SQL, relatórios e simulações.
- [`BackEnd_Sgmc/`](BackEnd_Sgmc/): API REST em Spring Boot, autenticação e ligação ao Oracle.
- [`Front_back/sgms_2/`](Front_back/sgms_2/): interface web React com Vite.
- [`Base de dados 1 G5 - Normalizado.drawio`](Base%20de%20dados%201%20G5%20-%20Normalizado.drawio): diagrama do modelo relacional.

---

## English

### Project in brief

Mercado Central brings together shops and vendors with different ways of operating. This project models and implements a system to track how the market works: who sells, where they work, which products they sell, how stock moves, and whether shops and products meet inspection and certification requirements.

The application has two roles. The **Administrator** oversees market compliance and manages shops, inspections, products, suppliers, certifications, and routes. The **Shop** role manages its own operations: vendors and licences, products, stock, suppliers, sales, and daily closing. Business rules and data integrity are implemented mainly in the Oracle database through tables, views, functions, procedures, and triggers.

In short, the technical flow is:

```text
User → React/Vite → Spring Boot REST API → Oracle (SQL and PL/SQL)
```

### Assignment brief

The assignment calls for a system that records fixed, temporary, and ambulant vendors; required licences; shops and selling routes; products and categories; suppliers; stock movements; sales transactions; inspections; and certifications. It also asks for Oracle tables, sample data, and useful queries for the market's day-to-day operations.

![Assignment brief: Mercado Central Management System](Enunciado.jpg)

### Data model

The diagram below shows the normalized relational model and the relationships between the system's main entities. Open the file in [diagrams.net](https://app.diagrams.net/) to explore or edit it.

[Open or download the Draw.io diagram](Base%20de%20dados%201%20G5%20-%20Normalizado.drawio)

### Run and use the application

#### 1. Set up the database

You need an accessible Oracle instance and SQL*Plus. From the scripts directory, run:

```bash
cd Scripts_Sql_Mercado_central
sqlplus username/password @executar_tudo01.sql
```

The master script runs the schema creation, sample data, views, functions, procedures, triggers, and simulations in dependency order. **Warning:** it starts with `00_eliminar_mercado_central00.sql`, which removes existing project objects from the Oracle schema before recreating them.

#### 2. Configure and start the API

Set the Oracle database address and credentials in the backend application properties. See the [backend README](BackEnd_Sgmc/README.md) for Oracle requirements, configuration, authentication details, and endpoints.

From `BackEnd_Sgmc`, start the API:

```bash
./mvnw spring-boot:run
```

The API uses port `3001` by default. Check the backend and database connection at `http://localhost:3001/api/saude`.

#### 3. Start the web interface

In a second terminal window:

```bash
cd Front_back/sgms_2
npm install
npm run dev
```

Open the address printed by Vite (usually `http://localhost:5173`). Vite forwards `/api` requests to the backend at `http://localhost:3001`.

#### 4. Sign in and use the app

Use one of the demo accounts loaded by the SQL scripts:

| Role | Username | Password |
|---|---|---|
| Administrator | `admin` | `Adm@2026` |
| Shop | `loja01` | `Loja01#26` |

The administrator uses the management and compliance dashboard. A shop account can access its own shop's operations; its data and permissions are restricted to the shop linked to that account. Accounts `loja02` through `loja12` are also available, with passwords in the format `LojaNN#26` (for example, `loja02` / `Loja02#26`).

#### Repository components

- [`Scripts_Sql_Mercado_central/`](Scripts_Sql_Mercado_central/): schema, sample data, PL/SQL logic, reports, and simulations.
- [`BackEnd_Sgmc/`](BackEnd_Sgmc/): Spring Boot REST API, authentication, and Oracle connection.
- [`Front_back/sgms_2/`](Front_back/sgms_2/): React web interface powered by Vite.
- [`Base de dados 1 G5 - Normalizado.drawio`](Base%20de%20dados%201%20G5%20-%20Normalizado.drawio): relational model diagram.
