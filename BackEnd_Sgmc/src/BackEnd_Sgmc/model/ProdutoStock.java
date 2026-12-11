package mz.isctem.BackEnd_Sgmc.model;

import java.time.LocalDate;

/** Um produto com o stock calculado (view vw_stock_produto). */
public record ProdutoStock(
        Long codProduto,
        String descricao,
        String marca,
        String categoria,
        LocalDate prazoValidade,
        Long entradas,
        Long vendas,
        Long perdas,
        Long stock,
        String estadoValidade) {
}
