package mz.isctem.BackEnd_Sgmc.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import mz.isctem.BackEnd_Sgmc.model.HorarioRota;
import mz.isctem.BackEnd_Sgmc.model.Licenca;
import mz.isctem.BackEnd_Sgmc.model.PontoVenda;
import mz.isctem.BackEnd_Sgmc.model.Vendedor;
import mz.isctem.BackEnd_Sgmc.model.VendedorDetalhe;

/** Vendedores e licencas. */
@Repository
public class VendedorRepository {

    private static final String SELECT_VENDEDORES =
            "SELECT id_vendedor, nome, nuit, tipo_vendedor, loja_id, localizacao, licencas_validas, licencas_total "
            + "FROM vw_vendedores";

    private static final String SELECT_LICENCAS =
            "SELECT num_licenca, tipo, id_vendedor, vendedor, data_emissao, data_validade, estado "
            + "FROM vw_licencas_estado";

    private final JdbcTemplate jdbc;
    private final ExecutorProcedimentos executor;

    public VendedorRepository(JdbcTemplate jdbc, ExecutorProcedimentos executor) {
        this.jdbc = jdbc;
        this.executor = executor;
    }

    // ------------------------------------------------------------ leitura
    public List<Vendedor> listar() {
        return jdbc.query(SELECT_VENDEDORES + " ORDER BY id_vendedor", this::mapearVendedor);
    }

    public List<Vendedor> listarPorLoja(Long lojaId) {
        return jdbc.query(SELECT_VENDEDORES + " WHERE loja_id = ? ORDER BY id_vendedor", this::mapearVendedor, lojaId);
    }

    public List<Licenca> listarLicencas() {
        return jdbc.query(SELECT_LICENCAS + " ORDER BY data_validade", this::mapearLicenca);
    }

    public List<Licenca> listarLicencasPorLoja(Long lojaId) {
        return jdbc.query(SELECT_LICENCAS
                + " WHERE id_vendedor IN (SELECT id_vendedor FROM vendedor WHERE loja_id = ?) ORDER BY data_validade",
                this::mapearLicenca, lojaId);
    }

    public List<Licenca> listarLicencasPorVendedor(Long idVendedor) {
        return jdbc.query(SELECT_LICENCAS + " WHERE id_vendedor = ? ORDER BY data_validade", this::mapearLicenca, idVendedor);
    }

    /** Lista completa com contrato, licencas e rotas (ecra Vendedores da loja). */
    public List<VendedorDetalhe> listarDetalhesPorLoja(Long lojaId) {
        List<Vendedor> vendedores = (lojaId == null) ? listar() : listarPorLoja(lojaId);
        List<VendedorDetalhe> detalhes = new ArrayList<>();
        LocalDate hoje = LocalDate.now();

        for (Vendedor v : vendedores) {
            Long id = v.idVendedor();

            String nrAlvara = null;
            LocalDate alvaraEmissao = null;
            LocalDate alvaraValidade = null;
            try {
                List<String> doc = jdbc.queryForList("SELECT nr_alvara FROM documentacao WHERE id_vendedor = ?", String.class, id);
                if (!doc.isEmpty()) nrAlvara = doc.get(0);
                List<LocalDate> val = jdbc.query("SELECT data_emissao FROM data_validade WHERE id_vendedor = ?",
                        (rs, r) -> Leitor.data(rs, "data_emissao"), id);
                if (!val.isEmpty()) alvaraEmissao = val.get(0);
                List<LocalDate> valFim = jdbc.query("SELECT data_validade FROM data_validade WHERE id_vendedor = ?",
                        (rs, r) -> Leitor.data(rs, "data_validade"), id);
                if (!valFim.isEmpty()) alvaraValidade = valFim.get(0);
            } catch (Exception ignored) {}

            VendedorDetalhe.ContratoInfo contrato = null;
            Boolean emVigor = null;
            try {
                List<VendedorDetalhe.ContratoInfo> contratos = jdbc.query(
                        "SELECT data_inicio, data_fim FROM data_fim WHERE id_vendedor = ?",
                        (rs, r) -> new VendedorDetalhe.ContratoInfo(Leitor.data(rs, "data_inicio"), Leitor.data(rs, "data_fim")), id);
                if (!contratos.isEmpty()) {
                    contrato = contratos.get(0);
                    if (contrato.dataInicio() != null && contrato.dataFim() != null) {
                        emVigor = !hoje.isBefore(contrato.dataInicio()) && !hoje.isAfter(contrato.dataFim());
                    }
                }
            } catch (Exception ignored) {}

            LocalDate dataNascimento = null;
            String bairro = null;
            String nrCasa = null;
            List<Object[]> registo = jdbc.query("SELECT data_nascimento, bairro, nr_casa FROM registro WHERE id_vendedor = ?",
                    (rs, r) -> new Object[] {Leitor.data(rs, "data_nascimento"), rs.getString("bairro"), rs.getString("nr_casa")}, id);
            if (!registo.isEmpty()) {
                dataNascimento = (LocalDate) registo.get(0)[0];
                bairro = (String) registo.get(0)[1];
                nrCasa = (String) registo.get(0)[2];
            }

            List<Licenca> licencas = listarLicencasPorVendedor(id);
            long validas = licencas.stream().filter(l -> !"Expirada".equalsIgnoreCase(l.estado())).count();
            List<VendedorDetalhe.RotaInfo> rotas = listarRotasDoVendedor(id);

            detalhes.add(new VendedorDetalhe(
                    id, v.nome(), v.nuit(), v.tipoVendedor(), v.lojaId(), v.localizacao(),
                    dataNascimento, bairro, nrCasa,
                    nrAlvara, alvaraEmissao, alvaraValidade, contrato, emVigor,
                    licencas, validas, rotas));
        }
        return detalhes;
    }

