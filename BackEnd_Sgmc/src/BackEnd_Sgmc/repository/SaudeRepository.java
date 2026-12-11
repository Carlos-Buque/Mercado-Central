package mz.isctem.BackEnd_Sgmc.repository;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Testa a ligacao ao Oracle. */
@Repository
public class SaudeRepository {

    private final JdbcTemplate jdbc;

    public SaudeRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** Devolve 1 se a BD respondeu. */
    public Integer testarLigacao() {
        return jdbc.queryForObject("SELECT 1 FROM dual", Integer.class);
    }
}
