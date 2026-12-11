// Procedures e operacoes de escrita via HTTP para o Spring Boot (/api/...)
import { httpPost, httpPut, httpDelete } from "./clienteHttp";

// ---------------------------------------------------------------------
// 1. LOGIN E CONTAS
// ---------------------------------------------------------------------
export async function pr_login({ nome, password }) {
  const u = await httpPost("/auth/login", {
    nome: nome?.trim(),
    password,
  });
  return {
    user_id: u?.userId ?? u?.user_id,
    userId: u?.userId ?? u?.user_id,
    nome: u?.nome,
    tipo: u?.tipo,
    loja_id: u?.lojaId ?? u?.loja_id,
    lojaId: u?.lojaId ?? u?.loja_id,
  };
}

export async function pr_logout() {
  await httpPost("/auth/logout").catch(() => {});
}

export async function pr_mudar_password({ password_antiga, password_nova }) {
  await httpPut("/auth/password", {
    passwordAntiga: password_antiga,
    passwordNova: password_nova,
  });
}

// Editar o utilizador de uma loja (Admin)
export async function editar_user({ user_id, nome, password }) {
  await httpPut(`/lojas/users/${user_id}`, {
    nome: nome?.trim(),
    password: password || undefined,
  });
}

// ---------------------------------------------------------------------
// 2. LOJAS
// ---------------------------------------------------------------------
export async function pr_registar_loja({ nome, password, localizacao, area }) {
  const r = await httpPost("/lojas", {
    nome: nome?.trim(),
    password,
    localizacao,
    area: area ? Number(area) : null,
  });
  return r?.lojaId ?? r?.loja_id ?? r;
}

export async function pr_apagar_loja({ loja_id }) {
  await httpDelete(`/lojas/${loja_id}`);
}

export async function pr_registar_inspecao_loja({ loja_id, tipo, resultado, descricao }) {
  const r = await httpPost(`/lojas/${loja_id}/inspecoes`, {
    tipo,
    resultado,
    descricao: descricao?.trim() || null,
  });
  return r?.inspecaoId ?? r?.inspecao_id ?? r;
}

// ---------------------------------------------------------------------
// 3. VENDEDORES E LICENCAS
// ---------------------------------------------------------------------
export async function pr_registar_vendedor(pedido) {
  const corpo = {
    lojaId: pedido.loja_id ? Number(pedido.loja_id) : null,
    tipoVendedor: pedido.tipo_vendedor,
    nome: pedido.nome?.trim(),
    nuit: pedido.nuit?.trim(),
    dataNascimento: pedido.data_nascimento,
    bairro: pedido.bairro?.trim(),
    nrCasa: pedido.nr_casa?.trim(),
    nrAlvara: pedido.nr_alvara?.trim(),
    alvaraEmissao: pedido.alvara_emissao,
    alvaraValidade: pedido.alvara_validade,
    dataInicio: pedido.data_inicio,
    dataFim: pedido.data_fim,
  };
  const r = await httpPost("/vendedores", corpo);
  return r?.idVendedor ?? r?.id_vendedor ?? r;
}

export async function pr_apagar_vendedor({ id_vendedor }) {
  await httpDelete(`/vendedores/${id_vendedor}`);
}

export async function pr_transferir_vendedor({ id_vendedor, nova_loja_id }) {
  await httpPut(`/vendedores/${id_vendedor}/loja`, {
    novaLojaId: Number(nova_loja_id),
  });
}

export async function pr_registar_licenca({ id_vendedor, tipo, emissao, validade }) {
  const r = await httpPost(`/vendedores/${id_vendedor}/licencas`, {
    tipo,
    emissao,
    validade,
  });
  return r?.numLicenca ?? r?.num_licenca ?? r;
}

export async function pr_renovar_licenca({ num_licenca, nova_validade }) {
  await httpPut(`/licencas/${num_licenca}/renovar`, {
    novaValidade: nova_validade,
  });
}

// ---------------------------------------------------------------------
// 4. PRODUTOS E CATEGORIAS
// ---------------------------------------------------------------------
export async function pr_registar_produto({
  descricao,
  local_fabrico,
  marca,
  peso,
  categoria_id,
  prazo_validade,
}) {
  const r = await httpPost("/produtos", {
    descricao: descricao?.trim(),
    localFabrico: local_fabrico?.trim(),
    marca: marca?.trim(),
    peso: peso ? Number(peso) : null,
    categoriaId: Number(categoria_id),
    prazoValidade: prazo_validade || null,
  });
  return r?.codProduto ?? r?.cod_produto ?? r;
}

export async function pr_apagar_produto({ cod_produto }) {
  await httpDelete(`/produtos/${cod_produto}`);
}

export async function pr_registar_categoria({ tipo_categoria }) {
  const r = await httpPost("/categorias", {
    tipoCategoria: tipo_categoria?.trim(),
  });
  return r?.categoriaId ?? r?.categoria_id ?? r;
}

