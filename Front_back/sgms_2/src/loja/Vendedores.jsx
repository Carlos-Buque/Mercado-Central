import { useState } from "react";
import { RefreshCw, Trash2, Plus, MapPin, Clock, X, Settings2 } from "lucide-react";
import { useVista } from "../hooks/useVista";
import { useAcao } from "../hooks/useAcao";
import { useForm } from "../hooks/useForm";
import {
  vendedores_da_loja, pr_registar_vendedor, pr_apagar_vendedor, pr_registar_licenca, pr_registar_rota, pr_apagar_rota,
  pr_adicionar_horario_rota, pr_adicionar_ponto_venda, pr_remover_ponto_venda, diasParaExpirar,
} from "../api";
import Campo from "../componentes/Campo";
import Tabela from "../componentes/Tabela";
import Seccao from "../componentes/Seccao";
import Selo from "../componentes/Selo";
import Aviso from "../componentes/Aviso";
import Modal from "../componentes/Modal";
import Formulario from "../componentes/Formulario";
import RenovarLicenca from "../componentes/RenovarLicenca";
import { input, botao, botaoSec, mini, miniPerigo } from "../estilos";
import { dataPT, rotulo } from "../utils/formatos";

const DIAS = ["Segunda", "Terca", "Quarta", "Quinta", "Sexta", "Sabado", "Domingo"];

function NovoVendedor({ lojaId, onFechar, onCriado }) {
  const { msg, correr } = useAcao();
  const [f, set] = useForm({
    tipo_vendedor: "Fixo", nome: "", nuit: "", data_nascimento: "", bairro: "", nr_casa: "",
    nr_alvara: "", alvara_emissao: "", alvara_validade: "", data_inicio: "", data_fim: "",
  });
  const guardar = async (e) => {
    e.preventDefault();
    const r = await correr(() => pr_registar_vendedor({ loja_id: lojaId, ...f }), "Vendedor registado.");
    if (r.ok) { onCriado(r.valor); onFechar(); }
  };
  return (
    <Modal titulo="Registar vendedor" onFechar={onFechar} largo>
      <form onSubmit={guardar} className="space-y-4">
        <p className="text-sm text-slate-500">Depois de registar o vendedor, adicione a respectiva licença: sem licença válida não pode vender.</p>
        <div className="grid gap-4 sm:grid-cols-2">
          <Campo label="Tipo">
            <select className={input} value={f.tipo_vendedor} onChange={set("tipo_vendedor")}><option value="Fixo">Fixo</option><option value="Temporario">Temporário</option><option value="Ambulante">Ambulante</option></select>
          </Campo>
          <Campo label="Nome"><input className={input} maxLength={50} value={f.nome} onChange={set("nome")} autoFocus /></Campo>
          <Campo label="NUIT" dica="9 dígitos."><input className={input} inputMode="numeric" maxLength={9} value={f.nuit} onChange={set("nuit")} /></Campo>
          <Campo label="Data de nascimento"><input type="date" className={input} value={f.data_nascimento} onChange={set("data_nascimento")} /></Campo>
          <Campo label="Bairro"><input className={input} maxLength={50} value={f.bairro} onChange={set("bairro")} /></Campo>
          <Campo label="Nº da casa"><input className={input} maxLength={10} value={f.nr_casa} onChange={set("nr_casa")} /></Campo>
          <Campo label="Nº do alvará"><input className={input} maxLength={20} value={f.nr_alvara} onChange={set("nr_alvara")} /></Campo>
          <div className="grid grid-cols-2 gap-3">
            <Campo label="Alvará: emissão"><input type="date" className={input} value={f.alvara_emissao} onChange={set("alvara_emissao")} /></Campo>
            <Campo label="Alvará: validade"><input type="date" className={input} value={f.alvara_validade} onChange={set("alvara_validade")} /></Campo>
          </div>
          {f.tipo_vendedor === "Temporario" && (
            <>
              <Campo label="Contrato: início"><input type="date" className={input} value={f.data_inicio} onChange={set("data_inicio")} /></Campo>
              <Campo label="Contrato: fim"><input type="date" className={input} value={f.data_fim} onChange={set("data_fim")} /></Campo>
            </>
          )}
        </div>
        <Aviso msg={msg} />
        <div className="grid grid-cols-2 gap-3"><button type="button" onClick={onFechar} className={botaoSec}>Cancelar</button><button className={botao}>Registar vendedor</button></div>
      </form>
    </Modal>
  );
}

