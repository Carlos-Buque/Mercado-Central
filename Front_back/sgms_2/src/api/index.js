// Ponto unico de acesso aos dados. Ligado directamente a API Spring Boot (/api/...).
export * from "./vistas";
export * from "./procedimentos";
export * from "./clientes";
export { ErroBD, erro, normalizar } from "./clienteHttp";
export { reporBD } from "./bd";
