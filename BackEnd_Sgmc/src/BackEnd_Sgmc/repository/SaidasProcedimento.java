package mz.isctem.BackEnd_Sgmc.repository;

import java.math.BigDecimal;

/**
 * Os valores de SAIDA (parametros OUT) de uma procedure, pela ordem em que foram pedidos.
 * A posicao 0 e o primeiro OUT, a 1 o segundo, etc.
 */
public class SaidasProcedimento {

    private final Object[] valores;

    public SaidasProcedimento(Object[] valores) {
        this.valores = valores;
    }

    /** Devolve o OUT numerico (ou null se a procedure devolveu NULL). */
    public Long numero(int posicao) {
        Object valor = valores[posicao];
        if (valor == null) {
            return null;
        }
        return ((BigDecimal) valor).longValue();
    }

    /** Devolve o OUT de texto (ou null). */
    public String texto(int posicao) {
        Object valor = valores[posicao];
        if (valor == null) {
            return null;
        }
        return valor.toString();
    }
}
