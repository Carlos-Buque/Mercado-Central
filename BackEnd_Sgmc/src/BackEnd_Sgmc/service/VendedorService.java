package mz.isctem.BackEnd_Sgmc.service;

import java.time.LocalDate;
import java.util.List;

import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.dto.VendedorDtos.NovoVendedorRequest;
import mz.isctem.BackEnd_Sgmc.model.Licenca;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.model.Vendedor;
import mz.isctem.BackEnd_Sgmc.model.VendedorDetalhe;
import mz.isctem.BackEnd_Sgmc.repository.VendedorRepository;

@Service
public class VendedorService {

    private final VendedorRepository vendedorRepository;
    private final AcessoService acesso;

    public VendedorService(VendedorRepository vendedorRepository, AcessoService acesso) {
        this.vendedorRepository = vendedorRepository;
        this.acesso = acesso;
    }

    public List<Vendedor> listar(UsuarioAutenticado usuario) {
        if (usuario.ehAdmin()) {
            return vendedorRepository.listar();
        }
        return vendedorRepository.listarPorLoja(usuario.lojaId());
    }

    public List<VendedorDetalhe> listarDetalhes(UsuarioAutenticado usuario, Long lojaPedida) {
        Long lojaId = acesso.lojaEfectiva(usuario, lojaPedida);
        return vendedorRepository.listarDetalhesPorLoja(lojaId);
    }

    public Long registar(UsuarioAutenticado usuario, NovoVendedorRequest pedido) {
        Long lojaId = acesso.lojaEfectiva(usuario, pedido.lojaId());
        return vendedorRepository.registar(lojaId, pedido.tipoVendedor(), pedido.nome(), pedido.nuit(),
                pedido.dataNascimento(), pedido.bairro(), pedido.nrCasa(), pedido.nrAlvara(),
                pedido.alvaraEmissao(), pedido.alvaraValidade(), pedido.dataInicio(), pedido.dataFim());
    }

    public void apagar(UsuarioAutenticado usuario, Long idVendedor) {
        verificarVendedor(usuario, idVendedor);
        vendedorRepository.apagar(idVendedor);
    }

    /** Mudar o vendedor de loja: so o Adm (a regra esta no SecurityConfig). */
    public void transferir(Long idVendedor, Long novaLojaId) {
        vendedorRepository.transferir(idVendedor, novaLojaId);
    }

    public List<Licenca> listarLicencas(UsuarioAutenticado usuario) {
        if (usuario.ehAdmin()) {
            return vendedorRepository.listarLicencas();
        }
        return vendedorRepository.listarLicencasPorLoja(usuario.lojaId());
    }

    public Long registarLicenca(UsuarioAutenticado usuario, Long idVendedor, String tipo, LocalDate emissao,
            LocalDate validade) {
        verificarVendedor(usuario, idVendedor);
        return vendedorRepository.registarLicenca(idVendedor, tipo, emissao, validade);
    }

    public void renovarLicenca(UsuarioAutenticado usuario, Long numLicenca, LocalDate novaValidade) {
        Long loja = acesso.exigirExistente(vendedorRepository.lojaDaLicenca(numLicenca), "licenca");
        acesso.exigirLoja(usuario, loja);
        vendedorRepository.renovarLicenca(numLicenca, novaValidade);
    }

    /** O vendedor existe e e da loja do utilizador (ou o utilizador e Adm). */
    private void verificarVendedor(UsuarioAutenticado usuario, Long idVendedor) {
        Long loja = acesso.exigirExistente(vendedorRepository.lojaDoVendedor(idVendedor), "vendedor");
        acesso.exigirLoja(usuario, loja);
    }
}
