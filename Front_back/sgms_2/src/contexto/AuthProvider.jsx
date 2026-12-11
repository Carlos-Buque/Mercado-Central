import { useState } from "react";
import { AuthContext } from "./contextos";
import { pr_login, pr_logout } from "../api";

const CHAVE = "sgms-sessao";

function lerSessao() {
  try {
    return JSON.parse(sessionStorage.getItem(CHAVE));
  } catch {
    return null;
  }
}

export default function AuthProvider({ children }) {
  const [utilizador, setUtilizador] = useState(lerSessao);

  // pr_login devolve { user_id, nome, tipo: "Adm" | "Loja", loja_id }
  const entrar = async (nome, password) => {
    const u = await pr_login({ nome: nome.trim(), password });
    setUtilizador(u);
    try { sessionStorage.setItem(CHAVE, JSON.stringify(u)); } catch { /* ignorar */ }
    return u;
  };

  const sair = () => {
    pr_logout();
    setUtilizador(null);
    try { sessionStorage.removeItem(CHAVE); } catch { /* ignorar */ }
  };

  return <AuthContext.Provider value={{ utilizador, entrar, sair }}>{children}</AuthContext.Provider>;
}
