package mz.isctem.BackEnd_Sgmc.model;

import java.time.LocalDate;

/** Um cliente registado no sistema. */
public record Cliente(
        Long clienteId,
        String nome,
        String nuit,
        String telefone,
        String email,
        String endereco,
        LocalDate dataRegisto) {
}
