export default function Campo({ label, dica, children }) {
  return (
    <label className="block text-sm font-medium text-slate-700">
      {label}
      <div className="mt-1">{children}</div>
      {dica && <span className="mt-1 block text-xs font-normal text-slate-400">{dica}</span>}
    </label>
  );
}
