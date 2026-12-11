import { useState } from "react";
import { DadosContext } from "./contextos";
import { reporBD } from "../api";

// "versao" sobe depois de cada alteracao: as consultas (useVista) voltam a correr.
export default function DadosProvider({ children }) {
  const [versao, setVersao] = useState(0);
  const refrescar = () => setVersao((v) => v + 1);
  const repor = () => {
    reporBD();
    refrescar();
  };
  return <DadosContext.Provider value={{ versao, refrescar, repor }}>{children}</DadosContext.Provider>;
}
