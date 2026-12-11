import { useState } from "react";
import { useDados } from "../contexto/contextos";

// Executa uma procedure, mostra o sucesso/erro e refresca as consultas.
export function useAcao() {
  const { refrescar } = useDados();
  const [msg, setMsg] = useState(null);

  const correr = async (fn, sucesso) => {
    try {
      const valor = await fn();
      refrescar();
      setMsg(sucesso ? { tipo: "ok", texto: typeof sucesso === "function" ? sucesso(valor) : sucesso } : null);
      return { ok: true, valor };
    } catch (e) {
      setMsg({ tipo: "erro", texto: e.message || "Erro inesperado.", codigo: e.codigo });
      return { ok: false };
    }
  };

  return { msg, correr, limpar: () => setMsg(null) };
}
