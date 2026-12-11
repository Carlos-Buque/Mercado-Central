package mz.isctem.BackEnd_Sgmc.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;

import mz.isctem.BackEnd_Sgmc.dto.VendedorDtos.NovaLicencaRequest;
import mz.isctem.BackEnd_Sgmc.dto.VendedorDtos.NovoVendedorRequest;
import mz.isctem.BackEnd_Sgmc.dto.VendedorDtos.RenovarLicencaRequest;
import mz.isctem.BackEnd_Sgmc.dto.VendedorDtos.TransferirVendedorRequest;
import mz.isctem.BackEnd_Sgmc.model.Licenca;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.model.Vendedor;
import mz.isctem.BackEnd_Sgmc.model.VendedorDetalhe;
import mz.isctem.BackEnd_Sgmc.service.VendedorService;

/** Vendedores e licencas. O user de loja so mexe nos da sua loja. */
@RestController
@RequestMapping("/api")
public class VendedorController {

    private final VendedorService vendedorService;

    public VendedorController(VendedorService vendedorService) {
        this.vendedorService = vendedorService;
    }

    @GetMapping("/vendedores")
    public List<Vendedor> listar(@AuthenticationPrincipal UsuarioAutenticado usuario) {
        return vendedorService.listar(usuario);
    }

    /** Lista completa com contrato, licencas e rotas (ecra Vendedores da loja). */
    @GetMapping("/vendedores/detalhes")
    public List<VendedorDetalhe> listarDetalhes(
            @AuthenticationPrincipal UsuarioAutenticado usuario,
            @RequestParam(name = "lojaId", required = false) Long lojaId) {
        return vendedorService.listarDetalhes(usuario, lojaId);
    }

    @GetMapping("/vendedores/loja/{lojaId}/detalhes")
    public List<VendedorDetalhe> listarDetalhesPorPath(
            @AuthenticationPrincipal UsuarioAutenticado usuario,
            @PathVariable("lojaId") Long lojaId) {
        return vendedorService.listarDetalhes(usuario, lojaId);
    }

    @PostMapping("/vendedores")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> registar(@AuthenticationPrincipal UsuarioAutenticado usuario,
            @Valid @RequestBody NovoVendedorRequest pedido) {
        Long idVendedor = vendedorService.registar(usuario, pedido);
        return Map.of("idVendedor", idVendedor);
    }

    @DeleteMapping("/vendedores/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void apagar(@AuthenticationPrincipal UsuarioAutenticado usuario, @PathVariable("id") Long id) {
        vendedorService.apagar(usuario, id);
    }

    /** So Adm: muda o vendedor para outra loja (que tem de estar sem vendedor). */
    @PutMapping("/vendedores/{id}/loja")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void transferir(@PathVariable("id") Long id, @Valid @RequestBody TransferirVendedorRequest pedido) {
        vendedorService.transferir(id, pedido.novaLojaId());
    }

    @GetMapping("/licencas")
    public List<Licenca> listarLicencas(@AuthenticationPrincipal UsuarioAutenticado usuario) {
        return vendedorService.listarLicencas(usuario);
    }

    @PostMapping("/vendedores/{id}/licencas")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> registarLicenca(@AuthenticationPrincipal UsuarioAutenticado usuario,
            @PathVariable("id") Long id, @Valid @RequestBody NovaLicencaRequest pedido) {
        Long numLicenca = vendedorService.registarLicenca(usuario, id, pedido.tipo(), pedido.emissao(),
                pedido.validade());
        return Map.of("numLicenca", numLicenca);
    }

    @PutMapping("/licencas/{num}/renovar")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void renovarLicenca(@AuthenticationPrincipal UsuarioAutenticado usuario, @PathVariable("num") Long num,
            @Valid @RequestBody RenovarLicencaRequest pedido) {
        vendedorService.renovarLicenca(usuario, num, pedido.novaValidade());
    }
}
