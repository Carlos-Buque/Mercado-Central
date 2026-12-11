package mz.isctem.BackEnd_Sgmc.model;

import java.math.BigDecimal;

/** Uma area livre do mercado onde ainda nao existe loja instalada. */
public record AreaLivre(
        String localizacao,
        BigDecimal areaOcupada) {
}
