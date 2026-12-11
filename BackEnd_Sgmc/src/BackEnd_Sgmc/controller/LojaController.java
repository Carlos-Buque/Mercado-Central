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
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;

import mz.isctem.BackEnd_Sgmc.dto.LojaDtos.EditarUserRequest;
import mz.isctem.BackEnd_Sgmc.dto.LojaDtos.InspecaoRequest;
import mz.isctem.BackEnd_Sgmc.dto.LojaDtos.NovaLojaRequest;
import mz.isctem.BackEnd_Sgmc.model.AreaLivre;
import mz.isctem.BackEnd_Sgmc.model.Loja;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.service.LojaService;

/**
 * Lojas.
 * Adm: ve todas, regista, apaga e inspecciona. User de loja: ve so a sua.
 */
@RestController
@RequestMapping("/api/lojas")
public class LojaController {

    private final LojaService lojaService;

    public LojaController(LojaService lojaService) {
        this.lojaService = lojaService;
    }

    @GetMapping
    public List<Loja> listar(@AuthenticationPrincipal UsuarioAutenticado usuario) {
        return lojaService.listar(usuario);
    }

    /** So Adm: lojas com a ultima inspeccao Conforme. */
    @GetMapping("/verificadas")
    public List<Loja> listarVerificadas() {
        return lojaService.listarVerificadas();
    }

    /** So Adm: areas do mercado disponiveis. */
    @GetMapping("/areas-livres")
    public List<AreaLivre> listarAreasLivres() {
        return lojaService.listarAreasLivres();
    }

    /** So Adm: cria a loja e o user de login dela. */
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> registar(@Valid @RequestBody NovaLojaRequest pedido) {
        Long lojaId = lojaService.registar(pedido.nome(), pedido.password(), pedido.localizacao(), pedido.area());
        return Map.of("lojaId", lojaId);
    }

    /** So Adm: edita o utilizador pelo userId. */
    @PutMapping("/users/{userId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void editarUser(@PathVariable("userId") Long userId, @Valid @RequestBody EditarUserRequest pedido) {
        lojaService.editarUser(userId, pedido.nome(), pedido.password());
    }

    /** So Adm: edita o utilizador pelo lojaId. */
    @PutMapping("/{id}/user")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void editarUserDaLoja(@PathVariable("id") Long id, @Valid @RequestBody EditarUserRequest pedido) {
        lojaService.editarUserDaLoja(id, pedido.nome(), pedido.password());
    }

    /** So Adm. */
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void apagar(@PathVariable("id") Long id) {
        lojaService.apagar(id);
    }

    /** So Adm. */
    @PostMapping("/{id}/inspecoes")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> registarInspecao(@PathVariable("id") Long id, @Valid @RequestBody InspecaoRequest pedido) {
        Long inspecaoId = lojaService.registarInspecao(id, pedido.tipo(), pedido.resultado(), pedido.descricao());
        return Map.of("inspecaoId", inspecaoId);
    }
}
