package mz.isctem.BackEnd_Sgmc.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.LocalDate;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import mz.isctem.BackEnd_Sgmc.model.Cliente;

/** Repositorio de Clientes: chamada a procedure ou operacao SQL na tabela CLIENTE. */
@Repository
public class ClienteRepository {

    private static final Logger log = LoggerFactory.getLogger(ClienteRepository.class);

    private final JdbcTemplate jdbc;
    private final ExecutorProcedimentos executor;

    public ClienteRepository(JdbcTemplate jdbc, ExecutorProcedimentos executor) {
        this.jdbc = jdbc;
        this.executor = executor;
    }

    /**
     * Regista um novo cliente. Tenta pr_registar_cliente; se nao existir na base de dados,
     * insere directamente na tabela CLIENTE (criando-a automaticamente se necessario).
     */
    public Long registar(String nome, String nuit, String telefone, String email, String endereco) {
        // 1. Tentar executar a procedure se existir
        try {
            SaidasProcedimento saidas = executor.executar("pr_registar_cliente",
                    List.of(Entrada.texto(nome), Entrada.texto(nuit), Entrada.texto(telefone),
                            Entrada.texto(email), Entrada.texto(endereco)),
                    Types.NUMERIC);
            return saidas.numero(0);
        } catch (Exception ex) {
            log.debug("pr_registar_cliente nao disponivel ou falhou, usando SQL directo: {}", ex.getMessage());
        }

        // 2. SQL directo
        assegurarTabela();
        Long novoId = gerarProximoId();
        jdbc.update(
                "INSERT INTO cliente (cliente_id, nome, nuit, telefone, email, endereco, data_registo) VALUES (?, ?, ?, ?, ?, ?, SYSDATE)",
                novoId, nome, nuit, telefone, email, endereco);
        return novoId;
    }

    public List<Cliente> listar() {
        try {
            return jdbc.query(
                    "SELECT cliente_id, nome, nuit, telefone, email, endereco, data_registo FROM cliente ORDER BY nome",
                    this::mapearCliente);
        } catch (DataAccessException ex) {
            log.debug("Tabela cliente ainda nao existe: {}", ex.getMessage());
            return List.of();
        }
    }

    public List<Cliente> buscarPorId(Long clienteId) {
        try {
            return jdbc.query(
                    "SELECT cliente_id, nome, nuit, telefone, email, endereco, data_registo FROM cliente WHERE cliente_id = ?",
                    this::mapearCliente, clienteId);
        } catch (DataAccessException ex) {
            return List.of();
        }
    }

    public void apagar(Long clienteId) {
        jdbc.update("DELETE FROM cliente WHERE cliente_id = ?", clienteId);
    }

    private synchronized void assegurarTabela() {
        try {
            jdbc.execute("SELECT 1 FROM cliente WHERE 1 = 0");
        } catch (Exception e) {
            try {
                jdbc.execute("""
                        CREATE TABLE cliente (
                            cliente_id NUMBER(7) PRIMARY KEY,
                            nome VARCHAR2(100) NOT NULL,
                            nuit VARCHAR2(20),
                            telefone VARCHAR2(30),
                            email VARCHAR2(100),
                            endereco VARCHAR2(150),
                            data_registo DATE DEFAULT SYSDATE
                        )
                        """);
                log.info("Tabela CLIENTE criada com sucesso.");
            } catch (Exception ex) {
                log.warn("Nao foi possivel criar a tabela CLIENTE: {}", ex.getMessage());
            }
        }
    }

    private Long gerarProximoId() {
        try {
            Long max = jdbc.queryForObject("SELECT NVL(MAX(cliente_id), 0) + 1 FROM cliente", Long.class);
            return max != null ? max : 1L;
        } catch (Exception e) {
            return 1L;
        }
    }

    private Cliente mapearCliente(ResultSet rs, int linha) throws SQLException {
        LocalDate dataRegisto = Leitor.data(rs, "data_registo");
        return new Cliente(
                Leitor.longo(rs, "cliente_id"),
                rs.getString("nome"),
                rs.getString("nuit"),
                rs.getString("telefone"),
                rs.getString("email"),
                rs.getString("endereco"),
                dataRegisto);
    }
}
