export default function Aviso({ msg }) {
  if (!msg) return null;
  const ok = msg.tipo === "ok";
  return (
    <p role={ok ? "status" : "alert"} className={`rounded-lg px-3 py-2 text-sm ${ok ? "bg-emerald-50 text-emerald-800" : "bg-red-50 text-red-700"}`}>
      {msg.texto}
      {msg.codigo && <span className="ml-2 text-xs opacity-60">ORA{msg.codigo}</span>}
    </p>
  );
}
