package mz.isctem.BackEnd_Sgmc.exception;

/** O pedido e invalido ou incompleto (HTTP 400). */
public class PedidoInvalidoException extends RuntimeException {

    public PedidoInvalidoException(String mensagem) {
        super(mensagem);
    }
}
