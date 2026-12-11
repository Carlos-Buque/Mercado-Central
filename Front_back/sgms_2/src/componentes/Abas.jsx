export default function Abas({ itens, atual, onMudar }) {
  return (
    <div className="mb-5 flex gap-1 overflow-x-auto border-b border-slate-200">
      {itens.map((i) => (
        <button
          key={i.id}
          onClick={() => onMudar(i.id)}
          className={`whitespace-nowrap border-b-2 px-4 py-2 text-sm font-medium ${atual === i.id ? "border-emerald-700 text-emerald-700" : "border-transparent text-slate-500 hover:text-slate-800"}`}
        >
          {i.nome}
        </button>
      ))}
    </div>
  );
}
