package mz.isctem.BackEnd_Sgmc.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import mz.isctem.BackEnd_Sgmc.model.EstoqueLoja;
import mz.isctem.BackEnd_Sgmc.model.MovimentoLoja;

/** Perdas, transferencias e leitura do estoque de uma loja. */
@Repository
public class EstoqueRepository {

    private final JdbcTemplate jdbc;
    private final ExecutorProcedimentos executor;

    public EstoqueRepository(JdbcTemplate jdbc, ExecutorProcedimentos executor) {
        this.jdbc = jdbc;
        this.executor = executor;
    }

    public void registarPerda(Long codProduto, Long lojaId, Long quantidade) {
        executor.executar("pr_registar_perda",
                List.of(Entrada.numero(codProduto), Entrada.numero(lojaId), Entrada.numero(quantidade)));
    }

    public void transferir(Long lojaOrigem, Long lojaDestino, Long codProduto, Long quantidade) {
        executor.executar("pr_transferir_estoque",
                List.of(Entrada.numero(lojaOrigem), Entrada.numero(lojaDestino), Entrada.numero(codProduto),
                        Entrada.numero(quantidade)));
    }

    public List<EstoqueLoja> listarEstoqueLoja(Long lojaId, boolean todos) {
        String sql = """
                SELECT p.cod_produto, d.descricao, d.marca, c.tipo_categoria, p.prazo_validade,
                       NVL((SELECT SUM(m.quantidade) FROM movimentacao_estoque m WHERE m.loja_id = ? AND m.cod_produto = p.cod_produto AND m.tipo = 'Entrada'), 0) AS entradas,
                       NVL((SELECT SUM(m.quantidade) FROM movimentacao_estoque m JOIN transferencia t ON t.estoque_id = m.estoque_id WHERE t.loja_destino_id = ? AND m.cod_produto = p.cod_produto), 0) AS recebidas,
                       NVL((SELECT SUM(m.quantidade) FROM movimentacao_estoque m WHERE m.loja_id = ? AND m.cod_produto = p.cod_produto AND m.tipo = 'Transferencia'), 0) AS enviadas,
                       NVL((SELECT SUM(m.quantidade) FROM movimentacao_estoque m WHERE m.loja_id = ? AND m.cod_produto = p.cod_produto AND m.tipo = 'Perda'), 0) AS perdas,
                       NVL((SELECT SUM(pt.quantidade) FROM produto_transacao pt JOIN transacao tr ON tr.id_transacao = pt.id_transacao JOIN vendedor v ON v.id_vendedor = tr.id_vendedor WHERE v.loja_id = ? AND pt.cod_produto = p.cod_produto), 0) AS vendas,
                       rs.tipo AS resultado_inspecao,
                       i.data AS data_inspecao
                FROM produto p
                JOIN categoria c ON c.categoria_id = p.categoria_id
                LEFT JOIN descricao d ON d.cod_produto = p.cod_produto
                LEFT JOIN inspecao i ON i.inspecao_id = p.inspecao_id
                LEFT JOIN resultado rs ON rs.inspecao_id = p.inspecao_id
                ORDER BY p.cod_produto
                """;

        try {
            return jdbc.query(sql, (rs, row) -> {
                Long cod = Leitor.longo(rs, "cod_produto");
                String desc = rs.getString("descricao");
                String marca = rs.getString("marca");
                String cat = rs.getString("tipo_categoria");
                LocalDate validade = Leitor.data(rs, "prazo_validade");

                Long ent = Leitor.longo(rs, "entradas");
                Long rec = Leitor.longo(rs, "recebidas");
                Long env = Leitor.longo(rs, "enviadas");
                Long per = Leitor.longo(rs, "perdas");
                Long ven = Leitor.longo(rs, "vendas");

                ent = (ent != null) ? ent : 0L;
                rec = (rec != null) ? rec : 0L;
                env = (env != null) ? env : 0L;
                per = (per != null) ? per : 0L;
                ven = (ven != null) ? ven : 0L;

                long saldo = ent + rec - env - per - ven;
                boolean temMovimento = (ent + rec + env + per + ven) > 0;
                boolean naLoja = temMovimento || saldo > 0;

                LocalDate hoje = LocalDate.now();
                boolean expirado = validade != null && validade.isBefore(hoje);
                String estadoVal = expirado ? "Expirado" : "Dentro do prazo";

                String alerta = null;
                if (naLoja) {
                    if (expirado) {
                        alerta = "Expirado";
                    } else if (validade != null && validade.isBefore(hoje.plusDays(7))) {
                        alerta = "Expira em 7 dias";
                    } else if (saldo <= 20) {
                        alerta = "Stock baixo";
                    }
                }

                return new EstoqueLoja(
                        cod, desc, marca, cat, validade, estadoVal,
                        ent, rec, env, per, ven, saldo, saldo, naLoja,
                        rs.getString("resultado_inspecao"),
                        Leitor.dataHora(rs, "data_inspecao"),
                        alerta);
            }, lojaId, lojaId, lojaId, lojaId, lojaId).stream()
                    .filter(e -> todos || e.naLoja())
                    .toList();
        } catch (Exception ex) {
            return List.of();
        }
    }

