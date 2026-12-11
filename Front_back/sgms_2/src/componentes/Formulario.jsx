import { cartao } from "../estilos";
import Aviso from "./Aviso";

export default function Formulario({ titulo, onSubmit, msg, children }) {
  return (
    <form onSubmit={onSubmit} className={`${cartao} space-y-4`}>
      {titulo && <h3 className="text-lg font-semibold text-slate-800">{titulo}</h3>}
      {children}
      <Aviso msg={msg} />
    </form>
  );
}
