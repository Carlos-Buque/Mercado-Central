import { useAuth } from "../contexto/contextos";
import { useAcao } from "../hooks/useAcao";
import { useForm } from "../hooks/useForm";
import { pr_mudar_password } from "../api";
import { input, botao, botaoSec } from "../estilos";
import Modal from "./Modal";
import Campo from "./Campo";
import Aviso from "./Aviso";

export default function AlterarPassword({ onFechar }) {
  const { utilizador } = useAuth();
  const { msg, correr } = useAcao();
  const [f, set, reset] = useForm({ antiga: "", nova: "", repetir: "" });

  const guardar = async (e) => {
    e.preventDefault();
    if (f.nova !== f.repetir) return correr(async () => { throw new Error("As duas passwords novas não coincidem."); });
    const r = await correr(() => pr_mudar_password({ user_id: utilizador.user_id, password_antiga: f.antiga, password_nova: f.nova }), "Password alterada.");
    if (r.ok) reset();
  };

  return (
    <Modal titulo="Alterar password" onFechar={onFechar}>
      <form onSubmit={guardar} className="space-y-4">
        <Campo label="Password actual"><input type="password" className={input} value={f.antiga} onChange={set("antiga")} autoFocus /></Campo>
        <Campo label="Nova password" dica="Mínimo de 6 caracteres."><input type="password" className={input} value={f.nova} onChange={set("nova")} /></Campo>
        <Campo label="Repetir nova password"><input type="password" className={input} value={f.repetir} onChange={set("repetir")} /></Campo>
        <Aviso msg={msg} />
        <div className="grid grid-cols-2 gap-3">
          <button type="button" onClick={onFechar} className={botaoSec}>Fechar</button>
          <button className={botao}>Guardar</button>
        </div>
      </form>
    </Modal>
  );
}
