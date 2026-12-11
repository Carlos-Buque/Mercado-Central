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

import mz.isctem.BackEnd_Sgmc.dto.FornecedorDtos.NovaCertificacaoRequest;
import mz.isctem.BackEnd_Sgmc.dto.FornecedorDtos.NovaCompraRequest;
import mz.isctem.BackEnd_Sgmc.dto.FornecedorDtos.NovoContactoRequest;
import mz.isctem.BackEnd_Sgmc.dto.FornecedorDtos.NovoFornecedorRequest;
import mz.isctem.BackEnd_Sgmc.model.Certificacao;
import mz.isctem.BackEnd_Sgmc.model.Fornecedor;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.service.FornecedorService;

/** Fornecedores, certificacoes e compras (entrada de stock). */
@RestController
@RequestMapping("/api")
public class FornecedorController {

    private final FornecedorService fornecedorService;

    public FornecedorController(FornecedorService fornecedorService) {
        this.fornecedorService = fornecedorService;
    }

    @GetMapping("/fornecedores")
    public List<Fornecedor> listar() {
        return fornecedorService.listar();
    }

    @GetMapping("/certificacoes")
    public List<Certificacao> listarCertificacoes() {
        return fornecedorService.listarCertificacoes();
    }

    /** So Adm. */
    @PostMapping("/fornecedores")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> registar(@Valid @RequestBody NovoFornecedorRequest pedido) {
        fornecedorService.registar(pedido.nuitId(), pedido.nome(), pedido.telefone());
        return Map.of("nuitId", pedido.nuitId());
    }

    /** So Adm. */
    @PostMapping("/fornecedores/{nuit}/contactos")
    @ResponseStatus(HttpStatus.CREATED)
    public void adicionarContacto(@PathVariable("nuit") Long nuit, @Valid @RequestBody NovoContactoRequest pedido) {
        fornecedorService.adicionarContacto(nuit, pedido.telefone());
    }

    /** So Adm. */
    @DeleteMapping("/fornecedores/{nuit}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void apagar(@PathVariable("nuit") Long nuit) {
        fornecedorService.apagar(nuit);
    }

    /** So Adm. */
    @PostMapping("/certificacoes")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> registarCertificacao(@Valid @RequestBody NovaCertificacaoRequest pedido) {
        Long certificacaoId = fornecedorService.registarCertificacao(pedido.entidade(), pedido.validade(),
                pedido.nuitId(), pedido.codProduto());
        return Map.of("certificacaoId", certificacaoId);
    }

    /** Compra a um fornecedor: aumenta o stock. User de loja: na sua loja. */
    @PostMapping("/compras-fornecedor")
    @ResponseStatus(HttpStatus.CREATED)
    public void registarCompra(@AuthenticationPrincipal UsuarioAutenticado usuario,
            @Valid @RequestBody NovaCompraRequest pedido) {
        fornecedorService.registarCompra(usuario, pedido.nuitId(), pedido.codProduto(), pedido.quantidade(),
                pedido.lojaId());
    }
}
