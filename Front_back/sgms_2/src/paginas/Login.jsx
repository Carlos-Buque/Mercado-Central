import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { Store, User, Lock, Eye, EyeOff } from "lucide-react";
import { useAuth } from "../contexto/contextos";

const campo = "w-full rounded-lg border border-slate-300 py-2 pl-9 pr-10 text-sm outline-none focus:border-emerald-600 focus:ring-2 focus:ring-emerald-100";

export default function Login() {
  const { entrar } = useAuth();
  const navegar = useNavigate();
  const [nome, setNome] = useState("");
  const [password, setPassword] = useState("");
  const [ver, setVer] = useState(false);
  const [erro, setErro] = useState("");

  const submeter = async (e) => {
    e.preventDefault();
    try {
      const u = await entrar(nome, password);
      navegar(u.tipo === "Adm" ? "/admin" : "/loja");
    } catch (err) {
      setErro(err.message);
    }
  };

  return (
    <div className="flex min-h-screen items-center justify-center bg-emerald-900 p-4">
      <div className="w-full max-w-sm rounded-2xl border border-slate-200 bg-white p-8 shadow-xl">
        <div className="flex flex-col items-center justify-center">
          <div className="m-4 rounded-2xl bg-emerald-50 p-3 text-emerald-700"><Store size={32} /></div>
          <h1 className="text-2xl font-bold text-slate-800">Mercado Central</h1>
          <p className="text-sm text-slate-500">Entre para continuar</p>
        </div>

        <form onSubmit={submeter} className="mt-6 space-y-4">
          <label className="block text-sm font-medium text-slate-700">
            Utilizador
            <div className="relative mt-1">
              <User size={16} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
              <input value={nome} onChange={(e) => { setNome(e.target.value); setErro(""); }} autoFocus autoComplete="username" className={campo} />
            </div>
          </label>
          <label className="block text-sm font-medium text-slate-700">
            Senha
            <div className="relative mt-1">
              <Lock size={16} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
              <input type={ver ? "text" : "password"} value={password} onChange={(e) => { setPassword(e.target.value); setErro(""); }} autoComplete="current-password" className={campo} />
              <button type="button" onClick={() => setVer((v) => !v)} aria-label={ver ? "Ocultar senha" : "Mostrar senha"} title={ver ? "Ocultar senha" : "Mostrar senha"}
                className="absolute right-2 top-1/2 -translate-y-1/2 rounded-md p-1 text-slate-400 hover:text-slate-700">
                {ver ? <EyeOff size={16} /> : <Eye size={16} />}
              </button>
            </div>
          </label>
          {erro && <p role="alert" className="rounded-lg bg-red-50 px-3 py-2 text-sm text-red-700">{erro}</p>}
          <button className="w-full rounded-lg bg-emerald-700 py-2.5 text-sm font-semibold text-white hover:bg-emerald-800">Entrar</button>
        </form>
      </div>
    </div>
  );
}
