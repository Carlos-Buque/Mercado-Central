import { useState } from "react";
import { useVista } from "../hooks/useVista";
import { vw_lojas_admin, vw_licencas_estado, vw_vendedores, vw_produtos_inspeccao } from "../api";
import Tabela from "../componentes/Tabela";
import Seccao from "../componentes/Seccao";
import Selo from "../componentes/Selo";
import { calcularRegularidade } from "../utils/regularidade";
import { dataPT, rotulo } from "../utils/formatos";
import { mini } from "../estilos";

export default function Regularidade({ lojaInicial }) {
  const lojas = useVista(() => vw_lojas_admin(), []);
  const lics = useVista(() => vw_licencas_estado(), []);
  const vends = useVista(() => vw_vendedores(), []);
  const prods = useVista(() => vw_produtos_inspeccao(), []);
  const [sel, setSel] = useState(lojaInicial);

  const detalhe = (l) => {
    const vendedores = vends.filter((v) => v.loja_id === l.loja_id);
    const licencas = lics.filter((x) => x.loja_id === l.loja_id);
    const produtos = prods.filter((p) => p.lojas.includes(l.loja_id));
    return { vendedores, licencas, produtos, reg: calcularRegularidade({ loja: l, vendedores, licencas, produtos }) };
  };
  const linhas = lojas.map((l) => ({ l, ...detalhe(l) }));
  const escolhida = linhas.find((x) => x.l.loja_id === sel);

  return (
    <div className="space-y-6">
      <Tabela
        colunas={["Loja", "Utilizador", "Inspecção", "Vendedores e licenças", "Produtos", "Regularidade", ""]}
        linhas={linhas.map(({ l, reg }) => [
          `${l.loja_id} · ${l.localizacao}`,
          l.username,
          <Selo>{l.estado}</Selo>,
          reg.nVendedores ? `${reg.nVendedores} vendedor(es)${reg.semLicenca ? ` · ${reg.semLicenca} sem licença válida` : ""}${reg.expiradas ? ` · ${reg.expiradas} lic. expirada(s)` : ""}${reg.aExpirar ? ` · ${reg.aExpirar} a expirar` : ""}` : <span className="text-slate-400">sem vendedores</span>,
          `${reg.nProdutos}${reg.porInspeccionar ? ` · ${reg.porInspeccionar} por inspeccionar` : ""}${reg.naoConformes ? ` · ${reg.naoConformes} não conf.` : ""}${reg.expirados ? ` · ${reg.expirados} expirado(s)` : ""}`,
          <Selo>{reg.estado}</Selo>,
          <button className={mini} onClick={() => setSel(l.loja_id)}>Detalhe</button>,
        ])}
      />

      {!escolhida && <p className="text-sm text-slate-400">Escolha uma loja para ver o detalhe da regularidade.</p>}

      {escolhida && (
        <div className="grid gap-6 lg:grid-cols-2">
          <Seccao titulo={`Loja ${escolhida.l.loja_id} · ${escolhida.l.localizacao}`} acao={<Selo>{escolhida.reg.estado}</Selo>}>
            <ul className="space-y-2 text-sm">
              {escolhida.reg.problemas.length === 0 && <li className="text-emerald-700">Sem problemas detectados.</li>}
              {escolhida.reg.problemas.map((p, i) => (
                <li key={i} className={`rounded-lg px-3 py-2 ${p.gravidade === "grave" ? "bg-red-50 text-red-700" : "bg-amber-50 text-amber-700"}`}>{p.texto}</li>
              ))}
            </ul>
            <dl className="mt-4 grid grid-cols-2 gap-2 text-sm">
              <dt className="text-slate-500">Utilizador</dt><dd className="font-medium text-slate-800">{escolhida.l.username}</dd>
              <dt className="text-slate-500">Última inspecção</dt>
              <dd className="font-medium text-slate-800">{escolhida.l.data_inspecao ? `${dataPT(escolhida.l.data_inspecao)} · ${rotulo(escolhida.l.tipo_inspecao)}` : "—"}</dd>
              <dt className="text-slate-500">Resultado</dt><dd><Selo>{escolhida.l.estado}</Selo></dd>
              <dt className="text-slate-500">Ocorrência</dt><dd className="font-medium text-slate-800">{escolhida.l.observacao ?? "—"}</dd>
            </dl>
          </Seccao>

          <Seccao titulo="Vendedores e licenças">
            <Tabela colunas={["Vendedor", "Licença", "Validade", "Estado"]} vazio="Esta loja ainda não tem vendedores."
              linhas={escolhida.vendedores.flatMap((v) => {
                const ls = escolhida.licencas.filter((x) => x.id_vendedor === v.id_vendedor);
                if (ls.length === 0) return [[<span>{v.nome} <Selo>{v.tipo_vendedor}</Selo></span>, "—", "—", <Selo tom="vermelho">Sem licença</Selo>]];
                return ls.map((x, i) => [i === 0 ? <span>{v.nome} <Selo>{v.tipo_vendedor}</Selo></span> : "", `${x.num_licenca} · ${rotulo(x.tipo)}`, dataPT(x.data_validade), <Selo>{x.estado}</Selo>]);
              })} />
          </Seccao>

          <div className="lg:col-span-2">
            <Seccao titulo="Produtos da loja">
              <Tabela colunas={["Cód.", "Produto", "Validade", "Inspecção", "Data", "Ocorrência"]} vazio="Esta loja ainda não tem produtos."
                linhas={escolhida.produtos.map((p) => [
                  p.cod_produto, p.descricao,
                  <span>{dataPT(p.prazo_validade)} <Selo>{p.estado_validade}</Selo></span>,
                  <Selo>{p.resultado_inspecao ?? "Nao inspeccionado"}</Selo>,
                  dataPT(p.data_inspecao), p.observacao ?? "—",
                ])} />
            </Seccao>
          </div>
        </div>
      )}
    </div>
  );
}
