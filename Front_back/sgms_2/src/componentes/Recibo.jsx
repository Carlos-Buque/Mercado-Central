import { Printer } from "lucide-react";
import { useVista } from "../hooks/useVista";
import { rel_recibo } from "../api";
import Modal from "./Modal";
import { mt, dataPT, horaPT } from "../utils/formatos";
import { botaoSec } from "../estilos";

// Equivalente ao procedure pr_imprimir_recibo
export default function Recibo({ id, onFechar }) {
  const r = useVista(() => rel_recibo(id), [id], null);
  return (
    <Modal titulo={`Recibo da venda ${id}`} onFechar={onFechar}>
      {!r ? <p className="text-sm text-slate-400">A carregar…</p> : (
        <div className="space-y-4 text-sm">
          <div className="rounded-lg bg-slate-50 p-3 text-slate-600">
            <div>Data: <b>{dataPT(r.data)} {horaPT(r.data)}</b></div>
            <div>Loja: <b>{r.loja_id}</b> · Vendedor: <b>{r.vendedor}</b></div>
          </div>
          <table className="w-full text-left">
            <thead className="text-slate-500"><tr><th className="py-1 font-medium">Produto</th><th className="py-1 text-right font-medium">Qtd</th><th className="py-1 text-right font-medium">Preço</th><th className="py-1 text-right font-medium">Subtotal</th></tr></thead>
            <tbody>
              {r.itens.length === 0 && <tr><td colSpan={4} className="py-3 text-center text-slate-400">(venda sem itens)</td></tr>}
              {r.itens.map((i) => (
                <tr key={i.cod_produto} className="border-t border-slate-100"><td className="py-2">{i.descricao}</td><td className="py-2 text-right">{i.quantidade}</td><td className="py-2 text-right">{mt(i.preco_unitario)}</td><td className="py-2 text-right">{mt(i.subtotal)}</td></tr>
              ))}
            </tbody>
          </table>
          <div className="flex justify-between border-t border-slate-200 pt-3 text-base font-bold text-slate-800"><span>TOTAL</span><span>{mt(r.total)}</span></div>
          <button onClick={() => window.print()} className={`${botaoSec} flex items-center justify-center gap-2`}><Printer size={16} /> Imprimir</button>
        </div>
      )}
    </Modal>
  );
}
