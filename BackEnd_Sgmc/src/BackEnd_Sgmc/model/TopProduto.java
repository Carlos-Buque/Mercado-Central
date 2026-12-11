package mz.isctem.BackEnd_Sgmc.model;

import java.math.BigDecimal;

/** Produto mais vendido (view vw_top_produtos). */
public record TopProduto(
        Long codProduto,
        String descricao,
        Long qtdVendida,
        BigDecimal receita) {
}
