package mz.isctem.BackEnd_Sgmc.service;

import java.util.List;

import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.model.EstoqueLoja;
import mz.isctem.BackEnd_Sgmc.model.MovimentoLoja;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.repository.EstoqueRepository;

@Service
public class EstoqueService {

    private final EstoqueRepository estoqueRepository;
    private final AcessoService acesso;

    public EstoqueService(EstoqueRepository estoqueRepository, AcessoService acesso) {
        this.estoqueRepository = estoqueRepository;
        this.acesso = acesso;
    }

    public List<EstoqueLoja> listarEstoqueLoja(UsuarioAutenticado usuario, Long lojaPedida, boolean todos) {
        Long lojaId = acesso.lojaEfectiva(usuario, lojaPedida);
        return estoqueRepository.listarEstoqueLoja(lojaId, todos);
    }

    public List<MovimentoLoja> listarMovimentosLoja(UsuarioAutenticado usuario, Long lojaPedida) {
        Long lojaId = acesso.lojaEfectiva(usuario, lojaPedida);
        return estoqueRepository.listarMovimentosLoja(lojaId);
    }

    public void registarPerda(UsuarioAutenticado usuario, Long codProduto, Long lojaPedida, Long quantidade) {
        Long lojaId = acesso.lojaEfectiva(usuario, lojaPedida);
        estoqueRepository.registarPerda(codProduto, lojaId, quantidade);
    }

    /** User de loja: a origem e sempre a sua loja. */
    public void transferir(UsuarioAutenticado usuario, Long lojaOrigemPedida, Long lojaDestino, Long codProduto,
            Long quantidade) {
        Long lojaOrigem = acesso.lojaEfectiva(usuario, lojaOrigemPedida);
        estoqueRepository.transferir(lojaOrigem, lojaDestino, codProduto, quantidade);
    }
}
