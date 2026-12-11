package mz.isctem.BackEnd_Sgmc.repository;

import java.sql.Types;
import java.time.LocalDate;

/**
 * Um parametro de ENTRADA de uma procedure Oracle: o valor e o seu tipo SQL.
 * O tipo e necessario para enviar NULL (o Oracle precisa de saber que tipo de NULL e).
 * Usa-se assim:  Entrada.texto("abc"), Entrada.numero(5), Entrada.data(LocalDate.now()).
 */
public record Entrada(Object valor, int tipoSql) {

    public static Entrada texto(String valor) {
        return new Entrada(valor, Types.VARCHAR);
    }

    public static Entrada numero(Number valor) {
        return new Entrada(valor, Types.NUMERIC);
    }

    public static Entrada data(LocalDate valor) {
        return new Entrada(valor, Types.DATE);
    }
}
