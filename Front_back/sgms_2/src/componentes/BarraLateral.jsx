export default function BarraLateral({ subtitulo, itens, atual, onSelecionar }) {
  return (
    <aside className="hidden w-60 shrink-0 bg-emerald-900 p-4 text-emerald-50 md:block">
      <div className="px-3 pb-6 pt-2">
        <div className="text-lg font-extrabold text-white">Mercado Central</div>
        <div className="text-xs text-emerald-300">{subtitulo}</div>
      </div>
      <nav className="space-y-1">
        {itens.map(({ id, nome, icone: Icone }) => (
          <button
            key={id}
            onClick={() => onSelecionar(id)}
            className={`flex w-full items-center gap-3 rounded-lg px-3 py-2.5 text-sm font-medium transition ${atual === id ? "bg-white/15 text-white" : "hover:bg-white/10"}`}
          >
            <Icone size={18} /> {nome}
          </button>
        ))}
      </nav>
    </aside>
  );
}
