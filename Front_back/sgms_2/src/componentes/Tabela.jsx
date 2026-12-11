export default function Tabela({ colunas, linhas, vazio = "Sem registos." }) {
  return (
    <div className="overflow-x-auto rounded-2xl border border-slate-200 bg-white shadow-sm">
      <table className="w-full text-left text-sm">
        <thead className="bg-slate-50 text-slate-500">
          <tr>{colunas.map((c, i) => <th key={i} className="whitespace-nowrap px-4 py-3 font-medium">{c}</th>)}</tr>
        </thead>
        <tbody>
          {linhas.length === 0 && (
            <tr><td colSpan={colunas.length} className="px-4 py-8 text-center text-slate-400">{vazio}</td></tr>
          )}
          {linhas.map((l, i) => (
            <tr key={i} className="border-t border-slate-100">
              {l.map((v, j) => <td key={j} className={`px-4 py-3 ${j === 0 ? "font-medium text-slate-800" : "text-slate-600"}`}>{v}</td>)}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
