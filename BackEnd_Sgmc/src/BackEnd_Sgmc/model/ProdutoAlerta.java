package mz.isctem.BackEnd_Sgmc.model;

import java.time.LocalDate;

/** Alerta sobre um produto: expirado, a expirar ou stock baixo (view vw_produtos_alerta). */
public record ProdutoAlerta(
        Long codProduto,
        String descricao,
        LocalDate prazoValidade,
        Long stock,
        String alerta) {
}
