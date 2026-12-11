package mz.isctem.BackEnd_Sgmc.dto;

import jakarta.validation.constraints.NotBlank;

import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;

/** Pedidos e respostas do login. */
public final class AuthDtos {

    private AuthDtos() {
    }

    public record LoginRequest(
            @NotBlank String nome,
            @NotBlank String password) {
    }

    public record LoginResponse(
            Long userId,
            String nome,
            String tipo,
            Long lojaId) {

        public static LoginResponse de(UsuarioAutenticado usuario) {
            return new LoginResponse(usuario.userId(), usuario.nome(), usuario.tipo(), usuario.lojaId());
        }
    }

    public record MudarPasswordRequest(
            @NotBlank String passwordAntiga,
            @NotBlank String passwordNova) {
    }
}
