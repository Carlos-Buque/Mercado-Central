package mz.isctem.BackEnd_Sgmc.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

/** Pedidos do modulo Estoque. */
public final class EstoqueDtos {

    private EstoqueDtos() {
    }

    /** lojaId: obrigatorio para o Adm; um user de loja usa sempre a sua loja. */
    public record NovaPerdaRequest(
            @NotNull Long codProduto,
            Long lojaId,
            @NotNull @Positive Long quantidade) {
    }

    /** lojaOrigem: obrigatorio para o Adm; um user de loja transfere sempre da sua loja. */
    public record NovaTransferenciaRequest(
            Long lojaOrigem,
            @NotNull Long lojaDestino,
            @NotNull @Positive Long quantidade,
            @NotNull Long codProduto) {
    }
}
