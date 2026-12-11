// Consultas aos endpoints do Spring Boot (/api/...)
// Cada funcao devolve dados normalizados (compativel com camelCase e snake_case).
import { httpGet } from "./clienteHttp";
import { hoje, diasEntre } from "../utils/datas";

// ---------- LOJAS (administrador) ----------
export async function vw_lojas_admin() {
  const lojas = await httpGet("/lojas");
  return Array.isArray(lojas) ? lojas : [];
}

export async function vw_lojas_verificadas() {
  const lojas = await httpGet("/lojas/verificadas");
  return Array.isArray(lojas) ? lojas : [];
}

export async function lista_areas_livres() {
  const areas = await httpGet("/lojas/areas-livres");
  return Array.isArray(areas) ? areas : [];
}

export async function lista_lojas() {
  const lojas = await httpGet("/lojas");
  return (Array.isArray(lojas) ? lojas : []).map((l) => ({
    loja_id: l.loja_id ?? l.lojaId,
    localizacao: l.localizacao,
  }));
}

// ---------- VENDEDORES E LICENCAS ----------
export async function vw_vendedores(loja_id = null) {
  const params = loja_id != null ? { lojaId: loja_id } : {};
  const vendedores = await httpGet("/vendedores", params);
  return Array.isArray(vendedores) ? vendedores : [];
}

export async function vw_licencas_estado() {
  const licencas = await httpGet("/licencas");
  return Array.isArray(licencas) ? licencas : [];
}

// Ficha completa de cada vendedor de uma loja (ecra "Vendedores" da loja)
export async function vendedores_da_loja(loja_id) {
  const params = loja_id != null ? { lojaId: loja_id } : {};
  const res = await httpGet("/vendedores/detalhes", params);
  return Array.isArray(res) ? res : [];
}

// ---------- PRODUTOS ----------
export async function vw_stock_produto() {
  const prods = await httpGet("/produtos");
  return Array.isArray(prods) ? prods : [];
}

export async function vw_produtos_alerta() {
  const alertas = await httpGet("/produtos/alertas");
  return Array.isArray(alertas) ? alertas : [];
}

export async function vw_produtos_inspeccao() {
  const prods = await httpGet("/produtos/inspecoes");
  return Array.isArray(prods) ? prods : [];
}

export async function vw_estoque_loja(loja_id, todos = false) {
  const res = await httpGet("/estoque/loja", { lojaId: loja_id, todos });
  return Array.isArray(res) ? res : [];
}

export async function vw_movimentos_loja(loja_id) {
  const res = await httpGet("/estoque/movimentos", { lojaId: loja_id });
  return Array.isArray(res) ? res : [];
}

// ---------- CATEGORIAS E FORNECEDORES ----------
export async function lista_categorias() {
  const [cats, subs] = await Promise.all([
    httpGet("/categorias"),
    httpGet("/subcategorias").catch(() => []),
  ]);
  const categorias = Array.isArray(cats) ? cats : [];
  const subcategorias = Array.isArray(subs) ? subs : [];

  return categorias.map((c) => ({
    ...c,
    categoria_id: c.categoria_id ?? c.categoriaId,
    tipo_categoria: c.tipo_categoria ?? c.tipoCategoria,
    subcategorias: subcategorias.filter(
      (s) => (s.categoria_id ?? s.categoriaId) === (c.categoria_id ?? c.categoriaId)
    ),
  }));
}

export async function lista_fornecedores() {
  const fornecedores = await httpGet("/fornecedores");
  return Array.isArray(fornecedores) ? fornecedores : [];
}

export async function lista_certificacoes() {
  const certificacoes = await httpGet("/certificacoes");
  return Array.isArray(certificacoes) ? certificacoes : [];
}

// ---------- VENDAS ----------
export async function vw_transacao_total(loja_id = null) {
  const params = loja_id != null ? { lojaId: loja_id } : {};
  const vendas = await httpGet("/vendas", params);
  return Array.isArray(vendas) ? vendas : [];
}

export async function vw_venda_detalhe(id_transacao) {
  const venda = await httpGet(`/vendas/${id_transacao}`);
  return venda?.itens ? venda.itens : [];
}

export async function vw_vendas_diarias(loja_id = null) {
  const params = loja_id != null ? { lojaId: loja_id } : {};
  const diarias = await httpGet("/relatorios/vendas-diarias", params);
  return Array.isArray(diarias) ? diarias : [];
}

// ---------- ROTAS DOS AMBULANTES ----------
export async function vw_rotas_ambulantes() {
  const rotas = await httpGet("/rotas");
  return Array.isArray(rotas) ? rotas : [];
}

export async function vw_pontos_venda() {
  const pontos = await httpGet("/rotas/pontos");
  return Array.isArray(pontos) ? pontos : [];
}

// ---------- RELATORIOS ----------
export async function rel_fecho_dia(diaPedido, loja_id) {
  const res = await httpGet("/relatorios/fecho-dia", { dia: diaPedido, lojaId: loja_id });
  return (
    res || {
      dia: diaPedido,
      n_vendas: 0,
      total: 0,
      itens: [],
      mais_vendido: null,
    }
  );
}

export async function rel_recibo(id_transacao) {
  const detalhe = await httpGet(`/vendas/${id_transacao}`);
  const venda = detalhe?.venda ?? {};
  return {
    id_transacao: venda.id_transacao ?? id_transacao,
    data: venda.data,
    loja_id: venda.loja_id,
    vendedor: venda.vendedor ?? "-",
    total: venda.valor_total ?? 0,
    itens: detalhe?.itens ?? [],
  };
}

export const diasParaExpirar = (validade) => diasEntre(validade, hoje());
