import { BadgeCheck, Receipt, UserRound, PackageX, Plus, ArrowLeftRight } from "lucide-react";
import { useVista } from "../hooks/useVista";
import { vw_lojas_admin, vw_vendedores, vw_vendas_diarias, vw_estoque_loja, vw_transacao_total } from "../api";
import Estatistica from "../componentes/Estatistica";
import Seccao from "../componentes/Seccao";
import Selo from "../componentes/Selo";
import { mt, dataPT, horaPT, rotulo, tomDe } from "../utils/formatos";
import { hoje } from "../utils/datas";

export default function Resumo({ lojaId, onAbrir }) {
  const lojas = useVista(() => vw_lojas_admin(), []);
  const vendedores = useVista(() => vw_vendedores(lojaId), [lojaId]);
  const diarias = useVista(() => vw_vendas_diarias(lojaId), [lojaId]);
  const estoque = useVista(() => vw_estoque_loja(lojaId), [lojaId]);
  const vendas = useVista(() => vw_transacao_total(lojaId), [lojaId]);

  const loja = lojas.find((l) => l.loja_id === lojaId);
  const hojeV = diarias.find((d) => d.dia === hoje());
  const alertas = estoque.filter((p) => p.alerta);
  const semLic = vendedores.filter((v) => v.licencas_validas === 0).length;

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3 rounded-2xl bg-emerald-700 p-6 text-white">
        <div>
          <h2 className="text-xl font-bold">Loja {lojaId}{loja ? ` · ${loja.localizacao}` : ""}</h2>
          <p className="text-sm text-emerald-100">{loja ? `${loja.area_ocupada} m² · utilizador ${loja.username}` : ""}</p>
        </div>
        <div className="flex flex-wrap gap-2">
          <button onClick={() => onAbrir("vendas")} className="flex items-center gap-2 rounded-lg bg-orange-600 px-4 py-2 text-sm font-semibold hover:bg-orange-700"><Plus size={16} /> Nova venda</button>
          <button onClick={() => onAbrir("movimentacao")} className="flex items-center gap-2 rounded-lg bg-white px-4 py-2 text-sm font-semibold text-emerald-800 hover:bg-emerald-50"><ArrowLeftRight size={16} /> Registar compra</button>
        </div>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <Estatistica icone={BadgeCheck} titulo="Estado da loja" valor={rotulo(loja?.estado ?? "—")} detalhe={loja?.data_inspecao ? `inspecção de ${dataPT(loja.data_inspecao)}` : "ainda sem inspecção"} tom={tomDe(loja?.estado)} />
        <Estatistica icone={Receipt} titulo="Vendas de hoje" valor={mt(hojeV?.total_vendido ?? 0)} detalhe={`${hojeV?.n_vendas ?? 0} transacções`} tom="azul" />
        <Estatistica icone={UserRound} titulo="Vendedores" valor={vendedores.length} detalhe={semLic ? `${semLic} sem licença válida` : "licenças em dia"} tom={semLic || !vendedores.length ? "vermelho" : "verde"} />
        <Estatistica icone={PackageX} titulo="Produtos em alerta" valor={alertas.length} detalhe={`de ${estoque.length} produtos da loja`} tom={alertas.length ? "amarelo" : "cinza"} />
      </div>

      {loja?.estado === "Nao conforme" && (
        <p className="rounded-lg bg-red-50 px-4 py-3 text-sm text-red-700">Última inspecção não conforme: {loja.observacao ?? "sem descrição"}.</p>
      )}

      <div className="grid gap-6 lg:grid-cols-2">
        <Seccao titulo="Alertas dos meus produtos" acao={<button onClick={() => onAbrir("produtos")} className="text-xs font-medium text-emerald-700 hover:underline">Ver produtos</button>}>
          <ul className="divide-y divide-slate-100 text-sm">
            {alertas.length === 0 && <li className="py-3 text-slate-400">Sem alertas.</li>}
            {alertas.map((p) => (
              <li key={p.cod_produto} className="flex items-center justify-between gap-3 py-3">
                <div><div className="font-medium text-slate-800">{p.descricao}</div><div className="text-xs text-slate-500">Stock {p.saldo} · validade {dataPT(p.prazo_validade)}</div></div>
                <Selo>{p.alerta}</Selo>
              </li>
            ))}
          </ul>
        </Seccao>
        <Seccao titulo="Últimas vendas" acao={<button onClick={() => onAbrir("vendas")} className="text-xs font-medium text-emerald-700 hover:underline">Ver todas</button>}>
          <ul className="divide-y divide-slate-100 text-sm">
            {vendas.length === 0 && <li className="py-3 text-slate-400">Ainda não há vendas.</li>}
            {vendas.slice(0, 5).map((t) => (
              <li key={t.id_transacao} className="flex items-center justify-between gap-3 py-3">
                <div><div className="font-medium text-slate-800">Venda {t.id_transacao} · {t.vendedor}</div><div className="text-xs text-slate-500">{dataPT(t.data)} {horaPT(t.data)} · {t.n_itens} itens</div></div>
                <span className="font-semibold text-slate-700">{mt(t.valor_total)}</span>
              </li>
            ))}
          </ul>
        </Seccao>
      </div>
    </div>
  );
}
