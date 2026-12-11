package mz.isctem.BackEnd_Sgmc.repository;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.LocalDate;
import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import mz.isctem.BackEnd_Sgmc.model.Categoria;
import mz.isctem.BackEnd_Sgmc.model.ProdutoAlerta;
import mz.isctem.BackEnd_Sgmc.model.ProdutoInspecao;
import mz.isctem.BackEnd_Sgmc.model.ProdutoStock;
import mz.isctem.BackEnd_Sgmc.model.Subcategoria;

/** Produtos, categorias e subcategorias. */
@Repository
public class ProdutoRepository {

    private final JdbcTemplate jdbc;
    private final ExecutorProcedimentos executor;

    public ProdutoRepository(JdbcTemplate jdbc, ExecutorProcedimentos executor) {
        this.jdbc = jdbc;
        this.executor = executor;
    }

    // ------------------------------------------------------------ leitura
    public List<ProdutoStock> listarStock() {
        return jdbc.query(
                "SELECT cod_produto, descricao, marca, tipo_categoria, prazo_validade, entradas, vendas, perdas, stock, "
                + "estado_validade FROM vw_stock_produto ORDER BY cod_produto",
                this::mapearProduto);
    }

    public List<ProdutoAlerta> listarAlertas() {
        return jdbc.query(
                "SELECT cod_produto, descricao, prazo_validade, stock, alerta FROM vw_produtos_alerta ORDER BY alerta, cod_produto",
                this::mapearAlerta);
    }

    public List<ProdutoInspecao> listarInspecoes() {
        String sql = """
                SELECT p.cod_produto, d.descricao, d.marca, c.tipo_categoria, p.prazo_validade,
                       i.data AS data_inspecao, rs.tipo AS resultado_inspecao, ev.descricao AS observacao
                FROM produto p
                JOIN categoria c ON c.categoria_id = p.categoria_id
                LEFT JOIN descricao d ON d.cod_produto = p.cod_produto
                LEFT JOIN inspecao i ON i.inspecao_id = p.inspecao_id
                LEFT JOIN resultado rs ON rs.inspecao_id = p.inspecao_id
                LEFT JOIN eventuais ev ON ev.inspecao_id = p.inspecao_id
                ORDER BY p.cod_produto
                """;
        try {
            return jdbc.query(sql, (rs, row) -> {
                Long cod = Leitor.longo(rs, "cod_produto");
                LocalDate validade = Leitor.data(rs, "prazo_validade");
                String estadoVal = (validade != null && validade.isBefore(LocalDate.now())) ? "Expirado" : "Dentro do prazo";
                List<Long> lojas = buscarLojasDoProduto(cod);
                return new ProdutoInspecao(
                        cod,
                        rs.getString("descricao"),
                        rs.getString("marca"),
                        rs.getString("tipo_categoria"),
                        validade,
                        estadoVal,
                        rs.getString("resultado_inspecao"),
                        Leitor.dataHora(rs, "data_inspecao"),
                        rs.getString("observacao"),
                        lojas);
            });
        } catch (Exception ex) {
            return List.of();
        }
    }

    private List<Long> buscarLojasDoProduto(Long codProduto) {
        try {
            return jdbc.queryForList(
                    "SELECT DISTINCT loja_id FROM movimentacao_estoque WHERE cod_produto = ? AND loja_id IS NOT NULL "
                    + "UNION SELECT DISTINCT t.loja_destino_id FROM movimentacao_estoque m JOIN transferencia t ON t.estoque_id = m.estoque_id WHERE m.cod_produto = ?",
                    Long.class, codProduto, codProduto);
        } catch (Exception ex) {
            return List.of();
        }
    }

    public List<Categoria> listarCategorias() {
        return jdbc.query("SELECT categoria_id, tipo_categoria FROM categoria ORDER BY tipo_categoria",
                this::mapearCategoria);
    }

    public List<Subcategoria> listarSubcategorias() {
        return jdbc.query(
                "SELECT subcategoria_id, tipo_subcategoria, categoria_id FROM subcategoria ORDER BY tipo_subcategoria",
                this::mapearSubcategoria);
    }

    // ------------------------------------------------------------ escrita (procedures)
    public Long registar(String descricao, String localFabrico, String marca, BigDecimal peso, Long categoriaId,
            LocalDate prazoValidade) {
        SaidasProcedimento saidas = executor.executar("pr_registar_produto",
                List.of(Entrada.texto(descricao), Entrada.texto(localFabrico), Entrada.texto(marca),
                        Entrada.numero(peso), Entrada.numero(categoriaId), Entrada.data(prazoValidade)),
                Types.NUMERIC);
        return saidas.numero(0);
    }

    public void apagar(Long codProduto) {
        executor.executar("pr_apagar_produto", List.of(Entrada.numero(codProduto)));
    }

    public Long registarCategoria(String tipoCategoria) {
        SaidasProcedimento saidas = executor.executar("pr_registar_categoria",
                List.of(Entrada.texto(tipoCategoria)), Types.NUMERIC);
        return saidas.numero(0);
    }

    public Long registarSubcategoria(String tipoSubcategoria, Long categoriaId) {
        SaidasProcedimento saidas = executor.executar("pr_registar_subcategoria",
                List.of(Entrada.texto(tipoSubcategoria), Entrada.numero(categoriaId)), Types.NUMERIC);
        return saidas.numero(0);
    }

    // ------------------------------------------------------------ mapeamento
    private ProdutoStock mapearProduto(ResultSet rs, int linha) throws SQLException {
        return new ProdutoStock(
                Leitor.longo(rs, "cod_produto"),
                rs.getString("descricao"),
                rs.getString("marca"),
                rs.getString("tipo_categoria"),
                Leitor.data(rs, "prazo_validade"),
                Leitor.longo(rs, "entradas"),
                Leitor.longo(rs, "vendas"),
                Leitor.longo(rs, "perdas"),
                Leitor.longo(rs, "stock"),
                rs.getString("estado_validade"));
    }

    private ProdutoAlerta mapearAlerta(ResultSet rs, int linha) throws SQLException {
        return new ProdutoAlerta(
                Leitor.longo(rs, "cod_produto"),
                rs.getString("descricao"),
                Leitor.data(rs, "prazo_validade"),
                Leitor.longo(rs, "stock"),
                rs.getString("alerta"));
    }

    private Categoria mapearCategoria(ResultSet rs, int linha) throws SQLException {
        return new Categoria(Leitor.longo(rs, "categoria_id"), rs.getString("tipo_categoria"));
    }

    private Subcategoria mapearSubcategoria(ResultSet rs, int linha) throws SQLException {
        return new Subcategoria(
                Leitor.longo(rs, "subcategoria_id"),
                rs.getString("tipo_subcategoria"),
                Leitor.longo(rs, "categoria_id"));
    }
}
