package mz.isctem.BackEnd_Sgmc.service;

import java.util.List;

import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.exception.PedidoInvalidoException;
import mz.isctem.BackEnd_Sgmc.model.HorarioRota;
import mz.isctem.BackEnd_Sgmc.model.PontoVenda;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.repository.RotaRepository;
import mz.isctem.BackEnd_Sgmc.repository.VendedorRepository;

@Service
public class RotaService {

    private final RotaRepository rotaRepository;
    private final VendedorRepository vendedorRepository;
    private final AcessoService acesso;

    public RotaService(RotaRepository rotaRepository, VendedorRepository vendedorRepository, AcessoService acesso) {
        this.rotaRepository = rotaRepository;
        this.vendedorRepository = vendedorRepository;
        this.acesso = acesso;
    }

    public List<HorarioRota> listarHorarios(UsuarioAutenticado usuario) {
        if (usuario.ehAdmin()) {
            return rotaRepository.listarHorarios();
        }
        return rotaRepository.listarHorariosPorLoja(usuario.lojaId());
    }

    public List<PontoVenda> listarPontos(UsuarioAutenticado usuario) {
        if (usuario.ehAdmin()) {
            return rotaRepository.listarPontos();
        }
        return rotaRepository.listarPontosPorLoja(usuario.lojaId());
    }

    /**
     * Cria uma rota para um ambulante.
     * User de loja: o ambulante e o vendedor da sua loja. Adm: tem de indicar o vendedor.
     * (Se o vendedor nao for ambulante, a procedure recusa.)
     */
    public Long registar(UsuarioAutenticado usuario, Long idVendedorPedido) {
        Long idVendedor;
        if (usuario.ehAdmin()) {
            if (idVendedorPedido == null) {
                throw new PedidoInvalidoException("Indique o vendedor ambulante (idVendedor).");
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
        return rotaRepository.registar(idVendedor);
    }

    public void adicionarHorario(UsuarioAutenticado usuario, Long rotaId, String dia, String inicio, String fim) {
        verificarRota(usuario, rotaId);
        rotaRepository.adicionarHorario(rotaId, dia, inicio, fim);
    }

    public Long adicionarPonto(UsuarioAutenticado usuario, Long rotaId, String localizacao) {
        verificarRota(usuario, rotaId);
        return rotaRepository.adicionarPonto(rotaId, localizacao);
    }

    public void removerPonto(UsuarioAutenticado usuario, Long pontoId) {
        Long loja = acesso.exigirExistente(rotaRepository.lojaDoPonto(pontoId), "ponto de venda");
        acesso.exigirLoja(usuario, loja);
        rotaRepository.removerPonto(pontoId);
    }

    public void apagar(UsuarioAutenticado usuario, Long rotaId) {
        verificarRota(usuario, rotaId);
        rotaRepository.apagar(rotaId);
    }

    private void verificarRota(UsuarioAutenticado usuario, Long rotaId) {
        Long loja = acesso.exigirExistente(rotaRepository.lojaDaRota(rotaId), "rota");
        acesso.exigirLoja(usuario, loja);
    }
}
