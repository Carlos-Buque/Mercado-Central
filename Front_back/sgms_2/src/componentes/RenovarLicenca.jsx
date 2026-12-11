import { useState } from "react";
import { useAcao } from "../hooks/useAcao";
import { pr_renovar_licenca } from "../api";
import Modal from "./Modal";
import Campo from "./Campo";
import Aviso from "./Aviso";
import { input, botao, botaoSec } from "../estilos";
import { dataPT } from "../utils/formatos";

export default function RenovarLicenca({ licenca, onFechar }) {
  const { msg, correr } = useAcao();
  const [data, setData] = useState("");
  const guardar = async (e) => {
    e.preventDefault();
    const r = await correr(() => pr_renovar_licenca({ num_licenca: licenca.num_licenca, nova_validade: data }), "Licença renovada.");
    if (r.ok) onFechar();
  };
  return (
    <Modal titulo={`Renovar licença ${licenca.num_licenca}`} onFechar={onFechar}>
      <form onSubmit={guardar} className="space-y-4">
        <p className="text-sm text-slate-500">Validade actual: <b>{dataPT(licenca.data_validade)}</b></p>
        <Campo label="Nova validade"><input type="date" className={input} value={data} onChange={(e) => setData(e.target.value)} autoFocus /></Campo>
        <Aviso msg={msg} />
        <div className="grid grid-cols-2 gap-3"><button type="button" onClick={onFechar} className={botaoSec}>Cancelar</button><button className={botao}>Renovar</button></div>
      </form>
    </Modal>
  );
}
