package mz.isctem.BackEnd_Sgmc.exception;

/** Recurso que nao existe (HTTP 404). */
public class NaoEncontradoException extends RuntimeException {

    public NaoEncontradoException(String mensagem) {
        super(mensagem);
    }
}
