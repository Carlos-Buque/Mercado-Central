package mz.isctem.BackEnd_Sgmc.model;

import java.math.BigDecimal;
import java.time.LocalDate;

/** Total vendido por dia e por loja (view vw_vendas_diarias). */
public record VendaDiaria(
        LocalDate dia,
        Long lojaId,
        Long nVendas,
        BigDecimal totalVendido) {
}
