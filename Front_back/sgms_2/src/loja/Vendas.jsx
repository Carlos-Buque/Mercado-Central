import { useState } from "react";
import { FileText, Pencil, Trash2 } from "lucide-react";
import { useVista } from "../hooks/useVista";
import { useAcao } from "../hooks/useAcao";
import { useForm } from "../hooks/useForm";
import { vendedores_da_loja, vw_estoque_loja, vw_transacao_total, vw_venda_detalhe, rel_fecho_dia, pr_iniciar_venda, pr_adicionar_item_venda, pr_remover_item_venda, pr_cancelar_venda } from "../api";
import Formulario from "../componentes/Formulario";
import Campo from "../componentes/Campo";
import Tabela from "../componentes/Tabela";
import Seccao from "../componentes/Seccao";
import Recibo from "../componentes/Recibo";
import Aviso from "../componentes/Aviso";
import { input, botao, botaoSec, botaoPerigo, mini, miniPerigo } from "../estilos";
import { mt, dataPT, horaPT } from "../utils/formatos";
import { hoje, dia } from "../utils/datas";

const semFecho = { n_vendas: 0, total: 0, itens: [], mais_vendido: null };

export default function Vendas({ lojaId }) {
  const vendedores = useVista(() => vendedores_da_loja(lojaId), [lojaId]);
  const estoque = useVista(() => vw_estoque_loja(lojaId), [lojaId]);
  const vendas = useVista(() => vw_transacao_total(lojaId), [lojaId]);
  const [aberta, setAberta] = useState(null);
  const itens = useVista(() => (aberta ? vw_venda_detalhe(aberta) : Promise.resolve([])), [aberta]);
  const [recibo, setRecibo] = useState(null);
  const [vendedor, setVendedor] = useState("");
  const [dataFecho, setDataFecho] = useState(hoje());
  const fecho = useVista(() => rel_fecho_dia(dataFecho, lojaId), [dataFecho, lojaId], semFecho);
  const { msg, correr, limpar } = useAcao();
  const [f, set, reset] = useForm({ cod_produto: "", quantidade: "1", preco: "" });

  const vendaAberta = vendas.find((t) => t.id_transacao === aberta);
  const vendiveis = estoque.filter((p) => p.saldo > 0 && p.estado_validade !== "Expirado");
  const podem = vendedores.filter((v) => v.licencas_validas > 0 && v.contrato_em_vigor !== false);
  const escolhido = vendedor || String(podem[0]?.id_vendedor ?? "");

  const iniciar = async () => {
    const r = await correr(() => pr_iniciar_venda({ id_vendedor: Number(escolhido) }), (id) => `Venda ${id} iniciada.`);
    if (r.ok) { setAberta(r.valor); reset(); }
  };
  const adicionar = async (e) => {
    e.preventDefault();
    const r = await correr(() => pr_adicionar_item_venda({ id_transacao: aberta, cod_produto: Number(f.cod_produto), quantidade: Number(f.quantidade), preco_unitario: Number(f.preco) }), "Item adicionado.");
    if (r.ok) reset();
  };
  const remover = (cod) => correr(() => pr_remover_item_venda({ id_transacao: aberta, cod_produto: cod }), "Item removido.");
  const cancelar = async () => {
    if (!window.confirm(`Cancelar a venda ${aberta}?`)) return;
    const r = await correr(() => pr_cancelar_venda({ id_transacao: aberta }), `Venda ${aberta} cancelada.`);
    if (r.ok) setAberta(null);
  };
  const concluir = () => {
    if (itens.length === 0) return correr(async () => { throw new Error("Adicione pelo menos um produto ou cancele a venda."); });
    limpar();
    setRecibo(aberta);
    setAberta(null);
  };

  return (
    <div className="space-y-6">
      {!aberta && (
        <Seccao titulo="Nova venda">
          {vendedores.length === 0 && <p className="text-sm text-red-600">A loja ainda não tem vendedores. Registe um no separador “Vendedores”.</p>}
          {vendedores.length > 0 && podem.length === 0 && <p className="text-sm text-red-600">Nenhum vendedor pode vender agora (sem licença válida ou com o contrato terminado).</p>}
          {podem.length > 0 && (
            <div className="flex flex-wrap items-end justify-between gap-4">
              <div className="w-full max-w-xs">
                <Campo label="Vendedor">
                  <select className={input} value={escolhido} onChange={(e) => setVendedor(e.target.value)}>
                    {podem.map((v) => <option key={v.id_vendedor} value={v.id_vendedor}>{v.nome}</option>)}
                  </select>
                </Campo>
              </div>
              <button onClick={iniciar} className={`${botao} sm:max-w-[12rem]`}>Iniciar venda</button>
            </div>
          )}
          <div className="mt-3"><Aviso msg={msg} /></div>
        </Seccao>
      )}

      {aberta && (
        <div className="grid gap-6 xl:grid-cols-3">
          <Formulario titulo={`Venda ${aberta} · adicionar produto`} onSubmit={adicionar} msg={msg}>
            <Campo label="Produto">
              <select className={input} value={f.cod_produto} onChange={set("cod_produto")}>
                <option value="">Escolha…</option>
                {vendiveis.map((p) => <option key={p.cod_produto} value={p.cod_produto}>{p.descricao} (stock {p.saldo})</option>)}
              </select>
            </Campo>
            <div className="grid grid-cols-2 gap-3">
              <Campo label="Quantidade"><input type="number" min="1" step="1" className={input} value={f.quantidade} onChange={set("quantidade")} /></Campo>
              <Campo label="Preço unitário (MT)"><input type="number" min="1" step="1" className={input} value={f.preco} onChange={set("preco")} /></Campo>
            </div>
            <button className={botao}>Adicionar à venda</button>
          </Formulario>

          <div className="space-y-4 xl:col-span-2">
            <Tabela
              colunas={["Produto", "Qtd.", "Preço", "Subtotal", ""]}
              vazio="Ainda não há itens nesta venda."
              linhas={itens.map((i) => [i.descricao, i.quantidade, mt(i.preco_unitario), mt(i.subtotal), <button className={miniPerigo} onClick={() => remover(i.cod_produto)}><Trash2 size={12} /> Remover</button>])}
            />
            <div className="flex flex-wrap items-center justify-between gap-3 rounded-2xl bg-emerald-50 px-5 py-4">
              <span className="text-sm text-emerald-800">Total da venda</span>
              <span className="text-2xl font-bold text-emerald-800">{mt(vendaAberta?.valor_total ?? 0)}</span>
            </div>
            <div className="grid gap-3 sm:grid-cols-3">
              <button onClick={concluir} className={botao}>Concluir e ver recibo</button>
              <button onClick={() => { setAberta(null); limpar(); }} className={botaoSec}>Guardar e sair</button>
              <button onClick={cancelar} className={botaoPerigo}>Cancelar venda</button>
            </div>
          </div>
        </div>
      )}

      <Seccao titulo="Fecho do dia" acao={<input type="date" aria-label="Dia do fecho" className={`${input} w-auto`} value={dataFecho} onChange={(e) => setDataFecho(e.target.value || hoje())} />}>
        <div className="grid gap-6 lg:grid-cols-3">
          <dl className="space-y-2 text-sm">
            <div className="flex justify-between"><dt className="text-slate-500">Vendas</dt><dd className="font-semibold text-slate-800">{fecho.n_vendas}</dd></div>
            <div className="flex justify-between"><dt className="text-slate-500">Total</dt><dd className="font-semibold text-slate-800">{mt(fecho.total)}</dd></div>
            <div className="flex justify-between"><dt className="text-slate-500">Mais vendido</dt><dd className="font-semibold text-slate-800">{fecho.mais_vendido ? `${fecho.mais_vendido.descricao} (${fecho.mais_vendido.qtd})` : "—"}</dd></div>
          </dl>
          <div className="lg:col-span-2">
            <Tabela colunas={["Produto", "Unidades", "Valor"]} vazio="Sem vendas neste dia." linhas={fecho.itens.map((i) => [i.descricao, i.qtd, mt(i.total)])} />
          </div>
        </div>
      </Seccao>

      <Seccao titulo="Transacções da loja">
        <Tabela
          colunas={["Venda", "Data", "Vendedor", "Itens", "Total", ""]}
          vazio="Ainda não há vendas."
          linhas={vendas.map((t) => [
            t.id_transacao, `${dataPT(t.data)} ${horaPT(t.data)}`, t.vendedor, t.n_itens, mt(t.valor_total),
            <div className="flex gap-1">
              <button className={mini} onClick={() => setRecibo(t.id_transacao)}><FileText size={12} /> Recibo</button>
              {dia(t.data) === hoje() && t.id_transacao !== aberta && <button className={mini} onClick={() => { setAberta(t.id_transacao); limpar(); }}><Pencil size={12} /> Editar</button>}
            </div>,
          ])}
        />
        <p className="mt-3 text-xs text-slate-400">Só as vendas do próprio dia podem ser alteradas ou canceladas.</p>
      </Seccao>

      {recibo && <Recibo id={recibo} onFechar={() => setRecibo(null)} />}
    </div>
  );
}
