import { useState } from "react";
import { Pencil, Trash2, ClipboardCheck, ShieldCheck } from "lucide-react";
import { useVista } from "../hooks/useVista";
import { useAcao } from "../hooks/useAcao";
import { useForm } from "../hooks/useForm";
import { vw_lojas_admin, lista_areas_livres, pr_registar_loja, pr_apagar_loja, pr_registar_inspecao_loja, editar_user } from "../api";
import Formulario from "../componentes/Formulario";
import Campo from "../componentes/Campo";
import Tabela from "../componentes/Tabela";
import Selo from "../componentes/Selo";
import Modal from "../componentes/Modal";
import Aviso from "../componentes/Aviso";
import { input, botao, botaoSec, mini, miniPerigo } from "../estilos";
import { dataPT } from "../utils/formatos";

function EditarUser({ loja, onFechar }) {
  const { msg, correr } = useAcao();
  const [f, set] = useForm({ nome: loja.username, password: "" });
  const guardar = async (e) => {
    e.preventDefault();
    const r = await correr(() => editar_user({ user_id: loja.user_id, nome: f.nome, password: f.password }), "Utilizador actualizado.");
    if (r.ok) onFechar();
  };
  return (
    <Modal titulo={`Editar utilizador · Loja ${loja.loja_id}`} onFechar={onFechar}>
      <form onSubmit={guardar} className="space-y-4">
        <Campo label="Nome de utilizador"><input className={input} value={f.nome} onChange={set("nome")} autoFocus /></Campo>
        <Campo label="Nova password" dica="Deixe em branco para manter a actual. Mínimo de 6 caracteres."><input type="password" className={input} value={f.password} onChange={set("password")} /></Campo>
        <Aviso msg={msg} />
        <div className="grid grid-cols-2 gap-3"><button type="button" onClick={onFechar} className={botaoSec}>Cancelar</button><button className={botao}>Guardar</button></div>
      </form>
    </Modal>
  );
}

function Inspeccionar({ loja, onFechar }) {
  const { msg, correr } = useAcao();
  const [f, set] = useForm({ tipo: "Sanitaria", resultado: "Conforme", descricao: "" });
  const guardar = async (e) => {
    e.preventDefault();
    const r = await correr(() => pr_registar_inspecao_loja({ loja_id: loja.loja_id, ...f }), "Inspecção registada.");
    if (r.ok) onFechar();
  };
  return (
    <Modal titulo={`Registar inspecção · Loja ${loja.loja_id}`} onFechar={onFechar}>
      <form onSubmit={guardar} className="space-y-4">
        <Campo label="Tipo">
          <select className={input} value={f.tipo} onChange={set("tipo")}><option value="Sanitaria">Sanitária</option><option value="Conformidade">Conformidade</option></select>
        </Campo>
        <Campo label="Resultado">
          <select className={input} value={f.resultado} onChange={set("resultado")}><option value="Conforme">Conforme</option><option value="Nao conforme">Não conforme</option></select>
        </Campo>
        <Campo label="Ocorrência" dica={f.resultado === "Nao conforme" ? "Obrigatória quando o resultado é Não conforme." : "Opcional."}>
          <textarea className={input} rows={3} maxLength={100} value={f.descricao} onChange={set("descricao")} />
        </Campo>
        <Aviso msg={msg} />
        <div className="grid grid-cols-2 gap-3"><button type="button" onClick={onFechar} className={botaoSec}>Cancelar</button><button className={botao}>Registar</button></div>
      </form>
    </Modal>
  );
}

