package mz.isctem.BackEnd_Sgmc.controller;

import java.util.List;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import mz.isctem.BackEnd_Sgmc.model.FechoDia;
import mz.isctem.BackEnd_Sgmc.model.TopProduto;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.model.VendaDiaria;
import mz.isctem.BackEnd_Sgmc.service.RelatorioService;

/** Relatorios para os paineis. */
@RestController
@RequestMapping("/api/relatorios")
public class RelatorioController {

    private final RelatorioService relatorioService;

    public RelatorioController(RelatorioService relatorioService) {
        this.relatorioService = relatorioService;
    }

    /** Adm: todas as lojas. User de loja: so a sua. */
    @GetMapping("/vendas-diarias")
    public List<VendaDiaria> vendasDiarias(@AuthenticationPrincipal UsuarioAutenticado usuario) {
        return relatorioService.vendasDiarias(usuario);
    }

    /** So Adm. */
    @GetMapping("/top-produtos")
    public List<TopProduto> topProdutos() {
        return relatorioService.topProdutos();
    }

    /** Fecho do dia (vendas e produtos vendidos no dia especificado). */
    @GetMapping("/fecho-dia")
    public FechoDia fechoDia(
            @AuthenticationPrincipal UsuarioAutenticado usuario,
            @RequestParam("dia") String dia,
            @RequestParam(name = "lojaId", required = false) Long lojaId) {
        return relatorioService.fechoDia(usuario, dia, lojaId);
    }
}
