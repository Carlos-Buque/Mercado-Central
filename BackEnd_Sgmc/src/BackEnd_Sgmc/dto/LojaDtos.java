package mz.isctem.BackEnd_Sgmc.dto;

import java.math.BigDecimal;

import jakarta.validation.constraints.NotBlank;

/** Pedidos do modulo Lojas. */
public final class LojaDtos {

    private LojaDtos() {
    }

    /** nome e password sao do user de login que e criado junto com a loja. */
    public record NovaLojaRequest(
            @NotBlank String nome,
            @NotBlank String password,
            @NotBlank String localizacao,
            BigDecimal area) {
    }

    /** tipo: Sanitaria ou Conformidade. resultado: Conforme ou Nao conforme. */
    public record InspecaoRequest(
            @NotBlank String tipo,
            @NotBlank String resultado,
            String descricao) {
    }

    /** Actualizar utilizador associado a uma loja. */
    public record EditarUserRequest(
            @NotBlank(message = "O nome do utilizador é obrigatório") String nome,
            String password) {
    }
}
