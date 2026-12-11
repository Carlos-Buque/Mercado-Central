const tons = {
  verde: "bg-emerald-50 text-emerald-700",
  amarelo: "bg-amber-50 text-amber-700",
  vermelho: "bg-red-50 text-red-700",
  azul: "bg-sky-50 text-sky-700",
  cinza: "bg-slate-100 text-slate-600",
};

export default function Estatistica({ icone: Icone, titulo, valor, detalhe, tom = "verde" }) {
  return (
    <div className="flex items-center gap-4 rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
      <span className={`rounded-xl p-3 ${tons[tom]}`}><Icone size={22} /></span>
      <div className="min-w-0">
        <div className="truncate text-sm text-slate-500">{titulo}</div>
        <div className="text-2xl font-bold text-slate-800">{valor}</div>
        {detalhe && <div className="truncate text-xs text-slate-400">{detalhe}</div>}
      </div>
    </div>
  );
}
