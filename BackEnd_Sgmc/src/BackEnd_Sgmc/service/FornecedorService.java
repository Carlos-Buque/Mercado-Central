package mz.isctem.BackEnd_Sgmc.service;

import java.time.LocalDate;
import java.util.List;

import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.model.Certificacao;
import mz.isctem.BackEnd_Sgmc.model.Fornecedor;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.repository.FornecedorRepository;

@Service
public class FornecedorService {

    private final FornecedorRepository fornecedorRepository;
    private final AcessoService acesso;

    public FornecedorService(FornecedorRepository fornecedorRepository, AcessoService acesso) {
        this.fornecedorRepository = fornecedorRepository;
        this.acesso = acesso;
    }

    public List<Fornecedor> listar() {
        return fornecedorRepository.listar();
    }

    public List<Certificacao> listarCertificacoes() {
        return fornecedorRepository.listarCertificacoes();
    }

    public void registar(Long nuitId, String nome, String telefone) {
        fornecedorRepository.registar(nuitId, nome, telefone);
    }

    public void adicionarContacto(Long nuitId, String telefone) {
        fornecedorRepository.adicionarContacto(nuitId, telefone);
    }

    public void apagar(Long nuitId) {
        fornecedorRepository.apagar(nuitId);
    }

    public Long registarCertificacao(String entidade, LocalDate validade, Long nuitId, Long codProduto) {
        return fornecedorRepository.registarCertificacao(entidade, validade, nuitId, codProduto);
    }

    /** Compra a um fornecedor: entra stock na loja do utilizador (o Adm indica a loja). */
    public void registarCompra(UsuarioAutenticado usuario, Long nuitId, Long codProduto, Long quantidade,
            Long lojaPedida) {
        Long lojaId = acesso.lojaEfectiva(usuario, lojaPedida);
        fornecedorRepository.registarCompra(nuitId, codProduto, quantidade, lojaId);
    }
}