function Licencas({ vendedor }) {
  const { msg, correr } = useAcao();
  const [f, set, reset] = useForm({ tipo: "Ocupacao", emissao: "", validade: "" });
  const [renovar, setRenovar] = useState(null);
  const guardar = async (e) => {
    e.preventDefault();
    const r = await correr(() => pr_registar_licenca({ id_vendedor: vendedor.id_vendedor, ...f }), (n) => `Licença ${n} registada.`);
    if (r.ok) reset();
  };
  return (
    <div className="grid gap-6 xl:grid-cols-3">
      <Formulario titulo="Registar licença" onSubmit={guardar} msg={msg}>
        <Campo label="Tipo"><select className={input} value={f.tipo} onChange={set("tipo")}><option value="Ocupacao">Ocupação de espaço</option><option value="Sanitaria">Sanitária</option><option value="Comercial">Comercial</option></select></Campo>
        <Campo label="Emissão"><input type="date" className={input} value={f.emissao} onChange={set("emissao")} /></Campo>
        <Campo label="Validade"><input type="date" className={input} value={f.validade} onChange={set("validade")} /></Campo>
        <button className={botao}>Registar licença</button>
      </Formulario>
      <div className="xl:col-span-2">
        <Tabela
          colunas={["Licença", "Tipo", "Emissão", "Validade", "Estado", ""]}
          vazio="Este vendedor ainda não tem licenças."
          linhas={vendedor.licencas.map((l) => {
            const d = diasParaExpirar(l.data_validade);
            return [l.num_licenca, rotulo(l.tipo), dataPT(l.data_emissao), dataPT(l.data_validade),
              <div><Selo>{l.estado}</Selo><div className="text-xs text-slate-400">{d < 0 ? `há ${-d} dias` : `em ${d} dias`}</div></div>,
              <button className={mini} onClick={() => setRenovar(l)}><RefreshCw size={12} /> Renovar</button>];
          })}
        />
      </div>
      {renovar && <RenovarLicenca licenca={renovar} onFechar={() => setRenovar(null)} />}
    </div>
  );
}

function Rota({ rota }) {
  const h = useAcao();
  const p = useAcao();
  const r = useAcao();
  const [fh, setH, resetH] = useForm({ dia: "Segunda", inicio: "", fim: "" });
  const [ponto, setPonto] = useState("");

  const addHorario = async (e) => {
    e.preventDefault();
    const x = await h.correr(() => pr_adicionar_horario_rota({ rota_id: rota.rota_id, dia: fh.dia, inicio: fh.inicio, fim: fh.fim }), "Horário adicionado.");
    if (x.ok) resetH();
  };
  const addPonto = async (e) => {
    e.preventDefault();
    const x = await p.correr(() => pr_adicionar_ponto_venda({ rota_id: rota.rota_id, localizacao: ponto }), "Ponto de venda adicionado.");
    if (x.ok) setPonto("");
  };
  const apagar = () => {
    if (window.confirm(`Apagar a rota ${rota.rota_id} com os seus horários e pontos de venda?`)) r.correr(() => pr_apagar_rota({ rota_id: rota.rota_id }), "Rota apagada.");
  };

  return (
    <Seccao titulo={`Rota ${rota.rota_id}`} acao={<button className={miniPerigo} onClick={apagar}><Trash2 size={12} /> Apagar rota</button>}>
      <div className="grid gap-6 md:grid-cols-2">
        <div className="space-y-3">
          <h4 className="text-sm font-semibold text-slate-700">Horários</h4>
          <ul className="space-y-1 text-sm text-slate-600">
            {rota.horarios.length === 0 && <li className="text-slate-400">Sem horários.</li>}
            {rota.horarios.map((x) => <li key={x.dia + x.inicio} className="flex items-center gap-2"><Clock size={14} className="text-slate-400" /> {rotulo(x.dia)} · {x.inicio}–{x.fim}</li>)}
          </ul>
          <form onSubmit={addHorario} className="grid grid-cols-3 gap-2">
            <select aria-label="Dia" className={input} value={fh.dia} onChange={setH("dia")}>{DIAS.map((d) => <option key={d} value={d}>{rotulo(d)}</option>)}</select>
            <input aria-label="Início" type="time" className={input} value={fh.inicio} onChange={setH("inicio")} />
            <input aria-label="Fim" type="time" className={input} value={fh.fim} onChange={setH("fim")} />
            <button className={`${mini} col-span-3 justify-center py-2`}><Plus size={12} /> Adicionar horário</button>
          </form>
          <Aviso msg={h.msg} />
        </div>
        <div className="space-y-3">
          <h4 className="text-sm font-semibold text-slate-700">Pontos de venda</h4>
          <ul className="space-y-1 text-sm text-slate-600">
            {rota.pontos.length === 0 && <li className="text-slate-400">Sem pontos de venda.</li>}
            {rota.pontos.map((x) => (
              <li key={x.ponto_id} className="flex items-center justify-between gap-2">
                <span className="flex items-center gap-2"><MapPin size={14} className="text-emerald-600" /> {x.localizacao}</span>
                <button aria-label={`Remover ${x.localizacao}`} className="text-slate-300 hover:text-red-600" onClick={() => p.correr(() => pr_remover_ponto_venda({ ponto_id: x.ponto_id }), "Ponto removido.")}><X size={14} /></button>
              </li>
            ))}
          </ul>
          <form onSubmit={addPonto} className="flex gap-2">
            <input aria-label="Novo ponto" placeholder="Novo ponto de venda" className={input} value={ponto} onChange={(e) => setPonto(e.target.value)} />
            <button className={`${mini} py-2`}><Plus size={12} /> Adicionar</button>
          </form>
          <Aviso msg={p.msg} />
        </div>
      </div>
      <div className="mt-3"><Aviso msg={r.msg} /></div>
    </Seccao>
  );
}

