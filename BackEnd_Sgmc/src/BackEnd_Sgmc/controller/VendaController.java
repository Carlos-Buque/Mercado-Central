package mz.isctem.BackEnd_Sgmc.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;

import mz.isctem.BackEnd_Sgmc.dto.VendaDtos.NovaVendaRequest;
import mz.isctem.BackEnd_Sgmc.dto.VendaDtos.NovoItemRequest;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.model.VendaDetalhe;
import mz.isctem.BackEnd_Sgmc.model.VendaResumo;
import mz.isctem.BackEnd_Sgmc.service.VendaService;

/**
 * Vendas.
 *   POST   /api/vendas                       inicia uma venda -> {"idTransacao": 7}
 *   POST   /api/vendas/{id}/itens            adiciona um item  -> devolve a venda actualizada
 *   DELETE /api/vendas/{id}/itens/{cod}      remove um item    -> devolve a venda actualizada
 *   DELETE /api/vendas/{id}                  cancela (so vendas de hoje)
 *   GET    /api/vendas                       lista (200 mais recentes)
 *   GET    /api/vendas/{id}                  detalhe = recibo
 */
@RestController
@RequestMapping("/api/vendas")
public class VendaController {

    private final VendaService vendaService;

    public VendaController(VendaService vendaService) {
        this.vendaService = vendaService;
    }

    @GetMapping
    public List<VendaResumo> listar(@AuthenticationPrincipal UsuarioAutenticado usuario) {
        return vendaService.listar(usuario);
    }

    @GetMapping("/{id}")
    public VendaDetalhe detalhe(@AuthenticationPrincipal UsuarioAutenticado usuario, @PathVariable("id") Long id) {
        return vendaService.detalhe(usuario, id);
    }

    /** O corpo e opcional: so o Adm precisa de enviar {"idVendedor": ...}. */
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> iniciar(@AuthenticationPrincipal UsuarioAutenticado usuario,
            @RequestBody(required = false) NovaVendaRequest pedido) {
        Long idVendedor = (pedido == null) ? null : pedido.idVendedor();
        Long idTransacao = vendaService.iniciar(usuario, idVendedor);
        return Map.of("idTransacao", idTransacao);
    }

    @PostMapping("/{id}/itens")
    public VendaDetalhe adicionarItem(@AuthenticationPrincipal UsuarioAutenticado usuario,
            @PathVariable("id") Long id, @Valid @RequestBody NovoItemRequest pedido) {
        return vendaService.adicionarItem(usuario, id, pedido.codProduto(), pedido.quantidade(),
                pedido.precoUnitario());
    }

    @DeleteMapping("/{id}/itens/{cod}")
    public VendaDetalhe removerItem(@AuthenticationPrincipal UsuarioAutenticado usuario, @PathVariable("id") Long id,
            @PathVariable("cod") Long cod) {
        return vendaService.removerItem(usuario, id, cod);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void cancelar(@AuthenticationPrincipal UsuarioAutenticado usuario, @PathVariable("id") Long id) {
        vendaService.cancelar(usuario, id);
    }
}
