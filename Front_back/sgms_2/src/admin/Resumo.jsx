import { Store, BadgeCheck, ShieldAlert, FileWarning, PackageX, ClipboardList } from "lucide-react";
import { useDados } from "../contexto/contextos";
import { useVista } from "../hooks/useVista";
import { vw_lojas_admin, vw_licencas_estado, vw_produtos_inspeccao } from "../api";
import Estatistica from "../componentes/Estatistica";
import Seccao from "../componentes/Seccao";
import Selo from "../componentes/Selo";
import { dataPT, rotulo } from "../utils/formatos";
import { mini } from "../estilos";

export default function Resumo({ onAbrir }) {
  const { repor } = useDados();
  const lojas = useVista(() => vw_lojas_admin(), []);
  const lics = useVista(() => vw_licencas_estado(), []);
  const prods = useVista(() => vw_produtos_inspeccao(), []);

  const verificadas = lojas.filter((l) => l.estado === "Verificada").length;
  const naoConformes = lojas.filter((l) => l.estado === "Nao conforme");
  const semInspecao = lojas.filter((l) => l.estado === "Sem inspecao");
  const aVigiar = lics.filter((l) => l.estado !== "Valida");
  const expiradas = lics.filter((l) => l.estado === "Expirada").length;
  const produtosEmLoja = prods.filter((p) => p.lojas.length > 0);
  const problemas = produtosEmLoja.filter((p) => p.estado_validade === "Expirado" || p.resultado_inspecao === "Nao conforme");
  const porInspeccionar = produtosEmLoja.filter((p) => !p.resultado_inspecao).length;

  return (
    <div className="space-y-6">
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-3">
        <Estatistica icone={Store} titulo="Lojas" valor={lojas.length} detalhe={`${semInspecao.length} ainda sem inspecção`} />
        <Estatistica icone={BadgeCheck} titulo="Lojas verificadas" valor={verificadas} detalhe="última inspecção conforme" />
        <Estatistica icone={ShieldAlert} titulo="Lojas não conformes" valor={naoConformes.length} tom={naoConformes.length ? "vermelho" : "cinza"} />
        <Estatistica icone={FileWarning} titulo="Licenças expiradas" valor={expiradas} detalhe={`${aVigiar.length - expiradas} a expirar em 30 dias`} tom={expiradas ? "vermelho" : "cinza"} />
        <Estatistica icone={PackageX} titulo="Produtos com problemas" valor={problemas.length} detalhe="expirados ou não conformes" tom={problemas.length ? "vermelho" : "cinza"} />
        <Estatistica icone={ClipboardList} titulo="Produtos por inspeccionar" valor={porInspeccionar} tom={porInspeccionar ? "amarelo" : "cinza"} />
      </div>

      <div className="grid gap-6 lg:grid-cols-2">
        <Seccao titulo="Lojas que precisam de atenção" acao={<button onClick={() => onAbrir("lojas")} className={mini}>Ver lojas</button>}>
          <ul className="divide-y divide-slate-100 text-sm">
            {naoConformes.length + semInspecao.length === 0 && <li className="py-3 text-slate-400">Todas as lojas estão verificadas.</li>}
            {[...naoConformes, ...semInspecao].map((l) => (
              <li key={l.loja_id} className="flex items-center justify-between gap-3 py-3">
                <div>
                  <div className="font-medium text-slate-800">Loja {l.loja_id} · {l.localizacao}</div>
                  <div className="text-xs text-slate-500">{l.estado === "Nao conforme" ? `${l.observacao ?? "Sem descrição"} · ${dataPT(l.data_inspecao)}` : "Ainda não foi inspeccionada"}</div>
                </div>
                <Selo>{l.estado}</Selo>
              </li>
            ))}
          </ul>
        </Seccao>

        <Seccao titulo="Licenças a vigiar" acao={<button onClick={() => onAbrir("regularidade")} className={mini}>Ver regularidade</button>}>
          <ul className="divide-y divide-slate-100 text-sm">
            {aVigiar.length === 0 && <li className="py-3 text-slate-400">Todas as licenças estão válidas.</li>}
            {aVigiar.map((l) => (
              <li key={l.num_licenca} className="flex items-center justify-between gap-3 py-3">
                <div>
                  <div className="font-medium text-slate-800">Loja {l.loja_id} · {l.vendedor}</div>
                  <div className="text-xs text-slate-500">Licença {l.num_licenca} · {rotulo(l.tipo)} · validade {dataPT(l.data_validade)}</div>
                </div>
                <Selo>{l.estado}</Selo>
              </li>
            ))}
          </ul>
        </Seccao>

        <div className="lg:col-span-2">
          <Seccao titulo="Produtos com problemas" acao={<button onClick={() => onAbrir("produtos")} className={mini}>Ver produtos</button>}>
            <ul className="divide-y divide-slate-100 text-sm">
              {problemas.length === 0 && <li className="py-3 text-slate-400">Nenhum produto expirado ou não conforme.</li>}
              {problemas.map((p) => (
                <li key={p.cod_produto} className="flex items-center justify-between gap-3 py-3">
                  <div>
                    <div className="font-medium text-slate-800">{p.descricao}</div>
                    <div className="text-xs text-slate-500">{p.lojas.map((l) => `Loja ${l}`).join(", ")} · validade {dataPT(p.prazo_validade)}{p.observacao ? ` · ${p.observacao}` : ""}</div>
                  </div>
                  <div className="flex gap-2">{p.estado_validade === "Expirado" && <Selo>Expirado</Selo>}{p.resultado_inspecao === "Nao conforme" && <Selo>Nao conforme</Selo>}</div>
                </li>
              ))}
            </ul>
          </Seccao>
        </div>
      </div>

      <p className="text-xs text-slate-400">
        Modo de demonstração: os dados estão guardados neste navegador.{" "}
        <button onClick={() => window.confirm("Repor os dados de exemplo? As alterações feitas serão perdidas.") && repor()} className="underline hover:text-slate-600">Repor dados de exemplo</button>
      </p>
    </div>
  );
}
