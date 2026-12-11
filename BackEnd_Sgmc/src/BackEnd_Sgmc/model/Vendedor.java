package mz.isctem.BackEnd_Sgmc.model;

/** Um vendedor (view vw_vendedores). */
public record Vendedor(
        Long idVendedor,
        String nome,
        String nuit,
        String tipoVendedor,
        Long lojaId,
        String localizacao,
        Long licencasValidas,
        Long licencasTotal) {
}
