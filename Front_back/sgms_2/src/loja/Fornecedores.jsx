import { useState } from "react";
import { Phone, Trash2 } from "lucide-react";
import { useVista } from "../hooks/useVista";
import { useAcao } from "../hooks/useAcao";
import { useForm } from "../hooks/useForm";
import { lista_fornecedores, lista_certificacoes, vw_movimentos_loja, pr_registar_fornecedor, pr_adicionar_contacto_fornecedor, pr_apagar_fornecedor, diasParaExpirar } from "../api";
import Formulario from "../componentes/Formulario";
import Campo from "../componentes/Campo";
import Tabela from "../componentes/Tabela";
import Selo from "../componentes/Selo";
import Abas from "../componentes/Abas";
import Modal from "../componentes/Modal";
import Aviso from "../componentes/Aviso";
import { input, botao, botaoSec, mini, miniPerigo } from "../estilos";
import { dataPT } from "../utils/formatos";

function NovoContacto({ fornecedor, onFechar }) {
  const { msg, correr } = useAcao();
  const [tel, setTel] = useState("");
  const guardar = async (e) => {
    e.preventDefault();
    const r = await correr(() => pr_adicionar_contacto_fornecedor({ nuit_id: fornecedor.nuit_id, telefone: tel }), "Contacto adicionado.");
    if (r.ok) onFechar();
  };
  return (
    <Modal titulo={`Novo contacto · ${fornecedor.nome}`} onFechar={onFechar}>
      <form onSubmit={guardar} className="space-y-4">
        <Campo label="Telefone" dica="9 dígitos."><input className={input} inputMode="numeric" maxLength={9} value={tel} onChange={(e) => setTel(e.target.value)} autoFocus /></Campo>
        <Aviso msg={msg} />
        <div className="grid grid-cols-2 gap-3"><button type="button" onClick={onFechar} className={botaoSec}>Cancelar</button><button className={botao}>Adicionar</button></div>
      </form>
    </Modal>
  );
}

function ListaFornecedores({ lojaId }) {
  const fornecedores = useVista(() => lista_fornecedores(), []);
  const movs = useVista(() => vw_movimentos_loja(lojaId), [lojaId]);
  const { msg, correr } = useAcao();
  const apag = useAcao();
  const [f, set, reset] = useForm({ nuit_id: "", nome: "", telefone: "" });
  const [contacto, setContacto] = useState(null);

  const registar = async (e) => {
    e.preventDefault();
    const r = await correr(() => pr_registar_fornecedor(f), "Fornecedor registado.");
    if (r.ok) reset();
  };
  const apagar = (x) => {
    if (window.confirm(`Apagar o fornecedor ${x.nome}?`)) apag.correr(() => pr_apagar_fornecedor({ nuit_id: x.nuit_id }), "Fornecedor apagado.");
  };

  return (
    <div className="grid gap-6 xl:grid-cols-3">
      <Formulario titulo="Registar fornecedor" onSubmit={registar} msg={msg}>
        <Campo label="NUIT" dica="9 dígitos."><input className={input} inputMode="numeric" maxLength={9} value={f.nuit_id} onChange={set("nuit_id")} /></Campo>
        <Campo label="Nome"><input className={input} maxLength={50} value={f.nome} onChange={set("nome")} /></Campo>
        <Campo label="Telefone" dica="9 dígitos."><input className={input} inputMode="numeric" maxLength={9} value={f.telefone} onChange={set("telefone")} /></Campo>
        <button className={botao}>Registar fornecedor</button>
      </Formulario>
      <div className="space-y-3 xl:col-span-2">
        <Tabela
          colunas={["NUIT", "Nome", "Contactos", "Compras desta loja", "Certificações", ""]}
          linhas={fornecedores.map((x) => [
            x.nuit_id, x.nome, x.telefones.join(" · "), movs.filter((m) => m.tipo === "Entrada" && m.nuit_id === x.nuit_id).length, x.n_certificacoes,
            <div className="flex gap-1">
              <button className={mini} onClick={() => setContacto(x)}><Phone size={12} /> Contacto</button>
              <button className={miniPerigo} onClick={() => apagar(x)}><Trash2 size={12} /> Apagar</button>
            </div>,
          ])}
        />
        <Aviso msg={apag.msg} />
      </div>
      {contacto && <NovoContacto fornecedor={contacto} onFechar={() => setContacto(null)} />}
    </div>
  );
}

function Certificacoes() {
  const certs = useVista(() => lista_certificacoes(), []);
  return (
    <>
      <p className="mb-4 text-sm text-slate-500">As certificações são registadas pelo administrador. Aqui pode consultar as entidades e as datas de validade.</p>
      <Tabela
        colunas={["Cód.", "Entidade", "Validade", "Estado", "Fornecedor", "Produto"]}
        linhas={certs.map((c) => {
          const dias = diasParaExpirar(c.validade);
          return [
            c.certificacao_id,
            c.entidade_emissora,
            dataPT(c.validade),
            dias < 0 ? <Selo>Expirada</Selo> : <span><Selo>Valida</Selo> <span className="text-xs text-slate-500">expira em {dias} dia(s)</span></span>,
            c.fornecedor ?? "—",
            c.produto ?? "—",
          ];
        })}
      />
    </>
  );
}

export default function Fornecedores({ lojaId }) {
  const [aba, setAba] = useState("fornecedores");
  return (
    <>
      <Abas itens={[{ id: "fornecedores", nome: "Fornecedores" }, { id: "certificacoes", nome: "Certificações" }]} atual={aba} onMudar={setAba} />
      {aba === "fornecedores" ? <ListaFornecedores lojaId={lojaId} /> : <Certificacoes />}
    </>
  );
}
