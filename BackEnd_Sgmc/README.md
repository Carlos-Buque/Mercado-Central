# BackEnd_Sgmc - Sistema de Gestao de Mercado Central

API REST em **Spring Boot** que liga o frontend (React) ao **Oracle 10g XE**.
Toda a logica de negocio (stock, licencas, validacoes) esta nas **procedures, triggers e views** do Oracle
(scripts 00 a 12). O backend so autentica, verifica permissoes e chama a base de dados.

```
React  ->  HTTP/JSON (/api/...)  ->  Spring Boot  ->  Oracle (procedures e views)
```

## 1. Antes de arrancar

1. Corre os scripts do Oracle **na ordem** (`executar_tudo.sql`). Sem eles as procedures e views nao existem.
2. Edita `src/main/resources/application.properties`:
   - `spring.datasource.url`: `localhost` se o Oracle esta na mesma maquina; o **IP da VM** se o Oracle esta na VM
     (a VM tem de deixar passar a porta 1521).
   - `spring.datasource.username` e `spring.datasource.password`: o utilizador Oracle onde correste os scripts.
3. **Nao partilhes (nem faças commit de) o application.properties com a password verdadeira.**

## 2. Arrancar

No IntelliJ: abre `BackEndSgmcApplication` e carrega em Run. Ou no terminal, na pasta do projecto:

```
./mvnw spring-boot:run
```

Testa (nao precisa de login):

```
curl http://localhost:3001/api/saude
```

Deve devolver `{"backend":"ok","baseDeDados":"ligada"}`. Se disser `ligada`, o Java fala com o Oracle.

Testa o login (guarda o cookie da sessao) e depois um pedido protegido:

```
curl -i -c cookies.txt -H "Content-Type: application/json" -d '{"nome":"admin","password":"Adm@2026"}' http://localhost:3001/api/auth/login
curl -b cookies.txt http://localhost:3001/api/lojas
```

Users de teste dos scripts: `admin` / `Adm@2026` (Adm) e `loja01` / `Loja01#26` ... `loja12` / `Loja12#26` (Loja).

## 3. Estrutura

```
src/main/java/mz/isctem/BackEnd_Sgmc/
  BackEndSgmcApplication.java   arranque
  config/       SecurityConfig         autenticacao por sessao, permissoes, CORS
  controller/   *Controller            endpoints /api/... (so recebem e devolvem JSON)
  service/      *Service, AcessoService  regras de acesso (Adm vs loja) e fluxo
  repository/   *Repository            SQL das views e chamadas as procedures
                ExecutorProcedimentos   chama {call procedure(...)} com parametros IN e OUT
  dto/          *Dtos                  corpo dos pedidos (com validacao)
  model/        records                linhas das views / dados devolvidos
  exception/    GlobalExceptionHandler traduz erros (incluindo ORA-20xxx) para HTTP
```

Fluxo de um pedido: `Controller -> Service -> Repository -> Oracle`.

## 4. Seguranca

- **Login** `POST /api/auth/login` valida na base de dados (`pr_login`) e cria uma **sessao** (cookie `JSESSIONID`).
- Duas permissoes: **ROLE_ADM** (ve e faz tudo) e **ROLE_LOJA** (so a sua loja).
- Sem login responde **401**; sem permissao responde **403**.
- Rotas so para o Adm estao no `SecurityConfig`; o resto da regra "so a minha loja" esta no `AcessoService`.
- Um user de loja nunca escolhe a loja: o backend usa a loja do login (se enviar outra, **403**).
- Nota: as passwords estao em texto simples na tabela USERS (como definido nos scripts). Em producao guardar com hash.

## 5. Endpoints

`A` = so Adm. Os outros servem Adm e Loja (a Loja so ve/mexe na sua).

