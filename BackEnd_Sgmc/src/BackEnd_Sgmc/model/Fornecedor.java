package mz.isctem.BackEnd_Sgmc.model;

import java.util.List;

/** Fornecedor. */
public record Fornecedor(
        Long nuitId,
        String nome,
        List<String> telefones,
        Long nCertificacoes) {
}
