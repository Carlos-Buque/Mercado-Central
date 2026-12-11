package mz.isctem.BackEnd_Sgmc.model;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

/** Um produto com o seu estado de inspeccao (vw_produtos_inspeccao). */
public record ProdutoInspecao(
        Long codProduto,
        String descricao,
        String marca,
        String tipoCategoria,
        LocalDate prazoValidade,
        String estadoValidade,
        String resultadoInspecao,
        LocalDateTime dataInspecao,
        String observacao,
        List<Long> lojas) {
}
