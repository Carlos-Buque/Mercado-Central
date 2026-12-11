export const mt = (v) => `${Number(v ?? 0).toLocaleString("pt-PT")} MT`;

export const dataPT = (d) => {
  if (!d) return "—";
  const [a, m, di] = d.slice(0, 10).split("-");
  return `${di}/${m}/${a}`;
};

export const horaPT = (d) => (d && d.length > 10 ? d.slice(11, 16) : "");

// Texto "bonito" para os valores guardados na BD (sem acentos)
const rotulos = {
  Nao: "Não",
  "Nao conforme": "Não conforme",
  "Sem inspecao": "Sem inspecção",
  Valida: "Válida",
  "A expirar (30 dias)": "A expirar (30 dias)",
  Temporario: "Temporário",
  Ocupacao: "Ocupação",
  Sanitaria: "Sanitária",
  Saida: "Saída",
  Transferencia: "Transferência",
  Conformidade: "Conformidade",
  Terca: "Terça",
  Sabado: "Sábado",
  "Nao inspeccionado": "Não inspeccionado",
  Atencao: "Atenção",
};
export const rotulo = (v) => rotulos[v] ?? v;

export const tomDe = (v) => {
  const m = {
    Verificada: "verde", Conforme: "verde", Valida: "verde", "Dentro do prazo": "verde", Regular: "verde", Fixo: "verde", Entrada: "verde",
    "A expirar (30 dias)": "amarelo", "Expira em 7 dias": "amarelo", "Stock baixo": "amarelo", Atencao: "amarelo",
    "Nao inspeccionado": "amarelo", Temporario: "amarelo", Perda: "amarelo", "Sem inspecao": "cinza",
    "Nao conforme": "vermelho", Expirada: "vermelho", Expirado: "vermelho", Irregular: "vermelho",
    Ambulante: "azul", Transferencia: "azul", Saida: "cinza", Venda: "azul",
  };
  return m[v] ?? "cinza";
};

export const rotuloLoja = (l) => (l ? `Loja ${l.loja_id} · ${l.localizacao}` : "—");
