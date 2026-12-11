package mz.isctem.BackEnd_Sgmc.service;

import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.exception.AcessoNegadoException;
import mz.isctem.BackEnd_Sgmc.exception.NaoEncontradoException;
import mz.isctem.BackEnd_Sgmc.exception.PedidoInvalidoException;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;

/**
 * Regras de acesso: o Adm ve e faz tudo; o user de loja so mexe na SUA loja.
 * Todos os servicos usam estes metodos para o garantir.
 */
@Service
public class AcessoService {

    /** Garante que o utilizador pode mexer na loja indicada (o Adm pode sempre). */
    public void exigirLoja(UsuarioAutenticado usuario, Long lojaId) {
        if (usuario.ehAdmin()) {
            return;
        }
        if (usuario.lojaId() == null || !usuario.lojaId().equals(lojaId)) {
            throw new AcessoNegadoException("Nao tem permissao para mexer em dados de outra loja.");
        }
    }

    /**
     * Decide em que loja a operacao se faz.
     * User de loja: e sempre a sua (se enviar outra, e recusado).
     * Adm: tem de indicar a loja.
     */
    public Long lojaEfectiva(UsuarioAutenticado usuario, Long lojaPedida) {
        if (usuario.ehAdmin()) {
            if (lojaPedida == null) {
                throw new PedidoInvalidoException("Indique a loja (lojaId).");
            }
            return lojaPedida;
        }
        if (lojaPedida != null && !lojaPedida.equals(usuario.lojaId())) {
            throw new AcessoNegadoException("Nao tem permissao para mexer em dados de outra loja.");
        }
        return usuario.lojaId();
    }

    /** Se a loja do recurso e null, o recurso nao existe (404). */
    public Long exigirExistente(Long lojaDoRecurso, String nomeDoRecurso) {
        if (lojaDoRecurso == null) {
            throw new NaoEncontradoException("O recurso (" + nomeDoRecurso + ") nao existe.");
        }
        return lojaDoRecurso;
    }
}
