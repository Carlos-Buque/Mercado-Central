import { BrowserRouter, Routes, Route, Navigate } from "react-router-dom";
import DadosProvider from "./contexto/DadosProvider";
import AuthProvider from "./contexto/AuthProvider";
import { useAuth } from "./contexto/contextos";
import Login from "./paginas/Login";
import PainelAdmin from "./paginas/PainelAdmin";
import PainelLoja from "./paginas/PainelLoja";
import "./App.css";

const destino = (u) => (u.tipo === "Adm" ? "/admin" : "/loja");

function Inicial() {
  const { utilizador } = useAuth();
  return utilizador ? <Navigate to={destino(utilizador)} replace /> : <Login />;
}

// So deixa entrar quem tem o tipo certo (Adm -> /admin, Loja -> /loja)
function Protegida({ tipo, children }) {
  const { utilizador } = useAuth();
  if (!utilizador) return <Navigate to="/" replace />;
  if (utilizador.tipo !== tipo) return <Navigate to={destino(utilizador)} replace />;
  return children;
}

export default function App() {
  return (
    <DadosProvider>
      <AuthProvider>
        <BrowserRouter>
          <Routes>
            <Route path="/" element={<Inicial />} />
            <Route path="/admin" element={<Protegida tipo="Adm"><PainelAdmin /></Protegida>} />
            <Route path="/loja" element={<Protegida tipo="Loja"><PainelLoja /></Protegida>} />
            <Route path="*" element={<Navigate to="/" replace />} />
          </Routes>
        </BrowserRouter>
      </AuthProvider>
    </DadosProvider>
  );
}
