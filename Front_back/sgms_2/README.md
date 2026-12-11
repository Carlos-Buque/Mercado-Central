# Mercado Central — Frontend (ISCTEM · Base de Dados I · Grupo 5)

React + Vite + Tailwind. Dois painéis, escolhidos pelo `tipo_user` devolvido por `pr_login`:

- **Adm** → `/admin`: só fiscaliza. Lojas e utilizadores (registar / editar / apagar / inspeccionar), regularidade
  (inspecção, licenças dos vendedores, inspecção dos produtos), categorias do mercado e rotas (consulta, por segurança).
  Não vê vendas, transacções nem recibos, nem stock.
- **Loja** → `/loja`: tudo o que é da loja, filtrado pela `loja_id` do utilizador — vendedores (vários, despedir),
  licenças e rotas, produtos e stock, fornecedores e certificações, movimentação de estoque (compra, perda,
  transferência, com produto e quantidade) e vendas (iniciar → adicionar itens → recibo, fecho do dia).

## Correr

    npm install
    node node_modules/vite/bin/vite.js

Contas dos dados de exemplo (`inserir_dados_mercado_central.sql`): `admin / Adm@2026`, `loja01 / Loja01#26` … `loja12`.

## Estrutura

    src/api/            camada de dados (único sítio a mudar para ligar ao Oracle)
      procedimentos.js  pr_* — mesmos nomes, parâmetros, validações e códigos -20001..-20014 dos scripts 05, 09 e triggers 06/11
      vistas.js         vw_* (03_views.sql) + consultas extra + relatórios (fecho do dia, recibo)
      bd.js, seed.js    "base de dados" em memória (localStorage) com os dados de exemplo
    src/paginas/        Login, PainelAdmin, PainelLoja
    src/admin/          páginas do administrador
    src/loja/           páginas da loja
    src/componentes/    Tabela, Formulario, Modal, Selo, ...
    sql_extra.sql       alterações ao modelo que o frontend assume (vários vendedores por loja, movimentos com produto e quantidade, stock por loja)

## Ligar ao Oracle

O browser não fala com o Oracle: é preciso um pequeno servidor (ex.: Node + `oracledb`) que exponha cada
`pr_*` / `vw_*` por HTTP. Depois, em `src/api/`, cada função passa a fazer `fetch` ao servidor com os mesmos
parâmetros; as páginas não mudam. O servidor deve validar o `loja_id` pela sessão (nunca confiar no que o browser envia).
