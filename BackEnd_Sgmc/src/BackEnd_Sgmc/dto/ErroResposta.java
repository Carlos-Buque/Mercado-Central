package mz.isctem.BackEnd_Sgmc.dto;

/** Formato de todas as respostas de erro da API: {"status": 404, "erro": "mensagem"}. */
public record ErroResposta(int status, String erro) {
}
