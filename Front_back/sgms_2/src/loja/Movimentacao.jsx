import { useState } from "react";
import { PackagePlus, PackageMinus, ArrowLeftRight, ShoppingCart } from "lucide-react";
import { useVista } from "../hooks/useVista";
import { useAcao } from "../hooks/useAcao";
import { useForm } from "../hooks/useForm";
import { vw_movimentos_loja, vw_estoque_loja, lista_fornecedores, lista_lojas, pr_registar_compra_fornecedor, pr_registar_perda, pr_transferir_estoque } from "../api";
import Formulario from "../componentes/Formulario";
import Campo from "../componentes/Campo";
import Tabela from "../componentes/Tabela";
import Abas from "../componentes/Abas";
import Selo from "../componentes/Selo";
import Estatistica from "../componentes/Estatistica";
import { input, botao } from "../estilos";
import { dataPT, horaPT } from "../utils/formatos";

const TITULOS = { compra: "Compra a fornecedor", perda: "Registar perda", transferencia: "Transferir para outra loja" };

export default function Movimentacao({ lojaId }) {
  const movs = useVista(() => vw_movimentos_loja(lojaId), [lojaId]);
  const estoque = useVista(() => vw_estoque_loja(lojaId, true), [lojaId]);
  const fornecedores = useVista(() => lista_fornecedores(), []);
  const lojas = useVista(() => lista_lojas(), []);
  const { msg, correr, limpar } = useAcao();
  const [aba, setAba] = useState("compra");
  const [vista, setVista] = useState("historico");
  const [filtro, setFiltro] = useState("");
  const [f, set, reset] = useForm({ nuit_id: "", cod_produto: "", quantidade: "", destino: "" });

  const mudar = (a) => { setAba(a); limpar(); reset(); };
  const nomeLoja = (id) => { const l = lojas.find((x) => x.loja_id === id); return l ? `Loja ${id} · ${l.localizacao}` : `Loja ${id}`; };
  const nomeForn = (nuit) => fornecedores.find((x) => x.nuit_id === nuit)?.nome ?? nuit;

  const prod = estoque.find((p) => p.cod_produto === Number(f.cod_produto));
  const qtd = Number(f.quantidade) || 0;
  const depois = prod ? prod.saldo + (aba === "compra" ? qtd : -qtd) : null;
  const opcoes = aba === "compra" ? estoque : estoque.filter((p) => p.saldo > 0);

  const submeter = async (e) => {
    e.preventDefault();
    const nome = prod?.descricao ?? "produto";
    let r;
    if (aba === "compra") r = await correr(() => pr_registar_compra_fornecedor({ nuit_id: Number(f.nuit_id), cod_produto: Number(f.cod_produto), quantidade: qtd, loja_id: lojaId }), `Entrada registada: +${qtd} un. de ${nome}.`);
    else if (aba === "perda") r = await correr(() => pr_registar_perda({ cod_produto: Number(f.cod_produto), loja_id: lojaId, quantidade: qtd }), `Perda registada: −${qtd} un. de ${nome}.`);
    else r = await correr(() => pr_transferir_estoque({ loja_origem: lojaId, loja_destino: Number(f.destino), cod_produto: Number(f.cod_produto), quantidade: qtd }), `Transferência registada: ${qtd} un. de ${nome} enviadas.`);
    if (r.ok) reset();
  };

  const soma = (fn) => movs.filter(fn).reduce((s, m) => s + m.quantidade, 0);
  const visiveis = movs.filter((m) => !filtro || (filtro === "Enviada" ? m.tipo === "Transferencia" && m.sentido < 0 : filtro === "Recebida" ? m.tipo === "Transferencia" && m.sentido > 0 : m.tipo === filtro));

  const etiqueta = (m) => (m.tipo === "Transferencia" ? <Selo tom="azul">{m.sentido > 0 ? "Transferência recebida" : "Transferência enviada"}</Selo> : <Selo>{m.tipo}</Selo>);
  const detalhe = (m) => {
    if (m.tipo === "Entrada") return `Comprado ao fornecedor ${nomeForn(m.nuit_id)}`;
    if (m.tipo === "Perda") return "Produto perdido (estragado, expirado ou roubado)";
    if (m.tipo === "Venda") return `Venda ${m.id_transacao}`;
    return m.sentido > 0 ? `Recebido de ${nomeLoja(m.loja_origem_id)}` : `Enviado para ${nomeLoja(m.loja_destino_id)}`;
  };

  return (
    <div className="space-y-6">
      <div className="grid grid-cols-2 gap-4 xl:grid-cols-4">
        <Estatistica icone={PackagePlus} titulo="Entradas" valor={soma((m) => m.tipo === "Entrada")} detalhe="unidades compradas" />
        <Estatistica icone={ShoppingCart} titulo="Vendidas" valor={soma((m) => m.tipo === "Venda")} detalhe="unidades" tom="azul" />
        <Estatistica icone={PackageMinus} titulo="Perdas" valor={soma((m) => m.tipo === "Perda")} detalhe="unidades" tom={soma((m) => m.tipo === "Perda") ? "amarelo" : "cinza"} />
        <Estatistica icone={ArrowLeftRight} titulo="Transferências" valor={`+${soma((m) => m.tipo === "Transferencia" && m.sentido > 0)} / −${soma((m) => m.tipo === "Transferencia" && m.sentido < 0)}`} detalhe="recebidas / enviadas" tom="cinza" />
      </div>

      <div className="grid gap-6 xl:grid-cols-3">
        <div>
          <Abas itens={[{ id: "compra", nome: "Compra" }, { id: "perda", nome: "Perda" }, { id: "transferencia", nome: "Transferência" }]} atual={aba} onMudar={mudar} />
          <Formulario titulo={TITULOS[aba]} onSubmit={submeter} msg={msg}>
            {aba === "compra" && (
              <Campo label="Fornecedor">
                <select className={input} value={f.nuit_id} onChange={set("nuit_id")}>
                  <option value="">Escolha…</option>
                  {fornecedores.map((x) => <option key={x.nuit_id} value={x.nuit_id}>{x.nome}</option>)}
                </select>
              </Campo>
            )}
            <Campo label="Produto">
              <select className={input} value={f.cod_produto} onChange={set("cod_produto")}>
                <option value="">Escolha…</option>
                {opcoes.map((p) => <option key={p.cod_produto} value={p.cod_produto}>{p.descricao} (stock {p.saldo})</option>)}
              </select>
            </Campo>
            {aba === "transferencia" && (
              <Campo label="Loja de destino">
                <select className={input} value={f.destino} onChange={set("destino")}>
                  <option value="">Escolha…</option>
                  {lojas.filter((l) => l.loja_id !== lojaId).map((l) => <option key={l.loja_id} value={l.loja_id}>Loja {l.loja_id} · {l.localizacao}</option>)}
                </select>
              </Campo>
            )}
            <Campo label="Quantidade"><input type="number" min="1" step="1" className={input} value={f.quantidade} onChange={set("quantidade")} /></Campo>
            {prod && (
              <p className={`rounded-lg px-3 py-2 text-sm ${depois < 0 ? "bg-red-50 text-red-700" : "bg-slate-50 text-slate-600"}`}>
                Stock actual: <b>{prod.saldo}</b>{qtd > 0 && <> → depois: <b>{depois}</b></>}
              </p>
            )}
            <button className={botao}>{aba === "compra" ? "Registar compra" : aba === "perda" ? "Registar perda" : "Transferir"}</button>
          </Formulario>
        </div>

        <div className="space-y-4 xl:col-span-2">
          <Abas itens={[{ id: "historico", nome: "Histórico" }, { id: "saldo", nome: "Saldo por produto" }]} atual={vista} onMudar={setVista} />
          {vista === "historico" ? (
            <>
              <select aria-label="Tipo de movimento" className={`${input} max-w-[14rem]`} value={filtro} onChange={(e) => setFiltro(e.target.value)}>
                <option value="">Todos os movimentos</option>
                <option value="Entrada">Entradas</option>
                <option value="Venda">Vendas</option>
                <option value="Perda">Perdas</option>
                <option value="Enviada">Transferências enviadas</option>
                <option value="Recebida">Transferências recebidas</option>
              </select>
              <Tabela
                colunas={["Data", "Movimento", "Produto", "Qtd.", "Detalhe"]}
                vazio="Ainda não há movimentos."
                linhas={visiveis.map((m) => [
                  `${dataPT(m.data)} ${horaPT(m.data)}`.trim(),
                  etiqueta(m),
                  m.descricao,
                  <b className={m.sentido > 0 ? "text-emerald-700" : "text-red-600"}>{m.sentido > 0 ? "+" : "−"}{m.quantidade}</b>,
                  detalhe(m),
                ])}
              />
            </>
          ) : (
            <Tabela
              colunas={["Produto", "Entradas", "Recebidas", "Enviadas", "Perdas", "Vendas", "Stock"]}
              vazio="Ainda não há produtos nesta loja."
              linhas={estoque.filter((p) => p.na_loja).map((p) => [p.descricao, p.entradas, p.recebidas, p.enviadas, p.perdas, p.vendas, <b>{p.saldo}</b>])}
            />
          )}
        </div>
      </div>
    </div>
  );
}
