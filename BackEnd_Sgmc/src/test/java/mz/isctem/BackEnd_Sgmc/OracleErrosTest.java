package mz.isctem.BackEnd_Sgmc;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.sql.SQLException;

import org.junit.jupiter.api.Test;

import mz.isctem.BackEnd_Sgmc.exception.OracleErros;

/** Teste simples (nao precisa de base de dados): leitura dos erros das procedures. */
class OracleErrosTest {

    @Test
    void extraiSoAMensagemDaProcedure() {
        String texto = "ORA-20010: Ja existe um utilizador com o nome loja13.\nORA-06512: at \"SGMC.PR_REGISTAR_LOJA\", line 20";
        assertEquals("Ja existe um utilizador com o nome loja13.", OracleErros.mensagem(texto));
    }

    @Test
    void mensagemSemPrefixoFicaIgual() {
        assertEquals("Erro qualquer", OracleErros.mensagem("Erro qualquer"));
    }

    @Test
    void encontraOCodigoMesmoEmbrulhado() {
        SQLException sql = new SQLException("ORA-20001: Login invalido", "42000", 20001);
        RuntimeException embrulhado = new RuntimeException("erro do spring", sql);
        assertEquals(20001, OracleErros.codigo(embrulhado));
    }
}
