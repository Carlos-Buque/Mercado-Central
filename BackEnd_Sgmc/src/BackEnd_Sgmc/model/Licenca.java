package mz.isctem.BackEnd_Sgmc.model;

import java.time.LocalDate;

/** Uma licenca com o seu estado (view vw_licencas_estado). */
public record Licenca(
        Long numLicenca,
        String tipo,
        Long idVendedor,
        String vendedor,
        LocalDate dataEmissao,
        LocalDate dataValidade,
        String estado) {
}
