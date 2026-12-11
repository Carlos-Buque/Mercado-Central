package mz.isctem.BackEnd_Sgmc.dto;

import jakarta.validation.constraints.NotBlank;

/** Pedidos do modulo Rotas dos ambulantes. */
public final class RotaDtos {

    private RotaDtos() {
    }

    /** idVendedor: obrigatorio para o Adm (vendedor ambulante); num user de loja e o vendedor da sua loja. */
    public record NovaRotaRequest(
            Long idVendedor) {
    }

    /** dia: Segunda, Terca, Quarta, Quinta, Sexta, Sabado ou Domingo. Horas no formato HH:MM. */
    public record NovoHorarioRequest(
            @NotBlank String dia,
            @NotBlank String inicio,
            @NotBlank String fim) {
    }

    public record NovoPontoRequest(
            @NotBlank String localizacao) {
    }
}
