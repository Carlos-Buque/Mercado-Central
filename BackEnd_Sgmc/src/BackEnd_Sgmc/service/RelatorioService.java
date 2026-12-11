package mz.isctem.BackEnd_Sgmc.service;

import java.util.List;

import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.model.FechoDia;
import mz.isctem.BackEnd_Sgmc.model.TopProduto;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.model.VendaDiaria;
import mz.isctem.BackEnd_Sgmc.repository.RelatorioRepository;

@Service
public class RelatorioService {

    private final RelatorioRepository relatorioRepository;

    public RelatorioService(RelatorioRepository relatorioRepository) {
        this.relatorioRepository = relatorioRepository;
    }

    public List<VendaDiaria> vendasDiarias(UsuarioAutenticado usuario) {
        if (usuario.ehAdmin()) {
            return relatorioRepository.vendasDiarias();
        }
        return relatorioRepository.vendasDiariasPorLoja(usuario.lojaId());
    }

    public List<TopProduto> topProdutos() {
        return relatorioRepository.topProdutos();
    }

    public FechoDia fechoDia(UsuarioAutenticado usuario, String dia, Long lojaPedida) {
        Long lojaId = null;
        if (!usuario.ehAdmin()) {
            lojaId = usuario.lojaId();
        } else if (lojaPedida != null) {
            lojaId = lojaPedida;
        }
        return relatorioRepository.fechoDia(dia, lojaId);
    }
}
