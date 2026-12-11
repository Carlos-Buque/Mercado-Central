import { useState } from "react";
import { Trash2 } from "lucide-react";
import { useVista } from "../hooks/useVista";
import { useAcao } from "../hooks/useAcao";
import { useForm } from "../hooks/useForm";
import { vw_estoque_loja, lista_categorias, pr_registar_produto, pr_apagar_produto } from "../api";
import Formulario from "../componentes/Formulario";
import Campo from "../componentes/Campo";
import Tabela from "../componentes/Tabela";
import Selo from "../componentes/Selo";
import Aviso from "../componentes/Aviso";
import { input, botao, miniPerigo } from "../estilos";
import { dataPT } from "../utils/formatos";

export default function Produtos({ lojaId }) {
  const [todos, setTodos] = useState(false);
  const [busca, setBusca] = useState("");
  const produtos = useVista(() => vw_estoque_loja(lojaId, todos), [lojaId, todos]);
  const categorias = useVista(() => lista_categorias(), []);
  const { msg, correr } = useAcao();
  const apag = useAcao();
  const [f, set, reset] = useForm({ descricao: "", local_fabrico: "", marca: "", peso: "", categoria_id: "", prazo_validade: "" });

  const registar = async (e) => {
    e.preventDefault();
    const r = await correr(() => pr_registar_produto({ ...f, peso: Number(f.peso), categoria_id: Number(f.categoria_id) }), (cod) => `Produto ${cod} registado. Registe agora a compra em “Movimentação de estoque”.`);
    if (r.ok) { reset(); setTodos(true); }
  };
  const apagar = (p) => {
    if (window.confirm(`Apagar o produto ${p.cod_produto} (${p.descricao})?`)) apag.correr(() => pr_apagar_produto({ cod_produto: p.cod_produto }), `Produto ${p.cod_produto} apagado.`);
  };
  const q = busca.trim().toLowerCase();
  const visiveis = produtos.filter((p) => !q || `${p.descricao} ${p.marca} ${p.tipo_categoria}`.toLowerCase().includes(q));

  return (
    <div className="grid gap-6 xl:grid-cols-3">
      <Formulario titulo="Registar produto" onSubmit={registar} msg={msg}>
        <Campo label="Descrição"><input className={input} maxLength={100} value={f.descricao} onChange={set("descricao")} /></Campo>
        <Campo label="Marca"><input className={input} maxLength={50} value={f.marca} onChange={set("marca")} /></Campo>
        <Campo label="Local de fabrico"><input className={input} value={f.local_fabrico} onChange={set("local_fabrico")} /></Campo>
        <div className="grid grid-cols-2 gap-3">
          <Campo label="Peso (kg)"><input type="number" min="0" step="0.01" className={input} value={f.peso} onChange={set("peso")} /></Campo>
          <Campo label="Prazo de validade"><input type="date" className={input} value={f.prazo_validade} onChange={set("prazo_validade")} /></Campo>
        </div>
        <Campo label="Categoria">
          <select className={input} value={f.categoria_id} onChange={set("categoria_id")}>
            <option value="">Escolha…</option>
            {categorias.map((c) => <option key={c.categoria_id} value={c.categoria_id}>{c.tipo_categoria}</option>)}
          </select>
        </Campo>
        <button className={botao}>Registar produto</button>
      </Formulario>

      <div className="space-y-4 xl:col-span-2">
        <div className="flex flex-wrap items-center gap-4">
          <input aria-label="Pesquisar" placeholder="Pesquisar produto, marca ou categoria…" className={`${input} max-w-sm`} value={busca} onChange={(e) => setBusca(e.target.value)} />
          <label className="flex items-center gap-2 text-sm text-slate-600"><input type="checkbox" checked={todos} onChange={(e) => setTodos(e.target.checked)} /> Mostrar todo o catálogo do mercado</label>
        </div>
        <Tabela
          colunas={["Cód.", "Produto", "Categoria", "Validade", "Stock da loja", "Inspecção", "Alerta", ""]}
          vazio="Esta loja ainda não tem produtos. Registe um produto e depois a compra."
          linhas={visiveis.map((p) => [
            p.cod_produto,
            <div>{p.descricao}<div className="text-xs font-normal text-slate-400">{p.marca}</div></div>,
            p.tipo_categoria,
            <div>{p.prazo_validade ? dataPT(p.prazo_validade) : "—"}<div><Selo>{p.estado_validade}</Selo></div></div>,
            <span title={`Entradas ${p.entradas} + recebidas ${p.recebidas} − enviadas ${p.enviadas} − perdas ${p.perdas} − vendas ${p.vendas}`} className={`text-base font-bold ${p.saldo <= 20 && p.na_loja ? "text-amber-600" : "text-slate-800"}`}>{p.saldo}</span>,
            <Selo>{p.resultado_inspecao ?? "Nao inspeccionado"}</Selo>,
            <Selo>{p.alerta}</Selo>,
            <button className={miniPerigo} onClick={() => apagar(p)}><Trash2 size={12} /> Apagar</button>,
          ])}
        />
        <Aviso msg={apag.msg} />
        <p className="text-xs text-slate-400">Stock da loja = entradas + transferências recebidas − transferências enviadas − perdas − vendas.</p>
      </div>
    </div>
  );
}
