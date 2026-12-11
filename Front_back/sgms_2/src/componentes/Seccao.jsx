import { cartao } from "../estilos";

export default function Seccao({ titulo, acao, children }) {
  return (
    <section className={cartao}>
      <div className="mb-4 flex items-center justify-between gap-3">
        <h3 className="text-lg font-semibold text-slate-800">{titulo}</h3>
        {acao}
      </div>
      {children}
    </section>
  );
}
