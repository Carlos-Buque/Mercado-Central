package mz.isctem.BackEnd_Sgmc.exception;

/** O utilizador nao tem permissao para esta operacao (HTTP 403). */
public class AcessoNegadoException extends RuntimeException {

    public AcessoNegadoException(String mensagem) {
        super(mensagem);
    }
}
