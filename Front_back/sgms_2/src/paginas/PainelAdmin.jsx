import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { LayoutDashboard, Store, ShieldCheck, Package, Route, BadgeCheck } from "lucide-react";
import { useAuth } from "../contexto/contextos";
import PainelLayout from "../componentes/PainelLayout";
import Resumo from "../admin/Resumo";
import Lojas from "../admin/Lojas";
import Regularidade from "../admin/Regularidade";
import Produtos from "../admin/Produtos";
import Rotas from "../admin/Rotas";
import Certificacoes from "../admin/Certificacoes";

const itens = [
  { id: "resumo", nome: "Resumo", icone: LayoutDashboard },
  { id: "lojas", nome: "Lojas e utilizadores", icone: Store },
  { id: "regularidade", nome: "Regularidade", icone: ShieldCheck },
  { id: "produtos", nome: "Produtos e inspecções", icone: Package },
  { id: "certificacoes", nome: "Certificações", icone: BadgeCheck },
  { id: "rotas", nome: "Rotas (segurança)", icone: Route },
];

export default function PainelAdmin() {
  const { utilizador, sair } = useAuth();
  const navegar = useNavigate();
  const [atual, setAtual] = useState("resumo");
  const [lojaSel, setLojaSel] = useState(null);

  const abrirRegularidade = (loja_id) => { setLojaSel(loja_id); setAtual("regularidade"); };
  const terminar = () => { sair(); navegar("/"); };

  const ecras = {
    resumo: <Resumo onAbrir={setAtual} />,
    lojas: <Lojas onRegularidade={abrirRegularidade} />,
    regularidade: <Regularidade lojaInicial={lojaSel} />,
    produtos: <Produtos />,
    certificacoes: <Certificacoes />,
    rotas: <Rotas />,
  };

  return (
    <PainelLayout subtitulo="Painel do administrador" papel="Administrador" itens={itens} atual={atual} onSelecionar={setAtual} utilizador={utilizador.nome} onSair={terminar}>
      {ecras[atual]}
    </PainelLayout>
  );
}
