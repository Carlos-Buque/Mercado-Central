package mz.isctem.BackEnd_Sgmc.model;

import java.math.BigDecimal;

/** Um item de uma venda (view vw_venda_detalhe). */
public record ItemVenda(
        Long codProduto,
        String descricao,
        Long quantidade,
        BigDecimal precoUnitario,
        BigDecimal subtotal) {
}