    private List<VendedorDetalhe.RotaInfo> listarRotasDoVendedor(Long idVendedor) {
        try {
            List<Long> rotaIds = jdbc.queryForList("SELECT rota_id FROM rota WHERE id_vendedor = ?", Long.class, idVendedor);
            List<VendedorDetalhe.RotaInfo> res = new ArrayList<>();
            for (Long rId : rotaIds) {
                List<HorarioRota> horarios = jdbc.query("SELECT rota_id, id_vendedor, vendedor, dia, inicio, fim FROM vw_rotas_ambulantes WHERE rota_id = ?",
                        (rs, r) -> new HorarioRota(Leitor.longo(rs, "rota_id"), Leitor.longo(rs, "id_vendedor"), rs.getString("vendedor"), rs.getString("dia"), rs.getString("inicio"), rs.getString("fim")), rId);
                List<PontoVenda> pontos = jdbc.query("SELECT ponto_id, rota_id, localizacao FROM ponto_venda WHERE rota_id = ?",
                        (rs, r) -> new PontoVenda(Leitor.longo(rs, "ponto_id"), Leitor.longo(rs, "rota_id"), rs.getString("localizacao")), rId);
                res.add(new VendedorDetalhe.RotaInfo(rId, horarios, pontos));
            }
            return res;
        } catch (Exception ex) {
            return List.of();
        }
    }

    // ------------------------------------------------------------ a quem pertence (para as permissoes)
    /** Loja do vendedor, ou null se o vendedor nao existe. */
    public Long lojaDoVendedor(Long idVendedor) {
        List<Long> resultado = jdbc.queryForList("SELECT loja_id FROM vendedor WHERE id_vendedor = ?", Long.class, idVendedor);
        return resultado.isEmpty() ? null : resultado.get(0);
    }

    /** Vendedor atribuido a uma loja, ou null se a loja ainda nao tem vendedor. */
    public Long idVendedorDaLoja(Long lojaId) {
        List<Long> resultado = jdbc.queryForList("SELECT id_vendedor FROM vendedor WHERE loja_id = ?", Long.class, lojaId);
        return resultado.isEmpty() ? null : resultado.get(0);
    }

    /** Loja a que pertence a licenca, ou null se a licenca nao existe. */
    public Long lojaDaLicenca(Long numLicenca) {
        List<Long> resultado = jdbc.queryForList(
                "SELECT v.loja_id FROM licenca li, vendedor v WHERE li.num_licenca = ? AND v.id_vendedor = li.id_vendedor",
                Long.class, numLicenca);
        return resultado.isEmpty() ? null : resultado.get(0);
    }

    // ------------------------------------------------------------ escrita (procedures)
    public Long registar(Long lojaId, String tipoVendedor, String nome, String nuit, LocalDate dataNascimento,
            String bairro, String nrCasa, String nrAlvara, LocalDate alvaraEmissao, LocalDate alvaraValidade,
            LocalDate dataInicio, LocalDate dataFim) {
        SaidasProcedimento saidas = executor.executar("pr_registar_vendedor",
                List.of(Entrada.numero(lojaId), Entrada.texto(tipoVendedor), Entrada.texto(nome), Entrada.texto(nuit),
                        Entrada.data(dataNascimento), Entrada.texto(bairro), Entrada.texto(nrCasa),
                        Entrada.texto(nrAlvara), Entrada.data(alvaraEmissao), Entrada.data(alvaraValidade),
                        Entrada.data(dataInicio), Entrada.data(dataFim)),
                Types.NUMERIC);
        return saidas.numero(0);
    }

    public void apagar(Long idVendedor) {
        executor.executar("pr_apagar_vendedor", List.of(Entrada.numero(idVendedor)));
    }

    public void transferir(Long idVendedor, Long novaLojaId) {
        executor.executar("pr_transferir_vendedor", List.of(Entrada.numero(idVendedor), Entrada.numero(novaLojaId)));
    }

    public Long registarLicenca(Long idVendedor, String tipo, LocalDate emissao, LocalDate validade) {
        SaidasProcedimento saidas = executor.executar("pr_registar_licenca",
                List.of(Entrada.numero(idVendedor), Entrada.texto(tipo), Entrada.data(emissao), Entrada.data(validade)),
                Types.NUMERIC);
        return saidas.numero(0);
    }

    public void renovarLicenca(Long numLicenca, LocalDate novaValidade) {
        executor.executar("pr_renovar_licenca", List.of(Entrada.numero(numLicenca), Entrada.data(novaValidade)));
    }

    // ------------------------------------------------------------ mapeamento
    private Vendedor mapearVendedor(ResultSet rs, int linha) throws SQLException {
        return new Vendedor(
                Leitor.longo(rs, "id_vendedor"),
                rs.getString("nome"),
                rs.getString("nuit"),
                rs.getString("tipo_vendedor"),
                Leitor.longo(rs, "loja_id"),
                rs.getString("localizacao"),
                Leitor.longo(rs, "licencas_validas"),
                Leitor.longo(rs, "licencas_total"));
    }

    private Licenca mapearLicenca(ResultSet rs, int linha) throws SQLException {
        return new Licenca(
                Leitor.longo(rs, "num_licenca"),
                rs.getString("tipo"),
                Leitor.longo(rs, "id_vendedor"),
                rs.getString("vendedor"),
                Leitor.data(rs, "data_emissao"),
                Leitor.data(rs, "data_validade"),
                rs.getString("estado"));
    }
}
