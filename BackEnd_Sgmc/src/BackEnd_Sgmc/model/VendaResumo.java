package mz.isctem.BackEnd_Sgmc.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/** Uma venda sem os itens (view vw_transacao_total). */
public record VendaResumo(
        Long idTransacao,
        LocalDateTime data,
        Long idVendedor,
        String vendedor,
        Long lojaId,
        BigDecimal valorTotal,
        Long nItens) {
}