export default function Lojas({ onRegularidade }) {
  const lojas = useVista(() => vw_lojas_admin(), []);
  const livres = useVista(() => lista_areas_livres(), []);
  const { msg, correr } = useAcao();
  const apag = useAcao();
  const [filtro, setFiltro] = useState("Todas");
  const [busca, setBusca] = useState("");
  const [f, set, reset] = useForm({ nome: "", password: "", localizacao: "", novaLoc: "", area: "" });
  const [editar, setEditar] = useState(null);
  const [inspeccionar, setInspeccionar] = useState(null);
  const nova = f.localizacao === "__nova__";

  const registar = async (e) => {
    e.preventDefault();
    const localizacao = nova ? f.novaLoc.trim() : f.localizacao;
    const r = await correr(
      () => pr_registar_loja({ nome: f.nome, password: f.password, localizacao, area: nova ? Number(f.area) : null }),
      (id) => `Loja ${id} registada com o utilizador ${f.nome.trim()}.`,
    );
    if (r.ok) reset();
  };

  const apagar = (l) => {
    if (window.confirm(`Apagar a loja ${l.loja_id} (${l.localizacao}) e o utilizador ${l.username}?`))
      apag.correr(() => pr_apagar_loja({ loja_id: l.loja_id }), `Loja ${l.loja_id} e utilizador ${l.username} apagados.`);
  };

  const q = busca.trim().toLowerCase();
  const visiveis = lojas.filter((l) =>
    (filtro === "Todas" || l.estado === filtro) &&
    (!q || [l.username, l.localizacao].some((x) => (x ?? "").toLowerCase().includes(q))));

  return (
    <div className="grid gap-6 xl:grid-cols-3">
      <div className="space-y-4">
        <Formulario titulo="Registar loja + utilizador" onSubmit={registar} msg={msg}>
          <Campo label="Nome de utilizador (login)"><input className={input} maxLength={30} value={f.nome} onChange={set("nome")} /></Campo>
          <Campo label="Password" dica="Mínimo de 6 caracteres."><input type="password" className={input} value={f.password} onChange={set("password")} /></Campo>
          <Campo label="Localização">
            <select className={input} value={f.localizacao} onChange={set("localizacao")}>
              <option value="">Escolha…</option>
              {livres.map((a) => <option key={a.localizacao} value={a.localizacao}>{a.localizacao} ({a.area_ocupada} m²)</option>)}
              <option value="__nova__">+ Nova localização…</option>
            </select>
          </Campo>
          {nova && (
            <>
              <Campo label="Nome da nova localização" dica="Ex.: Frescos/Corredor C"><input className={input} value={f.novaLoc} onChange={set("novaLoc")} /></Campo>
              <Campo label="Área ocupada (m²)"><input type="number" min="0" step="0.5" className={input} value={f.area} onChange={set("area")} /></Campo>
            </>
          )}
          <button className={botao}>Registar loja</button>
        </Formulario>
      </div>

      <div className="space-y-4 xl:col-span-2">
        <div className="flex flex-wrap gap-3">
          <input aria-label="Pesquisar" placeholder="Pesquisar utilizador ou localização…" className={`${input} max-w-sm`} value={busca} onChange={(e) => setBusca(e.target.value)} />
          <select aria-label="Estado" className={`${input} max-w-[12rem]`} value={filtro} onChange={(e) => setFiltro(e.target.value)}>
            <option value="Todas">Todas as lojas</option>
            <option value="Verificada">Verificadas</option>
            <option value="Nao conforme">Não conformes</option>
            <option value="Sem inspecao">Sem inspecção</option>
          </select>
        </div>
        <Tabela
          colunas={["Loja", "Localização", "Área", "Utilizador", "Vendedores", "Estado", "Acções"]}
          vazio="Nenhuma loja encontrada."
          linhas={visiveis.map((l) => [
            l.loja_id,
            l.localizacao,
            `${l.area_ocupada} m²`,
            l.username,
            l.n_vendedores ? `${l.n_vendedores} vendedor(es)` : <span className="text-slate-400">sem vendedores</span>,
            <div className="space-y-1"><Selo>{l.estado}</Selo>{l.data_inspecao && <div className="text-xs text-slate-400">{dataPT(l.data_inspecao)}</div>}</div>,
            <div className="flex flex-wrap gap-1">
              <button className={mini} onClick={() => setEditar(l)}><Pencil size={12} /> Editar</button>
              <button className={mini} onClick={() => setInspeccionar(l)}><ClipboardCheck size={12} /> Inspeccionar</button>
              <button className={mini} onClick={() => onRegularidade(l.loja_id)}><ShieldCheck size={12} /> Regularidade</button>
              <button className={miniPerigo} onClick={() => apagar(l)}><Trash2 size={12} /> Apagar</button>
            </div>,
          ])}
        />
        <Aviso msg={apag.msg} />
      </div>

      {editar && <EditarUser loja={editar} onFechar={() => setEditar(null)} />}
      {inspeccionar && <Inspeccionar loja={inspeccionar} onFechar={() => setInspeccionar(null)} />}
    </div>
  );
}
