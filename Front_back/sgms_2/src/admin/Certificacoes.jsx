import { useVista } from "../hooks/useVista";
import { useAcao } from "../hooks/useAcao";
import { useForm } from "../hooks/useForm";
import { lista_certificacoes, lista_fornecedores, vw_stock_produto, pr_registar_certificacao } from "../api";
import Formulario from "../componentes/Formulario";
import Campo from "../componentes/Campo";
import Tabela from "../componentes/Tabela";
import Selo from "../componentes/Selo";
import { input, botao } from "../estilos";
import { dataPT } from "../utils/formatos";
import { hoje } from "../utils/datas";

export default function Certificacoes() {
  const certs = useVista(() => lista_certificacoes(), []);
  const fornecedores = useVista(() => lista_fornecedores(), []);
  const produtos = useVista(() => vw_stock_produto(), []);
  const { msg, correr } = useAcao();
  const [f, set, reset] = useForm({ entidade: "", validade: "", nuit_id: "", cod_produto: "" });

  const registar = async (e) => {
    e.preventDefault();
    const r = await correr(() => pr_registar_certificacao(f), "Certificação registada.");
    if (r.ok) reset();
  };

  return (
    <div className="grid gap-6 xl:grid-cols-3">
      <Formulario titulo="Registar certificação" onSubmit={registar} msg={msg}>
        <Campo label="Entidade emissora"><input className={input} maxLength={50} value={f.entidade} onChange={set("entidade")} /></Campo>
        <Campo label="Validade"><input type="date" className={input} value={f.validade} onChange={set("validade")} /></Campo>
        <Campo label="Produto" dica="Indique o produto e/ou o fornecedor certificado.">
          <select className={input} value={f.cod_produto} onChange={set("cod_produto")}>
            <option value="">—</option>
            {produtos.map((p) => <option key={p.cod_produto} value={p.cod_produto}>{p.descricao}</option>)}
          </select>
        </Campo>
        <Campo label="Fornecedor">
          <select className={input} value={f.nuit_id} onChange={set("nuit_id")}>
            <option value="">—</option>
            {fornecedores.map((x) => <option key={x.nuit_id} value={x.nuit_id}>{x.nome}</option>)}
          </select>
        </Campo>
        <button className={botao}>Registar certificação</button>
      </Formulario>
      <div className="xl:col-span-2">
        <Tabela
          colunas={["Cód.", "Entidade", "Validade", "Fornecedor", "Produto"]}
          linhas={certs.map((c) => [c.certificacao_id, c.entidade_emissora, <span>{dataPT(c.validade)} <Selo>{c.validade < hoje() ? "Expirada" : "Valida"}</Selo></span>, c.fornecedor ?? "—", c.produto ?? "—"])}
        />
      </div>
    </div>
  );
}
