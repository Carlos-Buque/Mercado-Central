import { httpGet, httpPost, httpDelete } from "./clienteHttp";

/** Regista um novo cliente no backend. */
export async function pr_registar_cliente({ nome, nuit, telefone, email, endereco }) {
  const r = await httpPost("/clientes", {
    nome: nome?.trim(),
    nuit: nuit?.trim() || null,
    telefone: telefone?.trim() || null,
    email: email?.trim() || null,
    endereco: endereco?.trim() || null,
  });
  return r?.clienteId ?? r?.cliente_id ?? r;
}

/** Lista todos os clientes registados. */
export async function lista_clientes() {
  const res = await httpGet("/clientes");
  return Array.isArray(res) ? res : [];
}

/** Obtem os dados de um cliente pelo seu ID. */
export async function obter_cliente(clienteId) {
  return httpGet(`/clientes/${clienteId}`);
}

/** Remove um cliente pelo seu ID. */
export async function pr_apagar_cliente({ cliente_id }) {
  return httpDelete(`/clientes/${cliente_id}`);
}
