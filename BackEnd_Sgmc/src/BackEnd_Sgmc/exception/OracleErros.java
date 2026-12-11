package mz.isctem.BackEnd_Sgmc.exception;

import java.sql.SQLException;

/**
 * Ferramentas para ler os erros do Oracle.
 * As procedures levantam erros com RAISE_APPLICATION_ERROR(-20xxx, 'mensagem'):
 * o codigo (20xxx) diz que regra falhou e a mensagem explica-o ao utilizador.
 */
public final class OracleErros {

    private OracleErros() {
    }

    /** Procura o SQLException dentro da cadeia de excepcoes (o Spring embrulha-o). */
    public static SQLException procurar(Throwable erro) {
        Throwable actual = erro;
        while (actual != null) {
            if (actual instanceof SQLException) {
                return (SQLException) actual;
            }
            actual = actual.getCause();
        }
        return null;
    }

    /** Codigo do erro Oracle (ORA-20010 devolve 20010), ou 0 se nao ha SQLException. */
    public static int codigo(Throwable erro) {
        SQLException sql = procurar(erro);
        if (sql == null) {
            return 0;
        }
        return sql.getErrorCode();
    }

    /**
     * Extrai so a mensagem escrita na procedure.
     * "ORA-20010: Ja existe...\nORA-06512: na linha 12" -> "Ja existe..."
     */
    public static String mensagem(String textoOriginal) {
        if (textoOriginal == null) {
            return "Erro na base de dados.";
        }
        String texto = textoOriginal;
        int fimLinha = texto.indexOf('\n');
        if (fimLinha >= 0) {
            texto = texto.substring(0, fimLinha);
        }
        int posicaoOra = texto.indexOf("ORA-");
        if (posicaoOra >= 0) {
            int doisPontos = texto.indexOf(": ", posicaoOra);
            if (doisPontos > posicaoOra) {
                texto = texto.substring(doisPontos + 2);
            }
        }
        return texto.trim();
    }
}
