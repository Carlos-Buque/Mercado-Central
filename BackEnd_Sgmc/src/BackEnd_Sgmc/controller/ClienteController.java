package mz.isctem.BackEnd_Sgmc.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;

import mz.isctem.BackEnd_Sgmc.dto.ClienteDtos.NovoClienteRequest;
import mz.isctem.BackEnd_Sgmc.model.Cliente;
import mz.isctem.BackEnd_Sgmc.service.ClienteService;

/**
 * Gestao de Clientes:
 *   POST   /api/clientes       -> Regista um cliente (devolve {"clienteId": 1})
 *   GET    /api/clientes       -> Lista todos os clientes registados
 *   GET    /api/clientes/{id}  -> Detalhe de um cliente
 *   DELETE /api/clientes/{id}  -> Remove um cliente
 */
@RestController
@RequestMapping("/api/clientes")
public class ClienteController {

    private final ClienteService clienteService;

    public ClienteController(ClienteService clienteService) {
        this.clienteService = clienteService;
    }

    @GetMapping
    public List<Cliente> listar() {
        return clienteService.listar();
    }

    @GetMapping("/{id}")
    public Cliente detalhe(@PathVariable("id") Long id) {
        return clienteService.buscarPorId(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> registar(@Valid @RequestBody NovoClienteRequest pedido) {
        Long clienteId = clienteService.registar(pedido);
        return Map.of("clienteId", clienteId);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void apagar(@PathVariable("id") Long id) {
        clienteService.apagar(id);
    }
}
