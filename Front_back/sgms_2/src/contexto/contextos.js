import { createContext, useContext } from "react";

export const DadosContext = createContext(null);
export const AuthContext = createContext(null);

export const useDados = () => useContext(DadosContext);
export const useAuth = () => useContext(AuthContext);
