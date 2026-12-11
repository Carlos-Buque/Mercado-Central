package mz.isctem.BackEnd_Sgmc.exception;

import java.sql.SQLException;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.ErrorResponse;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import mz.isctem.BackEnd_Sgmc.dto.ErroResposta;

/**
 * Transforma todas as excepcoes em respostas HTTP com o formato {"status": ..., "erro": "..."}.
 *
 * Erros das procedures (RAISE_APPLICATION_ERROR) -> estado HTTP conforme o codigo:
 *   20001, 20006           -> 400 (dados invalidos)
 *   20002, 20003, 20004,
 *   20008, 20013           -> 404 (nao existe)
 *   20005, 20010, 20012    -> 409 (conflito: stock, duplicado, operacao nao permitida)
 *   20007, 20009, 20011,
 *   20014                  -> 422 (regra de negocio: produto expirado, sem licenca, ...)
 */
@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @ExceptionHandler(NaoEncontradoException.class)
    public ResponseEntity<ErroResposta> naoEncontrado(NaoEncontradoException erro) {
        return resposta(404, erro.getMessage());
    }

    @ExceptionHandler(AcessoNegadoException.class)
    public ResponseEntity<ErroResposta> acessoNegado(AcessoNegadoException erro) {
        return resposta(403, erro.getMessage());
    }

    @ExceptionHandler(PedidoInvalidoException.class)
    public ResponseEntity<ErroResposta> pedidoInvalido(PedidoInvalidoException erro) {
        return resposta(400, erro.getMessage());
    }

    @ExceptionHandler(CredenciaisInvalidasException.class)
    public ResponseEntity<ErroResposta> credenciaisInvalidas(CredenciaisInvalidasException erro) {
        return resposta(401, erro.getMessage());
    }

    /** Campos em falta ou invalidos (@NotBlank, @NotNull, @Positive nos DTOs). */
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ErroResposta> dadosInvalidos(MethodArgumentNotValidException erro) {
        StringBuilder campos = new StringBuilder();
        for (org.springframework.validation.FieldError campo : erro.getBindingResult().getFieldErrors()) {
            if (campos.length() > 0) {
                campos.append(", ");
            }
            campos.append(campo.getField());
        }
        return resposta(400, "Campos em falta ou invalidos: " + campos);
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<ErroResposta> corpoIlegivel(HttpMessageNotReadableException erro) {
        return resposta(400, "O corpo do pedido nao e um JSON valido (ou tem um valor com formato errado, por exemplo uma data).");
    }

    /** Erros da base de dados, incluindo os das procedures. */
    @ExceptionHandler(DataAccessException.class)
    public ResponseEntity<ErroResposta> baseDeDados(DataAccessException erro) {
        SQLException sql = OracleErros.procurar(erro);
        if (sql == null) {
            log.error("Erro de acesso a dados", erro);
            return resposta(500, "Erro na base de dados.");
        }

        int codigo = sql.getErrorCode();
        if (codigo >= 20001 && codigo <= 20999) {
            return resposta(estadoDaRegra(codigo), OracleErros.mensagem(sql.getMessage()));
        }
        if (codigo == 1) {
            return resposta(409, "Ja existe um registo com esse valor (restricao UNIQUE da base de dados).");
        }
        if (codigo == 2291 || codigo == 2292) {
            return resposta(409, "Operacao recusada: o registo esta ligado a outros dados (chave estrangeira).");
        }
        log.error("Erro Oracle {}", codigo, erro);
        return resposta(500, "Erro na base de dados (ORA-" + codigo + ").");
    }

    /** Qualquer outro erro. Os erros do proprio Spring (404 de rota, metodo errado, ...) mantem o seu estado. */
    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErroResposta> inesperado(Exception erro) {
        if (erro instanceof ErrorResponse) {
            ErrorResponse resposta = (ErrorResponse) erro;
            return resposta(resposta.getStatusCode().value(), resposta.getBody().getDetail());
        }
        log.error("Erro inesperado", erro);
        return resposta(500, "Erro inesperado no servidor.");
    }

    private static int estadoDaRegra(int codigo) {
        switch (codigo) {
            case 20001:
            case 20006:
                return 400;
            case 20002:
            case 20003:
            case 20004:
            case 20008:
            case 20013:
                return 404;
            case 20005:
            case 20010:
            case 20012:
                return 409;
            case 20007:
            case 20009:
            case 20011:
            case 20014:
                return 422;
            default:
                return 400;
        }
    }

    private static ResponseEntity<ErroResposta> resposta(int estado, String mensagem) {
        return ResponseEntity.status(estado).body(new ErroResposta(estado, mensagem));
    }
}
