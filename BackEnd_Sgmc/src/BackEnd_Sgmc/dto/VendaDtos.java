package mz.isctem.BackEnd_Sgmc.dto;

import java.math.BigDecimal;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

/** Pedidos do modulo Vendas. */
public final class VendaDtos {

    private VendaDtos() {
    }

    /** idVendedor: so o Adm precisa de o enviar; num user de loja e o vendedor da sua loja. */
    public record NovaVendaRequest(
            Long idVendedor) {
    }

    public record NovoItemRequest(
            @NotNull Long codProduto,
            @NotNull @Positive Long quantidade,
            @NotNull @Positive BigDecimal precoUnitario) {
    }
}
