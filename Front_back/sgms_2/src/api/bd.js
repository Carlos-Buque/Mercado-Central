// "Base de dados" em memória (guardada no localStorage) que imita o Oracle.
// Cada chamada a executar() trabalha numa cópia e só confirma se não houver erro
// (equivale ao SAVEPOINT + ROLLBACK das procedures).
import { criarSeed } from "./seed";
import { hoje } from "../utils/datas";

const CHAVE = "sgms-bd-v2";

export class ErroBD extends Error {
  constructor(codigo, mensagem) {
    super(mensagem);
    this.name = "ErroBD";
    this.codigo = codigo;
  }
}
export const erro = (codigo, mensagem) => {
  throw new ErroBD(codigo, mensagem);
};

function carregar() {
  try {
    const t = localStorage.getItem(CHAVE);
    if (t) return JSON.parse(t);
  } catch {
    /* sem armazenamento */
  }
  return criarSeed();
}

let estado = carregar();

function guardar() {
  try {
    localStorage.setItem(CHAVE, JSON.stringify(estado));
  } catch {
    /* sem armazenamento */
  }
}

export const lerBD = () => estado;

export function executar(fn) {
  const copia = structuredClone(estado);
  const resultado = fn(copia);
  estado = copia;
  guardar();
  return resultado;
}

export function reporBD() {
  estado = criarSeed();
  guardar();
}

export const proximo = (tabela, coluna) => tabela.reduce((m, l) => Math.max(m, l[coluna]), 0) + 1;
export const soma = (lista, f) => lista.reduce((s, x) => s + f(x), 0);

// ---------- funcoes PL/SQL (04_funcoes) ----------
export const fnLojaExiste = (db, id) => db.loja.some((l) => l.loja_id === id);
export const fnVendedorExiste = (db, id) => db.vendedor.some((v) => v.id_vendedor === id);
export const fnProdutoExiste = (db, cod) => db.produto.some((p) => p.cod_produto === cod);
export const fnFornecedorExiste = (db, nuit) => db.fornecedor.some((f) => f.nuit_id === nuit);

export function fnLicencasValidas(db, idVendedor) {
  const h = hoje();
  return db.licenca.filter((l) => {
    if (l.id_vendedor !== idVendedor) return false;
    const d = db.data_validade_licenca.find((x) => x.num_licenca === l.num_licenca);
    return d && d.data_emissao <= h && d.data_validade >= h;
  }).length;
}

// stock = entradas (fornecedores) - vendas - perdas
export function detalheStock(db, cod) {
  const entradas = soma(db.fornecedor_produto.filter((f) => f.cod_produto === cod), (f) => f.quantidade);
  const vendas = soma(db.produto_transacao.filter((p) => p.cod_produto === cod), (p) => p.quantidade);
  const prod = db.produto.find((p) => p.cod_produto === cod);
  const perdas = prod?.estoque_id ? soma(db.perdas.filter((p) => p.estoque_id === prod.estoque_id), (p) => p.quantidade ?? 0) : 0;
  return { entradas, vendas, perdas, stock: entradas - vendas - perdas };
}
export const fnStockProduto = (db, cod) => detalheStock(db, cod).stock;

// Stock de uma loja = entradas + transferencias recebidas - transferencias enviadas - perdas - vendas dos seus vendedores
export function detalheSaldo(db, loja_id, cod) {
  const m = db.movimentacao_estoque.filter((x) => x.cod_produto === cod);
  const entradas = soma(m.filter((x) => x.tipo === "Entrada" && x.loja_id === loja_id), (x) => x.quantidade);
  const perdas = soma(m.filter((x) => x.tipo === "Perda" && x.loja_id === loja_id), (x) => x.quantidade);
  const enviadas = soma(m.filter((x) => x.tipo === "Transferencia" && x.loja_id === loja_id), (x) => x.quantidade);
  const recebidas = soma(m.filter((x) => x.tipo === "Transferencia" && db.transferencia.some((t) => t.estoque_id === x.estoque_id && t.loja_destino_id === loja_id)), (x) => x.quantidade);
  const meus = db.vendedor.filter((v) => v.loja_id === loja_id).map((v) => v.id_vendedor);
  const vendas = soma(
    db.produto_transacao.filter((p) => p.cod_produto === cod && meus.includes(db.transacao.find((t) => t.id_transacao === p.id_transacao)?.id_vendedor)),
    (p) => p.quantidade,
  );
  return { entradas, recebidas, enviadas, perdas, vendas, saldo: entradas + recebidas - enviadas - perdas - vendas };
}
