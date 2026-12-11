package mz.isctem.BackEnd_Sgmc.model;

import java.time.LocalDate;
import java.time.LocalDateTime;

/** Estoque de um produto numa loja (vw_estoque_loja). */
public record EstoqueLoja(
        Long codProduto,
        String descricao,
        String marca,
        String tipoCategoria,
        LocalDate prazoValidade,
        String estadoValidade,
        Long entradas,
        Long recebidas,
        Long enviadas,
        Long perdas,
        Long vendas,
        Long saldo,
        Long stock,
        boolean naLoja,
        String resultadoInspecao,
        LocalDateTime dataInspecao,
        String alerta) {
}