| Metodo e caminho | O que faz |
|---|---|
| `GET /api/saude` | (publico) testa backend e Oracle |
| `POST /api/auth/login` | login `{nome, password}` -> `{userId, nome, tipo, lojaId}` |
| `POST /api/auth/logout` | termina a sessao |
| `GET /api/auth/me` | quem esta autenticado |
| `PUT /api/auth/password` | muda a propria password `{passwordAntiga, passwordNova}` |
| `GET /api/lojas` | Adm: todas; Loja: a sua |
| `GET /api/lojas/verificadas` | **A** lojas verificadas |
| `POST /api/lojas` | **A** cria loja + user `{nome, password, localizacao, area}` |
| `DELETE /api/lojas/{id}` | **A** apaga loja e user |
| `POST /api/lojas/{id}/inspecoes` | **A** regista inspeccao `{tipo, resultado, descricao}` |
| `GET /api/vendedores` | lista |
| `POST /api/vendedores` | regista vendedor (ver `VendedorDtos`) |
| `DELETE /api/vendedores/{id}` | apaga vendedor |
| `PUT /api/vendedores/{id}/loja` | **A** transfere `{novaLojaId}` |
| `GET /api/licencas` | licencas e estado |
| `POST /api/vendedores/{id}/licencas` | regista licenca `{tipo, emissao, validade}` |
| `PUT /api/licencas/{num}/renovar` | renova `{novaValidade}` |
| `GET /api/produtos` | produtos com stock |
| `GET /api/produtos/alertas` | expirados / a expirar / stock baixo |
| `POST /api/produtos` | regista produto |
| `DELETE /api/produtos/{cod}` | apaga produto |
| `GET /api/categorias`, `GET /api/subcategorias` | listas |
| `POST /api/categorias`, `POST /api/categorias/{id}/subcategorias` | **A** regista |
| `GET /api/fornecedores` | lista |
| `POST /api/fornecedores`, `POST /api/fornecedores/{nuit}/contactos`, `DELETE /api/fornecedores/{nuit}`, `POST /api/certificacoes` | **A** |
| `POST /api/compras-fornecedor` | entrada de stock `{nuitId, codProduto, quantidade, lojaId}` |
| `GET /api/vendas` | 200 vendas mais recentes |
| `GET /api/vendas/{id}` | detalhe da venda (recibo) |
| `POST /api/vendas` | inicia venda -> `{idTransacao}` |
| `POST /api/vendas/{id}/itens` | adiciona item `{codProduto, quantidade, precoUnitario}` |
| `DELETE /api/vendas/{id}/itens/{cod}` | remove item |
| `DELETE /api/vendas/{id}` | cancela venda (so as de hoje) |
| `POST /api/estoque/perdas` | regista perda |
| `POST /api/estoque/transferencias` | transfere estoque entre lojas |
| `GET /api/rotas`, `GET /api/rotas/pontos` | rotas dos ambulantes |
| `POST /api/rotas`, `POST /api/rotas/{id}/horarios`, `POST /api/rotas/{id}/pontos` | cria |
| `DELETE /api/rotas/{id}`, `DELETE /api/rotas/pontos/{id}` | apaga |
| `GET /api/relatorios/vendas-diarias` | vendas por dia e loja |
| `GET /api/relatorios/top-produtos` | **A** produtos mais vendidos |

### Erros

Todas as respostas de erro tem o formato `{"status": 409, "erro": "mensagem"}`.
Os erros das procedures (`RAISE_APPLICATION_ERROR`) viram:

| Codigo Oracle | HTTP | Significado |
|---|---|---|
| 20001, 20006 | 400 | dados invalidos |
| 20002, 20003, 20004, 20008, 20013 | 404 | nao existe |
| 20005, 20010, 20012 | 409 | stock insuficiente, duplicado, operacao nao permitida |
| 20007, 20009, 20011, 20014 | 422 | regra de negocio (produto expirado, sem licenca, ...) |

## 6. Ligar o React

A forma mais simples e usar o **proxy do Vite** (`vite.config.js`): o browser fala so com o Vite e o cookie funciona sem CORS.

```js
export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: { proxy: { '/api': 'http://localhost:3001' } },   // IP da maquina onde corre o backend
})
```

Exemplo de login no React:

```js
const resposta = await fetch('/api/auth/login', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ nome, password }),
})
if (!resposta.ok) { const erro = await resposta.json(); /* erro.erro tem a mensagem */ }
const utilizador = await resposta.json()   // { userId, nome, tipo: "Adm" | "Loja", lojaId }
```

Sem proxy (chamando `http://localhost:3001` directamente) usa `credentials: 'include'` em todos os `fetch`
e confirma que a origem do React esta em `sgmc.cors.origens`.

## 7. Problemas comuns

| Sintoma | Causa provavel |
|---|---|
| `ojdbc6 ... could not be resolved` | O Maven nao encontrou o driver. Descarrega o `ojdbc6.jar` (11.2.0.4) no site da Oracle e instala-o: `./mvnw install:install-file -Dfile=ojdbc6.jar -DgroupId=com.oracle -DartifactId=ojdbc6 -Dversion=11.2.0.4 -Dpackaging=jar` e no `pom.xml` troca o groupId para `com.oracle` |
| `/api/saude` diz "sem resposta" ou da erro 500 | Url/utilizador/password errados, VM desligada, firewall da VM a bloquear a porta 1521 |
| `ORA-12505` / `ORA-12514` | O SID/servico esta errado (no XE e `XE`) |
| `PLS-00201` / `ORA-06550` ao chamar uma procedure | Os scripts 05, 09, 10 ou 11 nao foram executados (ou tiveram erros de compilacao) |
| Login da sempre 401 | Nome/password errados, ou a tabela USERS esta vazia (corre o script 02) |
| `Port 3001 was already in use` | Muda `server.port` no `application.properties` |
