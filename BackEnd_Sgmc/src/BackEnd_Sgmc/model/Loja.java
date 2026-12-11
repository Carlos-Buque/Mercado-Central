package mz.isctem.BackEnd_Sgmc.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/** Uma loja (linha da view vw_lojas_admin). */
public record Loja(
        Long lojaId,
        String localizacao,
        BigDecimal areaOcupada,
        Long userId,
        String username,
        String vendedor,
        String tipoVendedor,
        String tipoInspecao,
        LocalDateTime dataInspecao,
        String resultadoInspecao,
        String observacao,
        String estado,
        Long nVendedores) {
}
