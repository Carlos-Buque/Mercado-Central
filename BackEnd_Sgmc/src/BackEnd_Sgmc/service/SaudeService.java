package mz.isctem.BackEnd_Sgmc.service;

import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.repository.SaudeRepository;

@Service
public class SaudeService {

    private final SaudeRepository saudeRepository;

    public SaudeService(SaudeRepository saudeRepository) {
        this.saudeRepository = saudeRepository;
    }

    /** true se o Oracle respondeu. */
    public boolean baseDeDadosLigada() {
        Integer resultado = saudeRepository.testarLigacao();
        return resultado != null && resultado == 1;
    }
}
