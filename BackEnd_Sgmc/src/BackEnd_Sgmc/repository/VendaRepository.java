package mz.isctem.BackEnd_Sgmc.repository;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import mz.isctem.BackEnd_Sgmc.model.ItemVenda;
import mz.isctem.BackEnd_Sgmc.model.VendaResumo;

/** Vendas: iniciar, adicionar/remover itens, cancelar e consultar. */
@Repository
public class VendaRepository {

    private static final String SELECT_VENDAS =
            "SELECT id_transacao, data, id_vendedor, vendedor, loja_id, valor_total, n_itens FROM vw_transacao_total";

    private final JdbcTemplate jdbc;
    private final ExecutorProcedimentos executor;

    public VendaRepository(JdbcTemplate jdbc, ExecutorProcedimentos executor) {
        this.jdbc = jdbc;
        this.executor = executor;
    }

    // ------------------------------------------------------------ leitura
    /** As 200 vendas mais recentes. */
    public List<VendaResumo> listar() {
        return jdbc.query("SELECT * FROM (" + SELECT_VENDAS + " ORDER BY data DESC, id_transacao DESC) WHERE ROWNUM <= 200",
                this::mapearVenda);
    }

    public List<VendaResumo> listarPorLoja(Long lojaId) {
        return jdbc.query("SELECT * FROM (" + SELECT_VENDAS
                + " WHERE loja_id = ? ORDER BY data DESC, id_transacao DESC) WHERE ROWNUM <= 200",
                this::mapearVenda, lojaId);
    }

    /** Devolve uma lista com 0 ou 1 venda. */
    public List<VendaResumo> buscarResumo(Long idTransacao) {
        return jdbc.query(SELECT_VENDAS + " WHERE id_transacao = ?", this::mapearVenda, idTransacao);
    }

    public List<ItemVenda> listarItens(Long idTransacao) {
        return jdbc.query(
                "SELECT cod_produto, descricao, quantidade, preco_unitario, subtotal FROM vw_venda_detalhe "
                + "WHERE id_transacao = ? ORDER BY cod_produto",
                this::mapearItem, idTransacao);
    }

    /** Loja onde foi feita a venda, ou null se a venda nao existe. */
    public Long lojaDaVenda(Long idTransacao) {
        List<Long> resultado = jdbc.queryForList("SELECT loja_id FROM vw_transacao_total WHERE id_transacao = ?",
                Long.class, idTransacao);
        return resultado.isEmpty() ? null : resultado.get(0);
    }

    // ------------------------------------------------------------ escrita (procedures)
    public Long iniciar(Long idVendedor) {
        SaidasProcedimento saidas = executor.executar("pr_iniciar_venda",
                List.of(Entrada.numero(idVendedor)), Types.NUMERIC);
        return saidas.numero(0);
    }

    public void adicionarItem(Long idTransacao, Long codProduto, Long quantidade, BigDecimal precoUnitario) {
        executor.executar("pr_adicionar_item_venda",
                List.of(Entrada.numero(idTransacao), Entrada.numero(codProduto), Entrada.numero(quantidade),
                        Entrada.numero(precoUnitario)));
    }

    public void removerItem(Long idTransacao, Long codProduto) {
        executor.executar("pr_remover_item_venda", List.of(Entrada.numero(idTransacao), Entrada.numero(codProduto)));
    }

    public void cancelar(Long idTransacao) {
        executor.executar("pr_cancelar_venda", List.of(Entrada.numero(idTransacao)));
    }

    // ------------------------------------------------------------ mapeamento
    private VendaResumo mapearVenda(ResultSet rs, int linha) throws SQLException {
        return new VendaResumo(
                Leitor.longo(rs, "id_transacao"),
                Leitor.dataHora(rs, "data"),
                Leitor.longo(rs, "id_vendedor"),
                rs.getString("vendedor"),
                Leitor.longo(rs, "loja_id"),
                Leitor.decimal(rs, "valor_total"),
                Leitor.longo(rs, "n_itens"));
    }

    private ItemVenda mapearItem(ResultSet rs, int linha) throws SQLException {
        return new ItemVenda(
                Leitor.longo(rs, "cod_produto"),
                rs.getString("descricao"),
                Leitor.longo(rs, "quantidade"),
                Leitor.decimal(rs, "preco_unitario"),
                Leitor.decimal(rs, "subtotal"));
    }
}
