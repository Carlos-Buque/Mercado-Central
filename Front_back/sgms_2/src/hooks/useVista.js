import { useEffect, useState } from "react";
import { useDados } from "../contexto/contextos";

// Corre uma consulta (vw_*) e volta a correr:
//  - sempre que os dados mudam nesta aba (versao)
//  - quando voltas a esta aba/janela
//  - de 10 em 10 segundos
export function useVista(consulta, deps = [], ...resto) {
  const inicial = resto.length ? resto[0] : [];
  const { versao } = useDados();
  const [dados, setDados] = useState(inicial);
  const [tique, setTique] = useState(0);

  useEffect(() => {
    const atualizar = () => setTique((t) => t + 1);
    const aoVoltar = () => {
      if (document.visibilityState === "visible") atualizar();
    };
    window.addEventListener("focus", aoVoltar);
    document.addEventListener("visibilitychange", aoVoltar);
    const relogio = setInterval(atualizar, 10000);
    return () => {
      window.removeEventListener("focus", aoVoltar);
      document.removeEventListener("visibilitychange", aoVoltar);
      clearInterval(relogio);
    };
  }, []);

  useEffect(() => {
    let activo = true;
    consulta().then((d) => { if (activo) setDados(d); }).catch(() => {});
    return () => { activo = false; };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [versao, tique, ...deps]);

  return dados;
}
