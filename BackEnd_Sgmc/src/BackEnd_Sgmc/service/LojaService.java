package mz.isctem.BackEnd_Sgmc.service;

import java.math.BigDecimal;
import java.util.List;

import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.exception.NaoEncontradoException;
import mz.isctem.BackEnd_Sgmc.exception.PedidoInvalidoException;
import mz.isctem.BackEnd_Sgmc.model.AreaLivre;
import mz.isctem.BackEnd_Sgmc.model.Loja;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.repository.LojaRepository;

@Service
public class LojaService {

    private final LojaRepository lojaRepository;

    public LojaService(LojaRepository lojaRepository) {
        this.lojaRepository = lojaRepository;
    }

    /** Adm: todas as lojas. User de loja: so a sua. */
    public List<Loja> listar(UsuarioAutenticado usuario) {
        if (usuario.ehAdmin()) {
            return lojaRepository.listar();
        }
        return lojaRepository.buscarPorId(usuario.lojaId());
    }

    public List<Loja> listarVerificadas() {
        return lojaRepository.listarVerificadas();
    }

    public List<AreaLivre> listarAreasLivres() {
        return lojaRepository.listarAreasLivres();
    }

    public void editarUser(Long userId, String nome, String password) {
        if (nome == null || nome.trim().isEmpty()) {
            throw new PedidoInvalidoException("O nome do utilizador é obrigatório.");
        }
        if (password != null && !password.trim().isEmpty() && password.trim().length() < 6) {
            throw new PedidoInvalidoException("A password deve ter pelo menos 6 caracteres.");
        }
        lojaRepository.editarUser(userId, nome, password);
    }

    public void editarUserDaLoja(Long lojaId, String nome, String password) {
        Long userId = lojaRepository.buscarUserIdPorLojaId(lojaId);
        if (userId == null) {
            throw new NaoEncontradoException("A loja " + lojaId + " não tem utilizador associado.");
        }
        editarUser(userId, nome, password);
    }

    public Long registar(String nome, String password, String localizacao, BigDecimal area) {
        return lojaRepository.registar(nome, password, localizacao, area);
    }

    public void apagar(Long lojaId) {
        lojaRepository.apagar(lojaId);
    }

    public Long registarInspecao(Long lojaId, String tipo, String resultado, String descricao) {
        return lojaRepository.registarInspecao(lojaId, tipo, resultado, descricao);
    }
}
