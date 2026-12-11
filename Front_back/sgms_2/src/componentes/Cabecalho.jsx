import { useState } from "react";
import { KeyRound, LogOut } from "lucide-react";
import AlterarPassword from "./AlterarPassword";

export default function Cabecalho({ titulo, utilizador, papel, onSair }) {
  const [aberto, setAberto] = useState(false);
  return (
    <header className="mb-6 flex flex-wrap items-center justify-between gap-3">
      <h1 className="text-2xl font-bold text-slate-800">{titulo}</h1>
      <div className="flex flex-wrap items-center gap-2">
        <span className="text-sm font-medium text-slate-600">{utilizador}</span>
        <span className="rounded-full bg-emerald-50 px-2.5 py-1 text-xs font-semibold text-emerald-700">{papel}</span>
        <button onClick={() => setAberto(true)} className="flex items-center gap-2 rounded-lg border border-slate-200 bg-white px-3 py-2 text-sm font-medium text-slate-600 hover:border-emerald-600 hover:text-emerald-700">
          <KeyRound size={16} /> Password
        </button>
        <button onClick={onSair} className="flex items-center gap-2 rounded-lg border border-slate-200 bg-white px-3 py-2 text-sm font-medium text-slate-600 hover:border-red-300 hover:text-red-600">
          <LogOut size={16} /> Sair
        </button>
      </div>
      {aberto && <AlterarPassword onFechar={() => setAberto(false)} />}
    </header>
  );
}
