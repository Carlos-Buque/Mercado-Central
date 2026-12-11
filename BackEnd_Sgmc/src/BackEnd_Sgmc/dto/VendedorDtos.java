package mz.isctem.BackEnd_Sgmc.dto;

import java.time.LocalDate;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

/** Pedidos do modulo Vendedores e Licencas. */
public final class VendedorDtos {

    private VendedorDtos() {
    }

    /**
     * tipoVendedor: Fixo, Temporario ou Ambulante.
     * lojaId: obrigatorio para o Adm; um user de loja nao precisa de o enviar (usa a sua loja).
     * dataInicio e dataFim: so para Temporario.
     */
    public record NovoVendedorRequest(
            Long lojaId,
            @NotBlank String tipoVendedor,
            @NotBlank String nome,
            @NotBlank String nuit,
            @NotNull LocalDate dataNascimento,
            @NotBlank String bairro,
            @NotBlank String nrCasa,
            @NotBlank String nrAlvara,
            @NotNull LocalDate alvaraEmissao,
            @NotNull LocalDate alvaraValidade,
            LocalDate dataInicio,
            LocalDate dataFim) {
    }

    public record TransferirVendedorRequest(
            @NotNull Long novaLojaId) {
    }

    /** tipo: Ocupacao, Sanitaria ou Comercial. */
    public record NovaLicencaRequest(
            @NotBlank String tipo,
            @NotNull LocalDate emissao,
            @NotNull LocalDate validade) {
    }

    public record RenovarLicencaRequest(
            @NotNull LocalDate novaValidade) {
    }
}
