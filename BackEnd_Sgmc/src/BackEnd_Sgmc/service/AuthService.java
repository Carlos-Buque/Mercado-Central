package mz.isctem.BackEnd_Sgmc.service;

import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.exception.CredenciaisInvalidasException;
import mz.isctem.BackEnd_Sgmc.exception.OracleErros;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.repository.AuthRepository;

@Service
public class AuthService {

    private final AuthRepository authRepository;

    public AuthService(AuthRepository authRepository) {
        this.authRepository = authRepository;
    }

    /** Valida nome e password na base de dados (pr_login). */
    public UsuarioAutenticado autenticar(String nome, String password) {
        try {
            return authRepository.login(nome, password);
        } catch (DataAccessException erro) {
            if (OracleErros.codigo(erro) == 20001) {
                throw new CredenciaisInvalidasException("Nome ou password incorrectos.");
            }
            throw erro;
        }
    }

    public void mudarPassword(UsuarioAutenticado usuario, String passwordAntiga, String passwordNova) {
        authRepository.mudarPassword(usuario.userId(), passwordAntiga, passwordNova);
    }
}
