package mz.isctem.BackEnd_Sgmc.service;

import java.util.List;

import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.dto.ClienteDtos.NovoClienteRequest;
import mz.isctem.BackEnd_Sgmc.exception.NaoEncontradoException;
import mz.isctem.BackEnd_Sgmc.exception.PedidoInvalidoException;
import mz.isctem.BackEnd_Sgmc.model.Cliente;
import mz.isctem.BackEnd_Sgmc.repository.ClienteRepository;

/** Logica e regras de negocio para a gestao de clientes. */
@Service
public class ClienteService {

    private final ClienteRepository clienteRepository;

    public ClienteService(ClienteRepository clienteRepository) {
        this.clienteRepository = clienteRepository;
    }

    public List<Cliente> listar() {
        return clienteRepository.listar();
    }

    public Cliente buscarPorId(Long clienteId) {
        List<Cliente> lista = clienteRepository.buscarPorId(clienteId);
        if (lista.isEmpty()) {
            throw new NaoEncontradoException("O cliente " + clienteId + " não foi encontrado.");
        }
        return lista.get(0);
    }

    public Long registar(NovoClienteRequest pedido) {
        if (pedido.nome() == null || pedido.nome().trim().isEmpty()) {
            throw new PedidoInvalidoException("O nome do cliente é obrigatório.");
        }
        return clienteRepository.registar(
                pedido.nome().trim(),
                pedido.nuit() != null ? pedido.nuit().trim() : null,
                pedido.telefone() != null ? pedido.telefone().trim() : null,
                pedido.email() != null ? pedido.email().trim() : null,
                pedido.endereco() != null ? pedido.endereco().trim() : null);
    }

    public void apagar(Long clienteId) {
        buscarPorId(clienteId);
        clienteRepository.apagar(clienteId);
    }
}
