package mz.isctem.BackEnd_Sgmc.model;

import java.time.LocalDate;
import java.util.List;

/** Ficha completa do vendedor de uma loja (vendedores_da_loja). */
public record VendedorDetalhe(
        Long idVendedor,
        String nome,
        String nuit,
        String tipoVendedor,
        Long lojaId,
        String localizacao,
        LocalDate dataNascimento,
        String bairro,
        String nrCasa,
        String nrAlvara,
        LocalDate alvaraEmissao,
        LocalDate alvaraValidade,
        ContratoInfo contrato,
        Boolean contratoEmVigor,
        List<Licenca> licencas,
        Long licencasValidas,
        List<RotaInfo> rotas) {

    public record ContratoInfo(LocalDate dataInicio, LocalDate dataFim) {
    }

    public record RotaInfo(Long rotaId, List<HorarioRota> horarios, List<PontoVenda> pontos) {
    }
}
