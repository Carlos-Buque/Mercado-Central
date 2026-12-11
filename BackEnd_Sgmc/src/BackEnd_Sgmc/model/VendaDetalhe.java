package mz.isctem.BackEnd_Sgmc.model;

import java.util.List;

/** Uma venda completa: o cabecalho (resumo) e a lista de itens. Serve de recibo. */
public record VendaDetalhe(
        VendaResumo venda,
        List<ItemVenda> itens) {
}
