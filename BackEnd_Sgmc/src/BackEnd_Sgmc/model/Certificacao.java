package mz.isctem.BackEnd_Sgmc.model;

import java.time.LocalDate;

/** Certificacao de um fornecedor para um determinado produto. */
public record Certificacao(
        Long certificacaoId,
        String entidadeEmissora,
        LocalDate validade,
        Long nuitId,
        String fornecedor,
        Long codProduto,
        String produto) {
}