    public List<MovimentoLoja> listarMovimentosLoja(Long lojaId) {
        String sql = """
                SELECT 'm' || TO_CHAR(m.estoque_id) AS chave, m.data, m.tipo,
                       CASE WHEN m.tipo = 'Entrada' THEN 1 ELSE -1 END AS sentido,
                       m.cod_produto, d.descricao, m.quantidade, m.nuit_id,
                       t.loja_origem_id, t.loja_destino_id, NULL AS id_transacao
                FROM movimentacao_estoque m
                LEFT JOIN transferencia t ON t.estoque_id = m.estoque_id
                LEFT JOIN descricao d ON d.cod_produto = m.cod_produto
                WHERE m.loja_id = ?
                UNION ALL
                SELECT 't' || TO_CHAR(m.estoque_id) AS chave, m.data, 'Transferencia' AS tipo, 1 AS sentido,
                       m.cod_produto, d.descricao, m.quantidade, NULL AS nuit_id,
                       t.loja_origem_id, t.loja_destino_id, NULL AS id_transacao
                FROM movimentacao_estoque m
                JOIN transferencia t ON t.estoque_id = m.estoque_id
                LEFT JOIN descricao d ON d.cod_produto = m.cod_produto
                WHERE t.loja_destino_id = ?
                UNION ALL
                SELECT 'v' || TO_CHAR(pt.produto_transacao_id) AS chave, tr.data, 'Venda' AS tipo, -1 AS sentido,
                       pt.cod_produto, d.descricao, pt.quantidade, NULL AS nuit_id,
                       NULL AS loja_origem_id, NULL AS loja_destino_id, tr.id_transacao
                FROM produto_transacao pt
                JOIN transacao tr ON tr.id_transacao = pt.id_transacao
                JOIN vendedor v ON v.id_vendedor = tr.id_vendedor
                LEFT JOIN descricao d ON d.cod_produto = pt.cod_produto
                WHERE v.loja_id = ?
                ORDER BY data DESC
                """;

        try {
            return jdbc.query(sql, (rs, row) -> new MovimentoLoja(
                    rs.getString("chave"),
                    Leitor.dataHora(rs, "data"),
                    rs.getString("tipo"),
                    rs.getInt("sentido"),
                    Leitor.longo(rs, "cod_produto"),
                    rs.getString("descricao"),
                    Leitor.longo(rs, "quantidade"),
                    Leitor.longo(rs, "nuit_id"),
                    Leitor.longo(rs, "loja_origem_id"),
                    Leitor.longo(rs, "loja_destino_id"),
                    Leitor.longo(rs, "id_transacao")),
                    lojaId, lojaId, lojaId);
        } catch (Exception ex) {
            return List.of();
        }
    }
}