function Gestao({ vendedor }) {
  const rota = useAcao();
  return (
    <div className="space-y-6">
      <Seccao titulo={vendedor.nome} acao={<Selo>{vendedor.tipo_vendedor}</Selo>}>
        <dl className="grid gap-x-6 gap-y-2 text-sm sm:grid-cols-2 lg:grid-cols-4">
          <div><dt className="text-slate-500">NUIT</dt><dd className="font-medium text-slate-800">{vendedor.nuit}</dd></div>
          <div><dt className="text-slate-500">Nascimento</dt><dd className="font-medium text-slate-800">{dataPT(vendedor.data_nascimento)}</dd></div>
          <div><dt className="text-slate-500">Morada</dt><dd className="font-medium text-slate-800">{vendedor.bairro}, casa {vendedor.nr_casa}</dd></div>
          <div><dt className="text-slate-500">Alvará</dt><dd className="font-medium text-slate-800">{vendedor.nr_alvara} · até {dataPT(vendedor.alvara_validade)}</dd></div>
          {vendedor.contrato && <div><dt className="text-slate-500">Contrato</dt><dd className="font-medium text-slate-800">{dataPT(vendedor.contrato.data_inicio)} → {dataPT(vendedor.contrato.data_fim)}</dd></div>}
        </dl>
      </Seccao>
      <Licencas vendedor={vendedor} />
      {vendedor.tipo_vendedor === "Ambulante" && (
        <div className="space-y-4">
          <div className="flex items-center justify-between">
            <h3 className="text-lg font-semibold text-slate-800">Rotas de {vendedor.nome}</h3>
            <button className={mini} onClick={() => rota.correr(() => pr_registar_rota({ id_vendedor: vendedor.id_vendedor }), (id) => `Rota ${id} criada.`)}><Plus size={12} /> Nova rota</button>
          </div>
          <Aviso msg={rota.msg} />
          {vendedor.rotas.length === 0 && <p className="text-sm text-slate-400">Ainda não há rotas.</p>}
          {vendedor.rotas.map((r) => <Rota key={r.rota_id} rota={r} />)}
        </div>
      )}
    </div>
  );
}

export default function Vendedores({ lojaId }) {
  const fichas = useVista(() => vendedores_da_loja(lojaId), [lojaId]);
  const { msg, correr } = useAcao();
  const [novo, setNovo] = useState(false);
  const [sel, setSel] = useState(null);
  const escolhido = fichas.find((v) => v.id_vendedor === sel);

  const despedir = async (v) => {
    if (!window.confirm(`Despedir ${v.nome}? O vendedor, as licenças e as rotas serão apagados.`)) return;
    const r = await correr(() => pr_apagar_vendedor({ id_vendedor: v.id_vendedor }), `${v.nome} foi despedido.`);
    if (r.ok && sel === v.id_vendedor) setSel(null);
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <p className="text-sm text-slate-500">Os vendedores desta loja. Só quem tem licença válida pode vender.</p>
        <button onClick={() => setNovo(true)} className="flex items-center gap-2 rounded-lg bg-emerald-700 px-4 py-2 text-sm font-semibold text-white hover:bg-emerald-800"><Plus size={16} /> Novo vendedor</button>
      </div>

      <Tabela
        colunas={["Nome", "Tipo", "NUIT", "Licenças válidas", "Situação", ""]}
        vazio="Esta loja ainda não tem vendedores."
        linhas={fichas.map((v) => [
          v.nome, <Selo>{v.tipo_vendedor}</Selo>, v.nuit, `${v.licencas_validas} / ${v.licencas.length}`,
          v.licencas_validas === 0 ? <Selo tom="vermelho">Sem licença válida</Selo> : v.contrato_em_vigor === false ? <Selo tom="vermelho">Contrato terminado</Selo> : <Selo tom="verde">Pode vender</Selo>,
          <div className="flex gap-1">
            <button className={mini} onClick={() => setSel(v.id_vendedor)}><Settings2 size={12} /> Gerir</button>
            <button className={miniPerigo} onClick={() => despedir(v)}><Trash2 size={12} /> Despedir</button>
          </div>,
        ])}
      />
      <Aviso msg={msg} />

      {escolhido && <Gestao vendedor={escolhido} />}
      {novo && <NovoVendedor lojaId={lojaId} onFechar={() => setNovo(false)} onCriado={(id) => setSel(id)} />}
    </div>
  );
}
