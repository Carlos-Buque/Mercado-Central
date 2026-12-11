package mz.isctem.BackEnd_Sgmc.service;

import java.math.BigDecimal;
import java.util.List;

import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.exception.NaoEncontradoException;
import mz.isctem.BackEnd_Sgmc.exception.PedidoInvalidoException;
import mz.isctem.BackEnd_Sgmc.model.ItemVenda;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.model.VendaDetalhe;
import mz.isctem.BackEnd_Sgmc.model.VendaResumo;
import mz.isctem.BackEnd_Sgmc.repository.VendaRepository;
import mz.isctem.BackEnd_Sgmc.repository.VendedorRepository;

/**
 * Vendas. Uma venda faz-se em passos: iniciar -> adicionar itens (varios) -> (remover item / cancelar).
 * O total, o historico e o stock sao calculados pela base de dados (procedures e triggers).
 */
@Service
public class VendaService {

    private final VendaRepository vendaRepository;
    private final VendedorRepository vendedorRepository;
    private final AcessoService acesso;

    public VendaService(VendaRepository vendaRepository, VendedorRepository vendedorRepository, AcessoService acesso) {
        this.vendaRepository = vendaRepository;
        this.vendedorRepository = vendedorRepository;
        this.acesso = acesso;
    }

    public List<VendaResumo> listar(UsuarioAutenticado usuario) {
        if (usuario.ehAdmin()) {
            return vendaRepository.listar();
        }
        return vendaRepository.listarPorLoja(usuario.lojaId());
    }

    /** Venda completa (cabecalho + itens): serve de recibo. */
    public VendaDetalhe detalhe(UsuarioAutenticado usuario, Long idTransacao) {
        verificarVenda(usuario, idTransacao);
        List<VendaResumo> resumo = vendaRepository.buscarResumo(idTransacao);
        if (resumo.isEmpty()) {
            throw new NaoEncontradoException("A venda " + idTransacao + " nao existe.");
        }
        List<ItemVenda> itens = vendaRepository.listarItens(idTransacao);
        return new VendaDetalhe(resumo.get(0), itens);
    }

    /**
     * Inicia uma venda.
     * User de loja: o vendedor e o da sua loja. Adm: tem de indicar o vendedor.
     */
    public Long iniciar(UsuarioAutenticado usuario, Long idVendedorPedido) {
        Long idVendedor;
        if (usuario.ehAdmin()) {
            if (idVendedorPedido == null) {
                throw new PedidoInvalidoException("Indique o vendedor (idVendedor).");
            }
            acesso.exigirExistente(vendedorRepository.lojaDoVendedor(idVendedorPedido), "vendedor");
            idVendedor = idVendedorPedido;
        } else if (idVendedorPedido != null) {
            Long loja = acesso.exigirExistente(vendedorRepository.lojaDoVendedor(idVendedorPedido), "vendedor");
            if (!loja.equals(usuario.lojaId())) {
                throw new PedidoInvalidoException("O vendedor " + idVendedorPedido + " nao pertence a sua loja.");
            }
            idVendedor = idVendedorPedido;
        } else {
            idVendedor = vendedorRepository.idVendedorDaLoja(usuario.lojaId());
            if (idVendedor == null) {
                throw new PedidoInvalidoException("A sua loja ainda nao tem vendedor atribuido.");
            }
        }
        return vendaRepository.iniciar(idVendedor);
    }

    public VendaDetalhe adicionarItem(UsuarioAutenticado usuario, Long idTransacao, Long codProduto, Long quantidade,
            BigDecimal precoUnitario) {
        verificarVenda(usuario, idTransacao);
        vendaRepository.adicionarItem(idTransacao, codProduto, quantidade, precoUnitario);
        return detalhe(usuario, idTransacao);
    }

    public VendaDetalhe removerItem(UsuarioAutenticado usuario, Long idTransacao, Long codProduto) {
        verificarVenda(usuario, idTransacao);
        vendaRepository.removerItem(idTransacao, codProduto);
        return detalhe(usuario, idTransacao);
    }

    public void cancelar(UsuarioAutenticado usuario, Long idTransacao) {
        verificarVenda(usuario, idTransacao);
        vendaRepository.cancelar(idTransacao);
    }

    /** A venda existe e e da loja do utilizador (ou o utilizador e Adm). */
    private void verificarVenda(UsuarioAutenticado usuario, Long idTransacao) {
        Long loja = acesso.exigirExistente(vendaRepository.lojaDaVenda(idTransacao), "venda");
        acesso.exigirLoja(usuario, loja);
    }
}
