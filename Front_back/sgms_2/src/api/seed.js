// Dados de exemplo: tradução do script inserir_dados_mercado_central.sql
const soma = (l, k) => l.reduce((s, x) => s + x[k], 0);

export function criarSeed() {
  const areas = [
    ["Frescos/Corredor A", 12.5], ["Frescos/Corredor B", 10], ["Cereais/Corredor A", 15], ["Cereais/Corredor B", 14],
    ["Vestuario/Corredor A", 9.5], ["Vestuario/Corredor B", 11], ["Peixe/Corredor A", 8], ["Peixe/Corredor B", 8.5],
    ["Bebidas/Corredor A", 12], ["Bebidas/Corredor B", 10.5], ["Utilidades/Corredor A", 13], ["Utilidades/Corredor B", 9],
  ];
  const area = areas.map(([localizacao, area_ocupada]) => ({ localizacao, area_ocupada }));

  const n2 = (i) => String(i).padStart(2, "0");
  const users = [
    { user_id: 1, nome: "admin", password: "Adm@2026", tipo_user: "Adm", data_created: "2026-09-01" },
    ...areas.map((_, i) => ({ user_id: i + 2, nome: `loja${n2(i + 1)}`, password: `Loja${n2(i + 1)}#26`, tipo_user: "Loja", data_created: "2026-09-01" })),
  ];

  const inspLoja = { 1: 1, 2: 2, 3: 3, 4: 6, 5: 9, 6: 10, 7: 8, 8: 7 };
  const loja = areas.map(([loc], i) => ({ loja_id: i + 1, localizacao: loc, inspecao_id: inspLoja[i + 1] ?? null, user_id: i + 2 }));

  const tipos = ["Fixo", "Fixo", "Fixo", "Fixo", "Temporario", "Temporario", "Temporario", "Ambulante", "Ambulante", "Ambulante"];
  const vendedor = tipos.map((t, i) => ({ id_vendedor: i + 1, tipo_vendedor: t, loja_id: i + 1 }));
  const data_fim = [
    { id_vendedor: 5, data_inicio: "2026-08-01", data_fim: "2026-12-31" },
    { id_vendedor: 6, data_inicio: "2026-09-01", data_fim: "2026-11-30" },
    { id_vendedor: 7, data_inicio: "2026-07-01", data_fim: "2027-01-31" },
  ];

  const reg = [
    ["Joaquim Macuacua", "101234567", "1980-03-12", "Xipamanine", "12"], ["Amelia Nhaca", "102345678", "1985-07-25", "Mafalala", "45"],
    ["Fatima Sitoe", "103456789", "1990-11-02", "Chamanculo", "8"], ["Antonio Cossa", "104567890", "1975-01-30", "Maxaquene", "101"],
    ["Lurdes Chongo", "105678901", "1995-05-18", "Polana Canico", "23"], ["Samuel Mabunda", "106789012", "1998-09-09", "Hulene", "67"],
    ["Ines Tembe", "107890123", "1992-12-21", "Malhangalene", "5"], ["Rui Mondlane", "108901234", "1988-04-04", "Jardim", "34"],
    ["Celeste Guambe", "109012345", "1983-08-15", "Zimpeto", "90"], ["Domingos Muianga", "110123456", "1991-06-27", "Magoanine", "17"],
  ];
  const registro = reg.map(([nome, nuit, data_nascimento, bairro, nr_casa], i) => ({ id_vendedor: i + 1, nome, nuit, data_nascimento, bairro, nr_casa }));
  const documentacao = reg.map((_, i) => ({ id_vendedor: i + 1, nr_alvara: `ALV-2026-0${n2(i + 1)}` }));
  const dv = [["2025-01-15", "2027-01-15"], ["2025-01-15", "2027-01-15"], ["2025-01-15", "2027-01-15"], ["2025-01-15", "2027-01-15"], ["2025-01-15", "2027-01-15"],
    ["2026-01-15", "2027-12-31"], ["2026-01-15", "2027-12-31"], ["2026-01-15", "2027-12-31"], ["2026-01-15", "2027-12-31"], ["2026-01-15", "2027-12-31"]];
  const data_validade = dv.map(([data_emissao, data_validade], i) => ({ id_vendedor: i + 1, data_emissao, data_validade }));

  const lic = [["Ocupacao", 1], ["Sanitaria", 1], ["Comercial", 1], ["Ocupacao", 2], ["Comercial", 2], ["Sanitaria", 3], ["Comercial", 3], ["Ocupacao", 4],
    ["Comercial", 5], ["Sanitaria", 6], ["Comercial", 7], ["Comercial", 8], ["Sanitaria", 9], ["Comercial", 10], ["Sanitaria", 8]];
  const licenca = lic.map(([tipo, id_vendedor], i) => ({ num_licenca: i + 1, tipo, id_vendedor }));
  const lv = [["2025-01-10", "2027-01-10"], ["2025-03-01", "2026-03-01"], ["2025-06-01", "2027-06-01"], ["2025-02-01", "2027-02-01"], ["2024-05-01", "2026-05-01"],
    ["2026-01-15", "2027-01-15"], ["2026-01-15", "2028-01-15"], ["2025-08-01", "2027-08-01"], ["2026-06-01", "2026-12-31"], ["2026-05-01", "2026-11-30"],
    ["2026-07-01", "2026-12-31"], ["2025-09-01", "2027-09-01"], ["2026-02-01", "2027-02-01"], ["2025-11-01", "2026-11-01"], ["2026-01-10", "2027-01-10"]];
  const data_validade_licenca = lv.map(([data_emissao, data_validade], i) => ({ num_licenca: i + 1, data_emissao, data_validade }));

  const categoria = ["Alimentos Frescos", "Bebidas", "Cereais e Graos", "Vestuario", "Utilidades Domesticas"].map((tipo_categoria, i) => ({ categoria_id: i + 1, tipo_categoria }));
  const subcategoria = [["Frutas", 1], ["Hortalicas", 1], ["Peixe", 1], ["Refrigerantes", 2], ["Sumos", 2], ["Arroz", 3], ["Farinha", 3], ["Calcado", 4], ["Panelas", 5]]
    .map(([tipo_subcategoria, categoria_id], i) => ({ subcategoria_id: i + 1, tipo_subcategoria, categoria_id }));

  const prod = [["2026-10-15", 1], ["2026-10-14", 1], ["2027-01-01", 1], ["2027-03-01", 2], ["2026-12-20", 2], ["2027-08-01", 3], ["2027-05-01", 3], ["2027-06-01", 3],
    [null, 4], [null, 4], [null, 4], [null, 5], [null, 5], ["2027-02-01", 1], ["2027-09-01", 2]];
  const inspProd = { 1: 8, 2: 4, 3: 5, 9: 6 };
  const estProd = { 1: 11, 2: 10, 3: 6, 4: 13, 5: 4, 6: 12, 7: 3, 8: 8, 9: 14, 10: 5, 11: 9, 12: 7, 13: 1, 14: 2 };
  const produto = prod.map(([prazo_validade, categoria_id], i) => ({ cod_produto: i + 1, prazo_validade, categoria_id, inspecao_id: inspProd[i + 1] ?? null, estoque_id: estProd[i + 1] ?? null }));
  const desc = [["Banana 1kg", "Mocambique - Manica", "Agro Machava", 1], ["Tomate 1kg", "Mocambique - Boane", "Agro Machava", 1], ["Peixe seco 1kg", "Mocambique - Inhambane", "Pescas do Indico", 1],
    ["Coca-Cola 500ml", "Mocambique - Maputo", "Coca-Cola", 0.5], ["Sumo de laranja 1L", "Africa do Sul", "Ceres", 1], ["Arroz 5kg", "India", "Tilda", 5],
    ["Farinha de milho 2kg", "Mocambique - Beira", "Sol", 2], ["Feijao nhemba 1kg", "Mocambique - Nampula", "Local", 1], ["Capulana", "Mocambique - Maputo", "Textil Mocambique", 0.4],
    ["Camisete de algodao", "China", "Generico", 0.25], ["Chinelos", "China", "Havaianas", 0.3], ["Panela de aluminio", "Africa do Sul", "Prestige", 1.2],
    ["Balde de plastico", "Mocambique - Matola", "Plasmoc", 0.6], ["Oleo alimentar 1L", "Africa do Sul", "Excella", 0.92], ["Agua mineral 1.5L", "Mocambique - Namaacha", "Namaacha", 1.5]];
  const descricao = desc.map(([d, local_fabrico, marca, peso], i) => ({ cod_produto: i + 1, descricao: d, local_fabrico, marca, peso }));

  const fornecedor = [[400123456, "Agro Machava Lda"], [400234567, "Distribuidora Maputo SA"], [400345678, "Pescas do Indico Lda"], [400456789, "Textil Mocambique SA"], [400567890, "Importadora Sul Lda"]]
    .map(([nuit_id, nome]) => ({ nuit_id, nome }));
  const contacto = [[400123456, "841234567"], [400123456, "821234567"], [400234567, "842345678"], [400345678, "843456789"], [400456789, "844567890"], [400567890, "845678901"], [400567890, "825678901"]]
    .map(([nuit_id, nr_telefone]) => ({ nuit_id, nr_telefone }));
  const fp = [[400123456, 1, 200, "2026-08-24"], [400123456, 2, 150, "2026-08-24"], [400123456, 8, 100, "2026-08-20"], [400234567, 4, 300, "2026-08-30"], [400234567, 5, 120, "2026-08-30"],
    [400234567, 15, 250, "2026-09-01"], [400345678, 3, 80, "2026-09-03"], [400456789, 9, 100, "2026-09-01"], [400456789, 10, 150, "2026-09-01"], [400567890, 6, 200, "2026-08-27"],
    [400567890, 7, 120, "2026-08-27"], [400567890, 11, 100, "2026-09-02"], [400567890, 12, 60, "2026-09-04"], [400234567, 14, 90, "2026-09-05"], [400123456, 13, 70, "2026-09-06"]];
  const fornecedor_produto = fp.map(([nuit_id, cod_produto, quantidade, data], i) => ({ fornecedor_produto_id: i + 1, nuit_id, cod_produto, quantidade, data }));
  const cert = [["Ministerio da Saude", "2027-05-30", 400123456, null], ["INNOQ", "2027-03-15", null, 4], ["Ministerio da Saude", "2026-11-30", 400345678, null],
    ["INNOQ", "2027-09-01", null, 6], ["INNOQ", "2026-12-31", 400234567, 15], ["Direccao de Agricultura", "2026-10-20", null, 2]];
  const certificacao = cert.map(([entidade_emissora, validade, nuit_id, cod_produto], i) => ({ certificacao_id: i + 1, entidade_emissora, validade, nuit_id, cod_produto }));

  const tr = [["2026-09-01", 1], ["2026-09-02", 2], ["2026-09-03", 3], ["2026-09-05", 4], ["2026-09-10", 1], ["2026-09-12", 8], ["2026-09-15", 9], ["2026-09-20", 10],
    ["2026-09-25", 5], ["2026-10-01", 6], ["2026-10-03", 2], ["2026-10-05", 1]];
  const transacao = tr.map(([data, id_vendedor], i) => ({ id_transacao: i + 1, data, id_vendedor, valor_total: 0 }));
  const pt = [[1, 1, 10, 60], [1, 2, 5, 45], [2, 4, 12, 50], [2, 5, 6, 70], [3, 6, 3, 450], [3, 7, 4, 180], [3, 8, 2, 120], [4, 9, 5, 350], [4, 10, 8, 300], [4, 11, 6, 150],
    [5, 1, 8, 60], [5, 14, 3, 200], [6, 3, 10, 250], [6, 2, 4, 45], [7, 12, 3, 400], [7, 13, 5, 120], [8, 15, 20, 35], [8, 4, 10, 50], [9, 10, 4, 300], [9, 9, 2, 350],
    [10, 6, 2, 450], [10, 8, 5, 120], [10, 7, 3, 180], [11, 5, 10, 70], [11, 15, 12, 35], [12, 1, 6, 60], [12, 2, 8, 45], [12, 14, 2, 200]];
  const produto_transacao = pt.map(([id_transacao, cod_produto, quantidade, preco_unitario], i) => ({ produto_transacao_id: i + 1, cod_produto, id_transacao, quantidade, preco_unitario }));
  transacao.forEach((t) => { t.valor_total = soma(produto_transacao.filter((p) => p.id_transacao === t.id_transacao).map((p) => ({ v: p.quantidade * p.preco_unitario })), "v"); });
  const historico = produto_transacao.map((p) => ({
    id_vendedor: transacao.find((t) => t.id_transacao === p.id_transacao).id_vendedor, produto_transacao_id: p.produto_transacao_id, quantidade: p.quantidade, valor_unitario: p.preco_unitario,
  }));
  const produtos_vendidos = produto_transacao.map((p) => ({ id_transacao: p.id_transacao, cod_produto: p.cod_produto }));
  const tl = [[1, 1], [1, 3], [2, 4], [3, 6], [3, 7], [4, 8], [6, 12], [7, 13], [8, 14], [12, 3]];
  const transacao_licenca = tl.map(([id_transacao, num_licenca], i) => ({ transacao_licenca_id: i + 1, id_transacao, num_licenca }));

  // MOVIMENTACAO_ESTOQUE (com produto e quantidade): cada compra a fornecedor e dividida
  // pelas lojas que vendem o produto; as perdas e transferencias vem do script original.
  const lojaDe = Object.fromEntries(vendedor.map((v) => [v.id_vendedor, v.loja_id]));
  const vendidoPor = {};
  produto_transacao.forEach((x) => {
    const t = transacao.find((y) => y.id_transacao === x.id_transacao);
    (vendidoPor[x.cod_produto] ??= new Set()).add(lojaDe[t.id_vendedor]);
  });
  const lojaPadrao = { 1: 1, 2: 9, 3: 3, 4: 5, 5: 11 };
  const movs = [];
  fornecedor_produto.forEach((f) => {
    const lojasP = [...(vendidoPor[f.cod_produto] ?? [lojaPadrao[produto.find((p) => p.cod_produto === f.cod_produto).categoria_id]])].sort((a, b) => a - b);
    const base = Math.floor(f.quantidade / lojasP.length);
    lojasP.forEach((l, i) => movs.push({ tipo: "Entrada", data: f.data, loja_id: l, cod_produto: f.cod_produto, quantidade: base + (i === 0 ? f.quantidade - base * lojasP.length : 0), nuit_id: f.nuit_id }));
  });
  movs.push({ tipo: "Perda", data: "2026-09-18", loja_id: 1, cod_produto: 2, quantidade: 5, nuit_id: null });
  movs.push({ tipo: "Perda", data: "2026-09-20", loja_id: 1, cod_produto: 1, quantidade: 8, nuit_id: null });
  [["2026-09-22", 3, 11, 6, 20], ["2026-09-23", 2, 12, 4, 10], ["2026-09-24", 4, 11, 9, 15]].forEach(([data, origem, destino, cod, qtd]) =>
    movs.push({ tipo: "Transferencia", data, loja_id: origem, destino, cod_produto: cod, quantidade: qtd, nuit_id: null }));
  movs.sort((a, b) => (a.data < b.data ? -1 : a.data > b.data ? 1 : 0));
  const movimentacao_estoque = movs.map((m, i) => ({ estoque_id: i + 1, tipo: m.tipo, data: m.data, loja_id: m.loja_id, cod_produto: m.cod_produto, quantidade: m.quantidade, nuit_id: m.nuit_id }));
  const perdas = movs.map((m, i) => (m.tipo === "Perda" ? { estoque_id: i + 1, quantidade: m.quantidade } : null)).filter(Boolean);
  const transferencia = movs.map((m, i) => (m.tipo === "Transferencia" ? { estoque_id: i + 1, loja_origem_id: m.loja_id, loja_destino_id: m.destino, quantidade: m.quantidade } : null)).filter(Boolean);
  const estoque_vendedor = [];

  const rota = [8, 8, 9, 10].map((id_vendedor, i) => ({ rota_id: i + 1, id_vendedor }));
  const horario = [[1, "Segunda", "06:00", "10:00"], [1, "Quarta", "06:00", "10:00"], [2, "Sexta", "14:00", "18:00"], [2, "Sabado", "14:00", "17:00"],
    [3, "Terca", "07:00", "12:00"], [3, "Quinta", "07:00", "12:00"], [4, "Sabado", "06:30", "11:30"], [4, "Domingo", "08:00", "12:00"]]
    .map(([rota_id, dia, inicio, fim]) => ({ rota_id, dia, inicio, fim }));
  const ponto_venda = [["Paragem do Jardim", 1], ["Escola Josina Machel", 1], ["Hospital Central", 2], ["Rotunda do Museu", 2], ["Mercado do Zimpeto", 3],
    ["Terminal de Chapas Zimpeto", 3], ["Praia da Costa do Sol", 4], ["Largo da Catembe", 4]].map(([localizacao, rota_id], i) => ({ ponto_id: i + 1, localizacao, rota_id }));

  const insp = [["2026-07-10", "Sanitaria"], ["2026-07-10", "Sanitaria"], ["2026-07-15", "Conformidade"], ["2026-08-01", "Sanitaria"], ["2026-08-01", "Sanitaria"],
    ["2026-08-12", "Conformidade"], ["2026-08-20", "Sanitaria"], ["2026-09-05", "Sanitaria"], ["2026-09-18", "Conformidade"], ["2026-09-28", "Sanitaria"]];
  const inspecao = insp.map(([data, tipo], i) => ({ inspecao_id: i + 1, data, tipo }));
  const res = ["Conforme", "Nao conforme", "Conforme", "Nao conforme", "Conforme", "Conforme", "Nao conforme", "Conforme", "Nao conforme"];
  const resultado = res.map((tipo, i) => ({ inspecao_id: i + 1, tipo }));
  const eventuais = [[2, "Falta de higienizacao das bancadas"], [4, "Produto com sinais de deterioracao"], [7, "Armazenamento sem refrigeracao adequada"], [9, "Area ocupada acima do limite licenciado"]]
    .map(([inspecao_id, descricao]) => ({ inspecao_id, descricao }));

  return {
    area, users, loja, vendedor, data_fim, registro, documentacao, data_validade, licenca, data_validade_licenca, categoria, subcategoria, produto, descricao,
    fornecedor, contacto, fornecedor_produto, certificacao, movimentacao_estoque, perdas, transferencia, estoque_vendedor, transacao, produto_transacao,
    historico, produtos_vendidos, transacao_licenca, rota, horario, ponto_venda, inspecao, resultado, eventuais,
  };
}
