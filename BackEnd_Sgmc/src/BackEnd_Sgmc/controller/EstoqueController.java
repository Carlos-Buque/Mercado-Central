package mz.isctem.BackEnd_Sgmc.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;

import mz.isctem.BackEnd_Sgmc.dto.EstoqueDtos.NovaPerdaRequest;
import mz.isctem.BackEnd_Sgmc.dto.EstoqueDtos.NovaTransferenciaRequest;
import mz.isctem.BackEnd_Sgmc.model.EstoqueLoja;
import mz.isctem.BackEnd_Sgmc.model.MovimentoLoja;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.service.EstoqueService;

/** Perdas, transferencias e consultas de estoque da loja. */
@RestController
@RequestMapping("/api/estoque")
public class EstoqueController {

    private final EstoqueService estoqueService;

    public EstoqueController(EstoqueService estoqueService) {
        this.estoqueService = estoqueService;
    }

    /** Estoque da loja autenticada (ou da indicada, se Adm). */
    @GetMapping("/loja")
    public List<EstoqueLoja> listarEstoqueLoja(
            @AuthenticationPrincipal UsuarioAutenticado usuario,
            @RequestParam(name = "lojaId", required = false) Long lojaId,
            @RequestParam(name = "todos", defaultValue = "false") boolean todos) {
        return estoqueService.listarEstoqueLoja(usuario, lojaId, todos);
    }

    @GetMapping("/lojas/{lojaId}")
    public List<EstoqueLoja> listarEstoqueLojaPorPath(
            @AuthenticationPrincipal UsuarioAutenticado usuario,
            @PathVariable("lojaId") Long lojaId,
            @RequestParam(name = "todos", defaultValue = "false") boolean todos) {
        return estoqueService.listarEstoqueLoja(usuario, lojaId, todos);
    }

    /** Movimentos de estoque da loja autenticada (ou da indicada, se Adm). */
    @GetMapping("/movimentos")
    public List<MovimentoLoja> listarMovimentos(
            @AuthenticationPrincipal UsuarioAutenticado usuario,
            @RequestParam(name = "lojaId", required = false) Long lojaId) {
        return estoqueService.listarMovimentosLoja(usuario, lojaId);
    }

    @GetMapping("/movimentos/{lojaId}")
    public List<MovimentoLoja> listarMovimentosPorPath(
            @AuthenticationPrincipal UsuarioAutenticado usuario,
            @PathVariable("lojaId") Long lojaId) {
        return estoqueService.listarMovimentosLoja(usuario, lojaId);
    }

    @PostMapping("/perdas")
    @ResponseStatus(HttpStatus.CREATED)
    public void registarPerda(@AuthenticationPrincipal UsuarioAutenticado usuario,
            @Valid @RequestBody NovaPerdaRequest pedido) {
        estoqueService.registarPerda(usuario, pedido.codProduto(), pedido.lojaId(), pedido.quantidade());
    }

    @PostMapping("/transferencias")
    @ResponseStatus(HttpStatus.CREATED)
    public void transferir(@AuthenticationPrincipal UsuarioAutenticado usuario,
            @Valid @RequestBody NovaTransferenciaRequest pedido) {
        estoqueService.transferir(usuario, pedido.lojaOrigem(), pedido.lojaDestino(), pedido.codProduto(), pedido.quantidade());
    }
}
