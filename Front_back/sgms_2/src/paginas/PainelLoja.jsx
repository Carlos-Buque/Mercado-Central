import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { LayoutDashboard, UserRound, Package, Truck, ArrowLeftRight, Receipt } from "lucide-react";
import { useAuth } from "../contexto/contextos";
import { useVista } from "../hooks/useVista";
import { lista_lojas } from "../api";
import PainelLayout from "../componentes/PainelLayout";
import Resumo from "../loja/Resumo";
import Vendedores from "../loja/Vendedores";
import Produtos from "../loja/Produtos";
import Fornecedores from "../loja/Fornecedores";
import Movimentacao from "../loja/Movimentacao";
import Vendas from "../loja/Vendas";

const itens = [
  { id: "resumo", nome: "Resumo", icone: LayoutDashboard },
  { id: "vendedores", nome: "Vendedores", icone: UserRound },
  { id: "produtos", nome: "Produtos e stock", icone: Package },
  { id: "fornecedores", nome: "Fornecedores", icone: Truck },
  { id: "movimentacao", nome: "Movimentação de estoque", icone: ArrowLeftRight },
  { id: "vendas", nome: "Vendas", icone: Receipt },
];

export default function PainelLoja() {
  const { utilizador, sair } = useAuth();
  const navegar = useNavigate();
  const [atual, setAtual] = useState("resumo");
  const lojas = useVista(() => lista_lojas(), []);
  const lojaId = utilizador.loja_id;
  const minha = lojas.find((l) => l.loja_id === lojaId);

  const terminar = () => { sair(); navegar("/"); };

  const ecras = {
    resumo: <Resumo lojaId={lojaId} onAbrir={setAtual} />,
    vendedores: <Vendedores lojaId={lojaId} />,
    produtos: <Produtos lojaId={lojaId} />,
    fornecedores: <Fornecedores lojaId={lojaId} />,
    movimentacao: <Movimentacao lojaId={lojaId} />,
    vendas: <Vendas lojaId={lojaId} />,
  };

  return (
    <PainelLayout subtitulo={minha ? `Loja ${lojaId} · ${minha.localizacao}` : "Painel da loja"} papel="Loja" itens={itens} atual={atual} onSelecionar={setAtual} utilizador={utilizador.nome} onSair={terminar}>
      {ecras[atual]}
    </PainelLayout>
  );
}
