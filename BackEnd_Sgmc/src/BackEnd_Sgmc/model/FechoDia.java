package mz.isctem.BackEnd_Sgmc.model;

import java.math.BigDecimal;
import java.util.List;

/** Relatorio de fecho de vendas de um determinado dia (rel_fecho_dia). */
public record FechoDia(
        String dia,
        Long nVendas,
        BigDecimal total,
        List<ItemFecho> itens,
        ItemFecho maisVendido) {

    public record ItemFecho(Long codProduto, String descricao, Long qtd, BigDecimal total) {
    }
}
