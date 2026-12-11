package mz.isctem.BackEnd_Sgmc.repository;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import mz.isctem.BackEnd_Sgmc.model.AreaLivre;
import mz.isctem.BackEnd_Sgmc.model.Loja;

/** Lojas: leitura pela view vw_lojas_admin; escrita pelas procedures. */
@Repository
public class LojaRepository {

    private static final String SELECT_LOJAS =
            "SELECT l.loja_id, l.localizacao, l.area_ocupada, l.user_id, l.username, "
            + "(SELECT MIN(v.nome) FROM vw_vendedores v WHERE v.loja_id = l.loja_id) AS vendedor, "
            + "(SELECT MIN(v.tipo_vendedor) FROM vw_vendedores v WHERE v.loja_id = l.loja_id) AS tipo_vendedor, "
            + "l.tipo_inspecao, l.data_inspecao, l.resultado_inspecao, l.observacao, l.estado, "
            + "(SELECT COUNT(*) FROM vendedor v WHERE v.loja_id = l.loja_id) AS n_vendedores "
            + "FROM vw_lojas_admin l";

    private static final String SELECT_LOJAS_FALLBACK = SELECT_LOJAS;

    private final JdbcTemplate jdbc;
    private final ExecutorProcedimentos executor;

    public LojaRepository(JdbcTemplate jdbc, ExecutorProcedimentos executor) {
        this.jdbc = jdbc;
        this.executor = executor;
    }

    public List<Loja> listar() {
        try {
            return jdbc.query(SELECT_LOJAS + " ORDER BY l.loja_id", this::mapearLoja);
        } catch (Exception ex) {
            return jdbc.query(SELECT_LOJAS_FALLBACK + " ORDER BY loja_id", this::mapearLoja);
        }
    }

    public List<Loja> listarVerificadas() {
        try {
            return jdbc.query(SELECT_LOJAS + " WHERE l.estado = 'Verificada' ORDER BY l.loja_id", this::mapearLoja);
        } catch (Exception ex) {
            return jdbc.query(SELECT_LOJAS_FALLBACK + " WHERE estado = 'Verificada' ORDER BY loja_id", this::mapearLoja);
        }
    }

    /** Devolve uma lista com 0 ou 1 loja. */
    public List<Loja> buscarPorId(Long lojaId) {
        try {
            return jdbc.query(SELECT_LOJAS + " WHERE l.loja_id = ?", this::mapearLoja, lojaId);
        } catch (Exception ex) {
            return jdbc.query(SELECT_LOJAS_FALLBACK + " WHERE loja_id = ?", this::mapearLoja, lojaId);
        }
    }

    /** Lista areas do mercado que nao tem loja associada. */
    public List<AreaLivre> listarAreasLivres() {
        return jdbc.query(
                "SELECT a.localizacao, a.area_ocupada FROM area a "
                + "WHERE NOT EXISTS (SELECT 1 FROM loja l WHERE l.localizacao = a.localizacao) "
                + "ORDER BY a.localizacao",
                (rs, row) -> new AreaLivre(rs.getString("localizacao"), Leitor.decimal(rs, "area_ocupada")));
    }

    /** Actualiza nome e opcionalmente a password do user. */
    public void editarUser(Long userId, String nome, String password) {
        if (password != null && !password.trim().isEmpty()) {
            jdbc.update("UPDATE users SET nome = ?, password = ? WHERE user_id = ?", nome.trim(), password.trim(), userId);
        } else {
            jdbc.update("UPDATE users SET nome = ? WHERE user_id = ?", nome.trim(), userId);
        }
    }

    public Long buscarUserIdPorLojaId(Long lojaId) {
        List<Long> res = jdbc.queryForList("SELECT user_id FROM loja WHERE loja_id = ?", Long.class, lojaId);
        return res.isEmpty() ? null : res.get(0);
    }

    /** Cria o user (tipo Loja) e a loja ao mesmo tempo. Devolve o id da loja. */
    public Long registar(String nome, String password, String localizacao, BigDecimal area) {
        SaidasProcedimento saidas = executor.executar("pr_registar_loja",
                List.of(Entrada.texto(nome), Entrada.texto(password), Entrada.texto(localizacao), Entrada.numero(area)),
                Types.NUMERIC);
        return saidas.numero(0);
    }

    /** Apaga a loja e o respectivo user. */
    public void apagar(Long lojaId) {
        executor.executar("pr_apagar_loja", List.of(Entrada.numero(lojaId)));
    }

    /** Regista uma inspeccao e devolve o id dela. */
    public Long registarInspecao(Long lojaId, String tipo, String resultado, String descricao) {
        SaidasProcedimento saidas = executor.executar("pr_registar_inspecao_loja",
                List.of(Entrada.numero(lojaId), Entrada.texto(tipo), Entrada.texto(resultado), Entrada.texto(descricao)),
                Types.NUMERIC);
        return saidas.numero(0);
    }

    private Loja mapearLoja(ResultSet rs, int linha) throws SQLException {
        Long nVend = 0L;
        try {
            Long v = Leitor.longo(rs, "n_vendedores");
            if (v != null) nVend = v;
        } catch (Exception ignored) {
        }

        return new Loja(
                Leitor.longo(rs, "loja_id"),
                rs.getString("localizacao"),
                Leitor.decimal(rs, "area_ocupada"),
                Leitor.longo(rs, "user_id"),
                rs.getString("username"),
                rs.getString("vendedor"),
                rs.getString("tipo_vendedor"),
                rs.getString("tipo_inspecao"),
                Leitor.dataHora(rs, "data_inspecao"),
                rs.getString("resultado_inspecao"),
                rs.getString("observacao"),
                rs.getString("estado"),
                nVend);
    }
}
