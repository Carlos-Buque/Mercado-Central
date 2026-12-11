package mz.isctem.BackEnd_Sgmc.model;

import java.time.LocalDateTime;

/** Um movimento de estoque da loja (vw_movimentos_loja). */
public record MovimentoLoja(
        String chave,
        LocalDateTime data,
        String tipo,
        Integer sentido,
        Long codProduto,
        String descricao,
        Long quantidade,
        Long nuitId,
        Long lojaOrigemId,
        Long lojaDestinoId,
        Long idTransacao) {
}
