package mz.isctem.BackEnd_Sgmc.dto;

import jakarta.validation.constraints.NotBlank;

/** DTOs para a gestao de clientes. */
public final class ClienteDtos {

    private ClienteDtos() {
    }

    public record NovoClienteRequest(
            @NotBlank(message = "O nome do cliente é obrigatório") String nome,
            String nuit,
            String telefone,
            String email,
            String endereco) {
    }
}
