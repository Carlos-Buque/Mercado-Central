package mz.isctem.BackEnd_Sgmc.model;

/** Ponto de venda de uma rota (view vw_pontos_venda). */
public record PontoVenda(
        Long pontoId,
        Long rotaId,
        Long idVendedor,
        String vendedor,
        String localizacao) {

    public PontoVenda(Long pontoId, Long rotaId, String localizacao) {
        this(pontoId, rotaId, null, null, localizacao);
    }
}
