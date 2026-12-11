package mz.isctem.BackEnd_Sgmc.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import mz.isctem.BackEnd_Sgmc.model.HorarioRota;
import mz.isctem.BackEnd_Sgmc.model.PontoVenda;

/** Rotas dos vendedores ambulantes: horarios e pontos de venda. */
@Repository
public class RotaRepository {

    private static final String SELECT_HORARIOS =
            "SELECT rota_id, id_vendedor, vendedor, dia, inicio, fim, loja_id FROM vw_rotas_ambulantes";

    private static final String SELECT_PONTOS =
            "SELECT ponto_id, rota_id, id_vendedor, vendedor, localizacao FROM vw_pontos_venda";

    private final JdbcTemplate jdbc;
    private final ExecutorProcedimentos executor;

    public RotaRepository(JdbcTemplate jdbc, ExecutorProcedimentos executor) {
        this.jdbc = jdbc;
        this.executor = executor;
    }

    // ------------------------------------------------------------ leitura
    public List<HorarioRota> listarHorarios() {
        return jdbc.query(SELECT_HORARIOS + " ORDER BY rota_id, dia", this::mapearHorario);
    }

    public List<HorarioRota> listarHorariosPorLoja(Long lojaId) {
        return jdbc.query(SELECT_HORARIOS
                + " WHERE id_vendedor IN (SELECT id_vendedor FROM vendedor WHERE loja_id = ?) ORDER BY rota_id, dia",
                this::mapearHorario, lojaId);
    }

    public List<PontoVenda> listarPontos() {
        return jdbc.query(SELECT_PONTOS + " ORDER BY rota_id, ponto_id", this::mapearPonto);
    }

    public List<PontoVenda> listarPontosPorLoja(Long lojaId) {
        return jdbc.query(SELECT_PONTOS
                + " WHERE id_vendedor IN (SELECT id_vendedor FROM vendedor WHERE loja_id = ?) ORDER BY rota_id, ponto_id",
                this::mapearPonto, lojaId);
    }

    // ------------------------------------------------------------ a quem pertence (para as permissoes)
    public Long lojaDaRota(Long rotaId) {
        List<Long> resultado = jdbc.queryForList(
                "SELECT v.loja_id FROM rota ro, vendedor v WHERE ro.rota_id = ? AND v.id_vendedor = ro.id_vendedor",
                Long.class, rotaId);
        return resultado.isEmpty() ? null : resultado.get(0);
    }

    public Long lojaDoPonto(Long pontoId) {
        List<Long> resultado = jdbc.queryForList(
                "SELECT v.loja_id FROM ponto_venda pv, rota ro, vendedor v "
                + "WHERE pv.ponto_id = ? AND ro.rota_id = pv.rota_id AND v.id_vendedor = ro.id_vendedor",
                Long.class, pontoId);
        return resultado.isEmpty() ? null : resultado.get(0);
    }

    // ------------------------------------------------------------ escrita (procedures)
    public Long registar(Long idVendedor) {
        SaidasProcedimento saidas = executor.executar("pr_registar_rota",
                List.of(Entrada.numero(idVendedor)), Types.NUMERIC);
        return saidas.numero(0);
    }

    public void adicionarHorario(Long rotaId, String dia, String inicio, String fim) {
        executor.executar("pr_adicionar_horario_rota",
                List.of(Entrada.numero(rotaId), Entrada.texto(dia), Entrada.texto(inicio), Entrada.texto(fim)));
    }

    public Long adicionarPonto(Long rotaId, String localizacao) {
        SaidasProcedimento saidas = executor.executar("pr_adicionar_ponto_venda",
                List.of(Entrada.numero(rotaId), Entrada.texto(localizacao)), Types.NUMERIC);
        return saidas.numero(0);
    }

    public void removerPonto(Long pontoId) {
        executor.executar("pr_remover_ponto_venda", List.of(Entrada.numero(pontoId)));
    }

    public void apagar(Long rotaId) {
        executor.executar("pr_apagar_rota", List.of(Entrada.numero(rotaId)));
    }

    // ------------------------------------------------------------ mapeamento
    private HorarioRota mapearHorario(ResultSet rs, int linha) throws SQLException {
        return new HorarioRota(
                Leitor.longo(rs, "rota_id"),
                Leitor.longo(rs, "id_vendedor"),
                rs.getString("vendedor"),
                rs.getString("dia"),
                rs.getString("inicio"),
                rs.getString("fim"),
                Leitor.longo(rs, "loja_id"));
    }

    private PontoVenda mapearPonto(ResultSet rs, int linha) throws SQLException {
        return new PontoVenda(
                Leitor.longo(rs, "ponto_id"),
                Leitor.longo(rs, "rota_id"),
                Leitor.longo(rs, "id_vendedor"),
                rs.getString("vendedor"),
                rs.getString("localizacao"));
    }
}
