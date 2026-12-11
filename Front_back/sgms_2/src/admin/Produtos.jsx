import { useState } from "react";
import { useVista } from "../hooks/useVista";
import { useAcao } from "../hooks/useAcao";
import { useForm } from "../hooks/useForm";
import { vw_produtos_inspeccao, lista_categorias, lista_lojas, pr_registar_categoria, pr_registar_subcategoria } from "../api";
import Formulario from "../componentes/Formulario";
import Campo from "../componentes/Campo";
import Tabela from "../componentes/Tabela";
import Selo from "../componentes/Selo";
import Abas from "../componentes/Abas";
import { input, botao } from "../estilos";
import { dataPT } from "../utils/formatos";

// O administrador so CONSULTA o estado de inspecção dos produtos de cada loja.
function Inspeccoes() {
  const prods = useVista(() => vw_produtos_inspeccao(), []);
  const lojas = useVista(() => lista_lojas(), []);
  const [loja, setLoja] = useState("");
  const [estado, setEstado] = useState("");

  const visiveis = prods.filter((p) => p.lojas.length > 0
    && (!loja || p.lojas.includes(Number(loja)))
    && (!estado || (estado === "Nao inspeccionado" ? !p.resultado_inspecao : estado === "Expirado" ? p.estado_validade === "Expirado" : p.resultado_inspecao === estado)));

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap gap-3">
        <select aria-label="Loja" className={`${input} max-w-[14rem]`} value={loja} onChange={(e) => setLoja(e.target.value)}>
          <option value="">Todas as lojas</option>
          {lojas.map((l) => <option key={l.loja_id} value={l.loja_id}>Loja {l.loja_id} · {l.localizacao}</option>)}
        </select>
        <select aria-label="Estado" className={`${input} max-w-[14rem]`} value={estado} onChange={(e) => setEstado(e.target.value)}>
          <option value="">Todos os estados</option>
          <option value="Conforme">Conformes</option>
          <option value="Nao conforme">Não conformes</option>
          <option value="Nao inspeccionado">Por inspeccionar</option>
          <option value="Expirado">Expirados</option>
        </select>
      </div>
      <Tabela
        colunas={["Cód.", "Produto", "Categoria", "Loja(s)", "Validade", "Inspecção", "Data", "Ocorrência"]}
        vazio="Nenhum produto encontrado."
        linhas={visiveis.map((p) => [
          p.cod_produto,
          <div>{p.descricao}<div className="text-xs font-normal text-slate-400">{p.marca}</div></div>,
          p.tipo_categoria,
          p.lojas.map((l) => `Loja ${l}`).join(", "),
          <div>{p.prazo_validade ? dataPT(p.prazo_validade) : "—"}<div><Selo>{p.estado_validade}</Selo></div></div>,
          <Selo>{p.resultado_inspecao ?? "Nao inspeccionado"}</Selo>,
          dataPT(p.data_inspecao),
          p.observacao ?? "—",
        ])}
      />
    </div>
  );
}

function Categorias() {
  const categorias = useVista(() => lista_categorias(), []);
  const c1 = useAcao();
  const c2 = useAcao();
  const [nome, setNome] = useState("");
  const [f, set, reset] = useForm({ tipo: "", categoria_id: "" });

  const novaCat = async (e) => {
    e.preventDefault();
    const r = await c1.correr(() => pr_registar_categoria({ tipo_categoria: nome }), "Categoria registada.");
    if (r.ok) setNome("");
  };
  const novaSub = async (e) => {
    e.preventDefault();
    const r = await c2.correr(() => pr_registar_subcategoria({ tipo_subcategoria: f.tipo, categoria_id: Number(f.categoria_id) }), "Subcategoria registada.");
    if (r.ok) reset();
  };

  return (
    <div className="grid gap-6 xl:grid-cols-3">
      <div className="space-y-6">
        <Formulario titulo="Nova categoria" onSubmit={novaCat} msg={c1.msg}>
          <Campo label="Nome"><input className={input} value={nome} onChange={(e) => setNome(e.target.value)} /></Campo>
          <button className={botao}>Registar categoria</button>
        </Formulario>
        <Formulario titulo="Nova subcategoria" onSubmit={novaSub} msg={c2.msg}>
          <Campo label="Categoria">
            <select className={input} value={f.categoria_id} onChange={set("categoria_id")}>
              <option value="">Escolha…</option>
              {categorias.map((c) => <option key={c.categoria_id} value={c.categoria_id}>{c.tipo_categoria}</option>)}
            </select>
          </Campo>
          <Campo label="Nome"><input className={input} value={f.tipo} onChange={set("tipo")} /></Campo>
          <button className={botao}>Registar subcategoria</button>
        </Formulario>
      </div>
      <div className="xl:col-span-2">
        <Tabela colunas={["Cód.", "Categoria", "Subcategorias"]} linhas={categorias.map((c) => [c.categoria_id, c.tipo_categoria, c.subcategorias.length ? c.subcategorias.map((s) => s.tipo_subcategoria).join(", ") : <span className="text-slate-400">—</span>])} />
      </div>
    </div>
  );
}

export default function Produtos() {
  const [aba, setAba] = useState("inspeccoes");
  return (
    <>
      <Abas itens={[{ id: "inspeccoes", nome: "Inspecção dos produtos" }, { id: "categorias", nome: "Categorias do mercado" }]} atual={aba} onMudar={setAba} />
      {aba === "inspeccoes" ? <Inspeccoes /> : <Categorias />}
    </>
  );
}
