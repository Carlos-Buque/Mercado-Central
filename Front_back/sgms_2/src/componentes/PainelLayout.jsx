import BarraLateral from "./BarraLateral";
import Cabecalho from "./Cabecalho";

export default function PainelLayout({ subtitulo, papel, itens, atual, onSelecionar, utilizador, onSair, children }) {
  const item = itens.find((i) => i.id === atual);
  return (
    <div className="flex min-h-screen flex-col bg-slate-100 md:flex-row">
      <BarraLateral subtitulo={subtitulo} itens={itens} atual={atual} onSelecionar={onSelecionar} />
      <nav className="flex gap-1 overflow-x-auto bg-emerald-900 p-2 md:hidden">
        {itens.map(({ id, nome }) => (
          <button key={id} onClick={() => onSelecionar(id)} className={`whitespace-nowrap rounded-lg px-3 py-2 text-sm font-medium text-emerald-50 ${atual === id ? "bg-white/20" : ""}`}>{nome}</button>
        ))}
      </nav>
      <main className="min-w-0 flex-1 p-4 sm:p-6 lg:p-8">
        <Cabecalho titulo={item?.nome} utilizador={utilizador} papel={papel} onSair={onSair} />
        {children}
      </main>
    </div>
  );
}
