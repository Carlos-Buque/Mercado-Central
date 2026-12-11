// Regularidade de uma loja = inspecção da loja + licenças dos vendedores + estado dos produtos.
// loja: linha de vw_lojas_admin | vendedores: vw_vendedores da loja | licencas: vw_licencas_estado da loja
// produtos: vw_produtos_inspeccao dos produtos da loja
export function calcularRegularidade({ loja, vendedores, licencas, produtos }) {
  const problemas = [];
  const grave = (texto) => problemas.push({ gravidade: "grave", texto });
  const aviso = (texto) => problemas.push({ gravidade: "aviso", texto });

  if (loja.estado === "Nao conforme") grave(`Última inspecção não conforme${loja.observacao ? `: ${loja.observacao}` : ""}`);
  if (loja.estado === "Sem inspecao") aviso("Loja ainda sem inspecção");

  const expiradas = licencas.filter((l) => l.estado === "Expirada").length;
  const aExpirar = licencas.filter((l) => l.estado === "A expirar (30 dias)").length;
  const semLicenca = vendedores.filter((v) => v.licencas_validas === 0).length;
  if (vendedores.length === 0) aviso("Sem vendedores registados");
  if (semLicenca > 0) grave(`${semLicenca} vendedor(es) sem licença válida: não podem vender`);
  if (expiradas > 0 && semLicenca === 0) aviso(`${expiradas} licença(s) expirada(s)`);
  if (aExpirar > 0) aviso(`${aExpirar} licença(s) a expirar em 30 dias`);

  const expirados = produtos.filter((p) => p.estado_validade === "Expirado").length;
  const naoConformes = produtos.filter((p) => p.resultado_inspecao === "Nao conforme").length;
  const porInspeccionar = produtos.filter((p) => !p.resultado_inspecao).length;
  if (expirados) grave(`${expirados} produto(s) com prazo expirado`);
  if (naoConformes) grave(`${naoConformes} produto(s) não conforme(s)`);
  if (porInspeccionar) aviso(`${porInspeccionar} produto(s) por inspeccionar`);

  const estado = problemas.some((p) => p.gravidade === "grave") ? "Irregular" : problemas.length ? "Atencao" : "Regular";
  return { estado, problemas, expiradas, aExpirar, semLicenca, expirados, naoConformes, porInspeccionar, nProdutos: produtos.length, nVendedores: vendedores.length };
}