export async function pr_registar_subcategoria({ tipo_subcategoria, categoria_id }) {
  const r = await httpPost(`/categorias/${categoria_id}/subcategorias`, {
    tipoSubcategoria: tipo_subcategoria?.trim(),
  });
  return r?.subcategoriaId ?? r?.subcategoria_id ?? r;
}

// ---------------------------------------------------------------------
// 5. FORNECEDORES, CERTIFICACOES E ENTRADA DE STOCK
// ---------------------------------------------------------------------
export async function pr_registar_fornecedor({ nuit_id, nome, telefone }) {
  const r = await httpPost("/fornecedores", {
    nuitId: Number(nuit_id),
    nome: nome?.trim(),
    telefone: telefone?.trim(),
  });
  return r?.nuitId ?? r?.nuit_id ?? r;
}

export async function pr_adicionar_contacto_fornecedor({ nuit_id, telefone }) {
  await httpPost(`/fornecedores/${nuit_id}/contactos`, {
    telefone: telefone?.trim(),
  });
}

export async function pr_apagar_fornecedor({ nuit_id }) {
  await httpDelete(`/fornecedores/${nuit_id}`);
}

export async function pr_registar_certificacao({ entidade, validade, nuit_id, cod_produto }) {
  const r = await httpPost("/certificacoes", {
    entidade: entidade?.trim(),
    validade,
    nuitId: Number(nuit_id),
    codProduto: Number(cod_produto),
  });
  return r?.certificacaoId ?? r?.certificacao_id ?? r;
}

export async function pr_registar_compra_fornecedor({ nuit_id, cod_produto, quantidade, loja_id }) {
  await httpPost("/compras-fornecedor", {
    nuitId: Number(nuit_id),
    codProduto: Number(cod_produto),
    quantidade: Number(quantidade),
    lojaId: loja_id ? Number(loja_id) : null,
  });
}

// ---------------------------------------------------------------------
// 6. PERDAS E TRANSFERENCIAS DE ESTOQUE
// ---------------------------------------------------------------------
export async function pr_registar_perda({ cod_produto, loja_id, quantidade }) {
  await httpPost("/estoque/perdas", {
    codProduto: Number(cod_produto),
    lojaId: loja_id ? Number(loja_id) : null,
    quantidade: Number(quantidade),
  });
}

export async function pr_transferir_estoque({ loja_origem, loja_destino, quantidade, cod_produto }) {
  await httpPost("/estoque/transferencias", {
    lojaOrigem: Number(loja_origem),
    lojaDestino: Number(loja_destino),
    quantidade: Number(quantidade),
    codProduto: cod_produto ? Number(cod_produto) : null,
  });
}

// ---------------------------------------------------------------------
// 7. VENDAS
// ---------------------------------------------------------------------
export async function pr_iniciar_venda({ id_vendedor }) {
  const r = await httpPost("/vendas", id_vendedor ? { idVendedor: Number(id_vendedor) } : {});
  return r?.idTransacao ?? r?.id_transacao ?? r;
}

export async function pr_adicionar_item_venda({
  id_transacao,
  cod_produto,
  quantidade,
  preco_unitario,
}) {
  const r = await httpPost(`/vendas/${id_transacao}/itens`, {
    codProduto: Number(cod_produto),
    quantidade: Number(quantidade),
    precoUnitario: Number(preco_unitario),
  });
  return r;
}

export async function pr_remover_item_venda({ id_transacao, cod_produto }) {
  const r = await httpDelete(`/vendas/${id_transacao}/itens/${cod_produto}`);
  return r;
}

export async function pr_cancelar_venda({ id_transacao }) {
  await httpDelete(`/vendas/${id_transacao}`);
}

// ---------------------------------------------------------------------
// 8. ROTAS DOS AMBULANTES
// ---------------------------------------------------------------------
export async function pr_registar_rota({ id_vendedor }) {
  const r = await httpPost("/rotas", id_vendedor ? { idVendedor: Number(id_vendedor) } : {});
  return r?.rotaId ?? r?.rota_id ?? r;
}

export async function pr_adicionar_horario_rota({ rota_id, dia, inicio, fim }) {
  await httpPost(`/rotas/${rota_id}/horarios`, {
    dia,
    inicio,
    fim,
  });
}

export async function pr_adicionar_ponto_venda({ rota_id, localizacao }) {
  const r = await httpPost(`/rotas/${rota_id}/pontos`, {
    localizacao: localizacao?.trim(),
  });
  return r?.pontoId ?? r?.ponto_id ?? r;
}

export async function pr_remover_ponto_venda({ ponto_id }) {
  await httpDelete(`/rotas/pontos/${ponto_id}`);
}

export async function pr_apagar_rota({ rota_id }) {
  await httpDelete(`/rotas/${rota_id}`);
}
