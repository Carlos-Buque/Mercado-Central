// Cliente HTTP para comunicacao com a API Spring Boot (/api/...)
// Gere sessao por cookies (credentials: 'include') e normaliza os dados (camelCase <-> snake_case).

export class ErroBD extends Error {
  constructor(codigo, mensagem) {
    super(mensagem);
    this.name = "ErroBD";
    this.codigo = codigo;
  }
}

export const erro = (codigo, mensagem) => {
  throw new ErroBD(codigo, mensagem);
};

const API_BASE = import.meta.env.VITE_API_URL || "/api";

export function normalizar(obj) {
  if (obj === null || obj === undefined) return obj;
  if (Array.isArray(obj)) return obj.map(normalizar);
  if (typeof obj !== "object" || obj instanceof Date) return obj;

  const res = {};
  for (const [k, v] of Object.entries(obj)) {
    const normVal = normalizar(v);
    res[k] = normVal;

    // Se a chave for camelCase (ex.: lojaId), cria tambem snake_case (loja_id)
    const snake = k.replace(/[A-Z]/g, (l) => `_${l.toLowerCase()}`);
    if (snake !== k && !(snake in res)) {
      res[snake] = normVal;
    }

    // Se a chave for snake_case (ex.: loja_id), cria tambem camelCase (lojaId)
    const camel = k.replace(/_([a-z0-9])/g, (_, g) => g.toUpperCase());
    if (camel !== k && !(camel in res)) {
      res[camel] = normVal;
    }
  }
  return res;
}

async function requisicao(caminho, opcoes = {}) {
  const url = `${API_BASE}${caminho.startsWith("/") ? caminho : "/" + caminho}`;
  const config = {
    ...opcoes,
    credentials: "include", // Envia e recebe os cookies de sessao (JSESSIONID)
    headers: {
      "Content-Type": "application/json",
      Accept: "application/json",
      ...(opcoes.headers || {}),
    },
  };

  if (config.body && typeof config.body === "object" && !(config.body instanceof FormData)) {
    config.body = JSON.stringify(config.body);
  }

  let resposta;
  try {
    resposta = await fetch(url, config);
  } catch (err) {
    throw new ErroBD(-1, `Não foi possível ligar ao servidor Spring Boot (${url}): ${err.message}`);
  }

  // Resposta sem conteudo (ex.: 204 No Content)
  if (resposta.status === 204) {
    return null;
  }

  let dados;
  const contentType = resposta.headers.get("content-type") || "";
  if (contentType.includes("application/json")) {
    try {
      dados = await resposta.json();
    } catch {
      dados = null;
    }
  } else {
    try {
      const texto = await resposta.text();
      dados = texto ? { mensagem: texto } : null;
    } catch {
      dados = null;
    }
  }

  if (!resposta.ok) {
    const codigoErro = dados?.status || resposta.status;
    const msgErro = dados?.erro || dados?.message || dados?.mensagem || `Erro ${resposta.status}: ${resposta.statusText}`;
    throw new ErroBD(codigoErro, msgErro);
  }

  return normalizar(dados);
}

export const httpGet = (caminho, params = {}) => {
  const qs = new URLSearchParams();
  Object.entries(params).forEach(([k, v]) => {
    if (v !== undefined && v !== null && v !== "") qs.append(k, String(v));
  });
  const str = qs.toString();
  return requisicao(str ? `${caminho}?${str}` : caminho, { method: "GET" });
};

export const httpPost = (caminho, body) => requisicao(caminho, { method: "POST", body });
export const httpPut = (caminho, body) => requisicao(caminho, { method: "PUT", body });
export const httpDelete = (caminho) => requisicao(caminho, { method: "DELETE" });
