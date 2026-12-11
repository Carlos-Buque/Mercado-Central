package mz.isctem.BackEnd_Sgmc.controller;

import java.util.Map;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import mz.isctem.BackEnd_Sgmc.service.SaudeService;

/** GET /api/saude: publico. Serve para testar se o backend e o Oracle estao ligados. */
@RestController
@RequestMapping("/api/saude")
public class SaudeController {

    private final SaudeService saudeService;

    public SaudeController(SaudeService saudeService) {
        this.saudeService = saudeService;
    }

    @GetMapping
    public Map<String, String> verificar() {
        boolean ligada = saudeService.baseDeDadosLigada();
        return Map.of("backend", "ok", "baseDeDados", ligada ? "ligada" : "sem resposta");
    }
}
