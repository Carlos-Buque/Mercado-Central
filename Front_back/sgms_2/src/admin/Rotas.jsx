import { MapPin, Clock } from "lucide-react";
import { useVista } from "../hooks/useVista";
import { vw_rotas_ambulantes, vw_pontos_venda } from "../api";
import Seccao from "../componentes/Seccao";
import { rotulo } from "../utils/formatos";

export default function Rotas() {
  const rotas = useVista(() => vw_rotas_ambulantes(), []);
  const pontos = useVista(() => vw_pontos_venda(), []);
  const ids = [...new Set(rotas.map((r) => r.rota_id))];

  return (
    <div className="space-y-4"><p className="text-sm text-slate-500">Consulta apenas, por segurança do local. As rotas são geridas pela loja do vendedor.</p><div className="grid gap-6 md:grid-cols-2 xl:grid-cols-3">
      {ids.length === 0 && <p className="text-sm text-slate-400">Ainda não há rotas.</p>}
      {ids.map((id) => {
        const linhas = rotas.filter((r) => r.rota_id === id);
        return (
          <Seccao key={id} titulo={`Rota ${id} · ${linhas[0].vendedor} (Loja ${linhas[0].loja_id})`}>
            <ul className="space-y-1 text-sm text-slate-600">
              {linhas.filter((l) => l.dia).map((l) => <li key={l.dia + l.inicio} className="flex items-center gap-2"><Clock size={14} className="text-slate-400" /> {rotulo(l.dia)} · {l.inicio}–{l.fim}</li>)}
            </ul>
            <ul className="mt-3 space-y-1 border-t border-slate-100 pt-3 text-sm text-slate-600">
              {pontos.filter((p) => p.rota_id === id).map((p) => <li key={p.ponto_id} className="flex items-center gap-2"><MapPin size={14} className="text-emerald-600" /> {p.localizacao}</li>)}
            </ul>
          </Seccao>
        );
      })}
    </div></div>
  );
}
