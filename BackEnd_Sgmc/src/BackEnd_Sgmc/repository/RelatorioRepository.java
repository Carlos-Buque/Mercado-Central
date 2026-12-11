package mz.isctem.BackEnd_Sgmc.repository;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import mz.isctem.BackEnd_Sgmc.model.FechoDia;
import mz.isctem.BackEnd_Sgmc.model.TopProduto;
import mz.isctem.BackEnd_Sgmc.model.VendaDiaria;

/** Relatorios (so leitura, pelas views). */
@Repository
public class RelatorioRepository {

    private static final String SELECT_DIARIAS =
            "SELECT dia, loja_id, n_vendas, total_vendido FROM vw_vendas_diarias";

    private final JdbcTemplate jdbc;

    public RelatorioRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<VendaDiaria> vendasDiarias() {
        return jdbc.query(SELECT_DIARIAS + " ORDER BY dia DESC, loja_id", this::mapearDiaria);
    }

    public List<VendaDiaria> vendasDiariasPorLoja(Long lojaId) {
        return jdbc.query(SELECT_DIARIAS + " WHERE loja_id = ? ORDER BY dia DESC", this::mapearDiaria, lojaId);
    }

    public List<TopProduto> topProdutos() {
        return jdbc.query(
                "SELECT cod_produto, descricao, qtd_vendida, receita FROM vw_top_produtos ORDER BY qtd_vendida DESC",
                this::mapearTop);
    }

    public FechoDia fechoDia(String dia, Long lojaId) {
        String sqlVendas = """
                SELECT tr.id_transacao, tr.valor_total
                FROM transacao tr
                JOIN vendedor v ON v.id_vendedor = tr.id_vendedor
                WHERE TO_CHAR(tr.data, 'YYYY-MM-DD') = ?
                  AND (? IS NULL OR v.loja_id = ?)
                """;

        String sqlItens = """
                SELECT pt.cod_produto, NVL(d.descricao, 'Produto ' || pt.cod_produto) AS descricao,
                       SUM(pt.quantidade) AS qtd, SUM(pt.quantidade * pt.preco_unitario) AS total
                FROM produto_transacao pt
                JOIN transacao tr ON tr.id_transacao = pt.id_transacao
                JOIN vendedor v ON v.id_vendedor = tr.id_vendedor
                LEFT JOIN descricao d ON d.cod_produto = pt.cod_produto
                WHERE TO_CHAR(tr.data, 'YYYY-MM-DD') = ?
                  AND (? IS NULL OR v.loja_id = ?)
                GROUP BY pt.cod_produto, d.descricao
                ORDER BY SUM(pt.quantidade) DESC
                """;

        try {
            List<BigDecimal> totais = jdbc.query(
                    sqlVendas,
                    (rs, r) -> Leitor.decimal(rs, "valor_total"),
                    dia, lojaId, lojaId);

            long nVendas = totais.size();
            BigDecimal totalVendido = totais.stream().reduce(BigDecimal.ZERO, BigDecimal::add);

            List<FechoDia.ItemFecho> itens = jdbc.query(
                    sqlItens,
                    (rs, r) -> new FechoDia.ItemFecho(
                            Leitor.longo(rs, "cod_produto"),
                            rs.getString("descricao"),
                            Leitor.longo(rs, "qtd"),
                            Leitor.decimal(rs, "total")),
                    dia, lojaId, lojaId);

            FechoDia.ItemFecho maisVendido = itens.isEmpty() ? null : itens.get(0);
            return new FechoDia(dia, nVendas, totalVendido, itens, maisVendido);
        } catch (Exception ex) {
            return new FechoDia(dia, 0L, BigDecimal.ZERO, List.of(), null);
        }
    }

    private VendaDiaria mapearDiaria(ResultSet rs, int linha) throws SQLException {
        return new VendaDiaria(
                Leitor.data(rs, "dia"),
                Leitor.longo(rs, "loja_id"),
                Leitor.longo(rs, "n_vendas"),
                Leitor.decimal(rs, "total_vendido"));
    }

    private TopProduto mapearTop(ResultSet rs, int linha) throws SQLException {
        return new TopProduto(
                Leitor.longo(rs, "cod_produto"),
                rs.getString("descricao"),
                Leitor.longo(rs, "qtd_vendida"),
                Leitor.decimal(rs, "receita"));
    }
}
