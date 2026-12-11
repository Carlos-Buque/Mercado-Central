package mz.isctem.BackEnd_Sgmc.model;

/** Horario de uma rota de ambulante (view vw_rotas_ambulantes). */
public record HorarioRota(
        Long rotaId,
        Long idVendedor,
        String vendedor,
        String dia,
        String inicio,
        String fim,
        Long lojaId) {

    public HorarioRota(Long rotaId, Long idVendedor, String vendedor, String dia, String inicio, String fim) {
        this(rotaId, idVendedor, vendedor, dia, inicio, fim, null);
    }
}
