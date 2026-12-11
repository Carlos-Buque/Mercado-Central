package mz.isctem.BackEnd_Sgmc.dto;

import java.time.LocalDate;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

/** Pedidos do modulo Fornecedores, Certificacoes e Compras. */
public final class FornecedorDtos {

    private FornecedorDtos() {
    }

    public record NovoFornecedorRequest(
            @NotNull Long nuitId,
            @NotBlank String nome,
            @NotBlank String telefone) {
    }

    public record NovoContactoRequest(
            @NotBlank String telefone) {
    }

    /** Pelo menos um de nuitId e codProduto tem de ser enviado. */
    public record NovaCertificacaoRequest(
            @NotBlank String entidade,
            @NotNull LocalDate validade,
            Long nuitId,
            Long codProduto) {
    }

    /** lojaId: obrigatorio para o Adm; um user de loja usa sempre a sua loja. */
    public record NovaCompraRequest(
            @NotNull Long nuitId,
            @NotNull Long codProduto,
            @NotNull @Positive Long quantidade,
            Long lojaId) {
    }
}
