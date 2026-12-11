package mz.isctem.BackEnd_Sgmc.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

/** Pedidos do modulo Produtos. */
public final class ProdutoDtos {

    private ProdutoDtos() {
    }

    public record NovoProdutoRequest(
            @NotBlank String descricao,
            @NotBlank String localFabrico,
            @NotBlank String marca,
            @NotNull @Positive BigDecimal peso,
            @NotNull Long categoriaId,
            LocalDate prazoValidade) {
    }

    public record NovaCategoriaRequest(
            @NotBlank String tipoCategoria) {
    }

    public record NovaSubcategoriaRequest(
            @NotBlank String tipoSubcategoria) {
    }
}
