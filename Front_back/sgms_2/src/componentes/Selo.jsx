import { rotulo, tomDe } from "../utils/formatos";

const tons = {
  verde: "bg-emerald-50 text-emerald-700",
  amarelo: "bg-amber-50 text-amber-700",
  vermelho: "bg-red-50 text-red-700",
  azul: "bg-sky-50 text-sky-700",
  cinza: "bg-slate-100 text-slate-600",
};

export default function Selo({ children, tom }) {
  if (children == null || children === "") return <span className="text-slate-300">—</span>;
  const t = tom ?? tomDe(children);
  return <span className={`inline-block whitespace-nowrap rounded-full px-2.5 py-1 text-xs font-semibold ${tons[t]}`}>{rotulo(children)}</span>;
}
