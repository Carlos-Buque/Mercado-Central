package mz.isctem.BackEnd_Sgmc.exception;

/** Nome ou password incorrectos no login (HTTP 401). */
public class CredenciaisInvalidasException extends RuntimeException {

    public CredenciaisInvalidasException(String mensagem) {
        super(mensagem);
    }
}
