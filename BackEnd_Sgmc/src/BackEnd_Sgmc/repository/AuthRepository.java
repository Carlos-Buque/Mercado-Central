package mz.isctem.BackEnd_Sgmc.repository;

import java.sql.Types;
import java.util.List;

import org.springframework.stereotype.Repository;

import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;

/** Login e password: chama pr_login e pr_mudar_password. */
@Repository
public class AuthRepository {

    private final ExecutorProcedimentos executor;

    public AuthRepository(ExecutorProcedimentos executor) {
        this.executor = executor;
    }

    /** Se o nome/password estiverem errados a procedure levanta o erro -20001. */
    public UsuarioAutenticado login(String nome, String password) {
        SaidasProcedimento saidas = executor.executar("pr_login",
                List.of(Entrada.texto(nome), Entrada.texto(password)),
                Types.NUMERIC, Types.VARCHAR, Types.NUMERIC);
        return new UsuarioAutenticado(saidas.numero(0), nome, saidas.texto(1), saidas.numero(2));
    }

    public void mudarPassword(Long userId, String passwordAntiga, String passwordNova) {
        executor.executar("pr_mudar_password",
                List.of(Entrada.numero(userId), Entrada.texto(passwordAntiga), Entrada.texto(passwordNova)));
    }
}
