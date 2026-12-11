package mz.isctem.BackEnd_Sgmc.repository;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * Leitura de colunas de um ResultSet tratando o NULL.
 * (ResultSet.getLong devolve 0 quando a coluna e NULL; aqui devolve null.)
 */
public final class Leitor {

    private Leitor() {
    }

    public static Long longo(ResultSet rs, String coluna) throws SQLException {
        BigDecimal valor = rs.getBigDecimal(coluna);
        if (valor == null) {
            return null;
        }
        return valor.longValue();
    }

    public static BigDecimal decimal(ResultSet rs, String coluna) throws SQLException {
        return rs.getBigDecimal(coluna);
    }

    public static LocalDate data(ResultSet rs, String coluna) throws SQLException {
        Timestamp valor = rs.getTimestamp(coluna);
        if (valor == null) {
            return null;
        }
        return valor.toLocalDateTime().toLocalDate();
    }

    public static LocalDateTime dataHora(ResultSet rs, String coluna) throws SQLException {
        Timestamp valor = rs.getTimestamp(coluna);
        if (valor == null) {
            return null;
        }
        return valor.toLocalDateTime();
    }
}
