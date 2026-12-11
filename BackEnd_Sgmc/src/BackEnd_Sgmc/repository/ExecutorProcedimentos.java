package mz.isctem.BackEnd_Sgmc.repository;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Types;
import java.time.LocalDate;
import java.util.List;

import org.springframework.jdbc.core.ConnectionCallback;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/**
 * Chama as PROCEDURES do Oracle (pr_registar_loja, pr_iniciar_venda, ...).
 * Todas as regras do negocio estao nas procedures; aqui so se passam os parametros.
 *
 * Exemplo:
 *   SaidasProcedimento r = executor.executar("pr_iniciar_venda",
 *           List.of(Entrada.numero(3)), Types.NUMERIC);
 *   Long idVenda = r.numero(0);
 *
 * Os parametros de entrada vao primeiro; os de saida (OUT) vem sempre no fim,
 * como em todas as procedures dos scripts 05, 09 e 10.
 * A ligacao esta em auto-commit: cada chamada fica confirmada no fim.
 * Os erros RAISE_APPLICATION_ERROR(-20xxx) chegam aqui como SQLException e sao
 * traduzidos para HTTP no GlobalExceptionHandler.
 */
@Component
public class ExecutorProcedimentos {

    private final JdbcTemplate jdbc;

    public ExecutorProcedimentos(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** Procedure sem parametros OUT. */
    public void executar(String nome, List<Entrada> entradas) {
        executar(nome, entradas, new int[0]);
    }

    /** Procedure com parametros OUT: tiposSaida usa constantes de java.sql.Types. */
    public SaidasProcedimento executar(final String nome, final List<Entrada> entradas, final int... tiposSaida) {
        final int total = entradas.size() + tiposSaida.length;
        final String sql = "{call " + nome + "(" + marcadores(total) + ")}";

        return jdbc.execute(new ConnectionCallback<SaidasProcedimento>() {
            @Override
            public SaidasProcedimento doInConnection(Connection ligacao) throws SQLException {
                try (CallableStatement chamada = ligacao.prepareCall(sql)) {
                    int posicao = 1;
                    for (Entrada entrada : entradas) {
                        ligarEntrada(chamada, posicao, entrada);
                        posicao++;
                    }
                    for (int tipo : tiposSaida) {
                        chamada.registerOutParameter(posicao, tipo);
                        posicao++;
                    }

                    chamada.execute();

                    Object[] valores = new Object[tiposSaida.length];
                    int primeiraSaida = entradas.size() + 1;
                    for (int i = 0; i < tiposSaida.length; i++) {
                        if (tiposSaida[i] == Types.VARCHAR) {
                            valores[i] = chamada.getString(primeiraSaida + i);
                        } else {
                            valores[i] = chamada.getBigDecimal(primeiraSaida + i);
                        }
                    }
                    return new SaidasProcedimento(valores);
                }
            }
        });
    }

    private static String marcadores(int total) {
        StringBuilder texto = new StringBuilder();
        for (int i = 0; i < total; i++) {
            if (i > 0) {
                texto.append(",");
            }
            texto.append("?");
        }
        return texto.toString();
    }

    private static void ligarEntrada(CallableStatement chamada, int posicao, Entrada entrada) throws SQLException {
        if (entrada.valor() == null) {
            chamada.setNull(posicao, entrada.tipoSql());
            return;
        }
        if (entrada.tipoSql() == Types.VARCHAR) {
            chamada.setString(posicao, entrada.valor().toString());
        } else if (entrada.tipoSql() == Types.NUMERIC) {
            chamada.setBigDecimal(posicao, new BigDecimal(entrada.valor().toString()));
        } else if (entrada.tipoSql() == Types.DATE) {
            chamada.setDate(posicao, java.sql.Date.valueOf((LocalDate) entrada.valor()));
        } else {
            chamada.setObject(posicao, entrada.valor());
        }
    }
}
