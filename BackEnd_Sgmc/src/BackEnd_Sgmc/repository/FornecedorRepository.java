package mz.isctem.BackEnd_Sgmc.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.LocalDate;
import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import mz.isctem.BackEnd_Sgmc.model.Certificacao;
import mz.isctem.BackEnd_Sgmc.model.Fornecedor;

/** Fornecedores, certificacoes e compras (entradas de stock). */
@Repository
public class FornecedorRepository {

    private final JdbcTemplate jdbc;
    private final ExecutorProcedimentos executor;

    public FornecedorRepository(JdbcTemplate jdbc, ExecutorProcedimentos executor) {
        this.jdbc = jdbc;
        this.executor = executor;
    }

    public List<Fornecedor> listar() {
        return jdbc.query("SELECT f.nuit_id, f.nome, (SELECT COUNT(*) FROM certificacao c WHERE c.nuit_id = f.nuit_id) AS n_certificacoes "
                + "FROM fornecedor f ORDER BY f.nome", this::mapearFornecedor);
    }

    public List<Certificacao> listarCertificacoes() {
        String sql = """
                SELECT c.certificacao_id, c.entidade_emissora, c.validade, c.nuit_id,
                       f.nome AS fornecedor, c.cod_produto, d.descricao AS produto
                FROM certificacao c
                LEFT JOIN fornecedor f ON f.nuit_id = c.nuit_id
                LEFT JOIN descricao d ON d.cod_produto = c.cod_produto
                ORDER BY c.certificacao_id DESC
                """;
        try {
            return jdbc.query(sql, (rs, row) -> new Certificacao(
                    Leitor.longo(rs, "certificacao_id"),
                    rs.getString("entidade_emissora"),
                    Leitor.data(rs, "validade"),
                    Leitor.longo(rs, "nuit_id"),
                    rs.getString("fornecedor"),
                    Leitor.longo(rs, "cod_produto"),
                    rs.getString("produto")));
        } catch (Exception ex) {
            return List.of();
        }
    }

    public void registar(Long nuitId, String nome, String telefone) {
        executor.executar("pr_registar_fornecedor",
                List.of(Entrada.numero(nuitId), Entrada.texto(nome), Entrada.texto(telefone)));
    }

    public void adicionarContacto(Long nuitId, String telefone) {
        executor.executar("pr_add_contacto_fornecedor",
                List.of(Entrada.numero(nuitId), Entrada.texto(telefone)));
    }

    public void apagar(Long nuitId) {
        executor.executar("pr_apagar_fornecedor", List.of(Entrada.numero(nuitId)));
    }

    public Long registarCertificacao(String entidade, LocalDate validade, Long nuitId, Long codProduto) {
        SaidasProcedimento saidas = executor.executar("pr_registar_certificacao",
                List.of(Entrada.texto(entidade), Entrada.data(validade), Entrada.numero(nuitId),
                        Entrada.numero(codProduto)),
                Types.NUMERIC);
        return saidas.numero(0);
    }

    public void registarCompra(Long nuitId, Long codProduto, Long quantidade, Long lojaId) {
        executor.executar("pr_registar_compra_fornecedor",
                List.of(Entrada.numero(nuitId), Entrada.numero(codProduto), Entrada.numero(quantidade),
                        Entrada.numero(lojaId)));
    }

    private Fornecedor mapearFornecedor(ResultSet rs, int linha) throws SQLException {
        Long nuitId = Leitor.longo(rs, "nuit_id");
        List<String> telefones = jdbc.queryForList(
                "SELECT nr_telefone FROM contacto WHERE nuit_id = ? ORDER BY nr_telefone", String.class, nuitId);
        return new Fornecedor(nuitId, rs.getString("nome"), telefones, Leitor.longo(rs, "n_certificacoes"));
    }
}
