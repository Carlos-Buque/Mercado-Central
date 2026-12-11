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

import mz.isctem.BackEnd_Sgmc.dto.RotaDtos.NovaRotaRequest;
import mz.isctem.BackEnd_Sgmc.dto.RotaDtos.NovoHorarioRequest;
import mz.isctem.BackEnd_Sgmc.dto.RotaDtos.NovoPontoRequest;
import mz.isctem.BackEnd_Sgmc.model.HorarioRota;
import mz.isctem.BackEnd_Sgmc.model.PontoVenda;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.service.RotaService;

/** Rotas dos vendedores ambulantes: horarios e pontos de venda. */
@RestController
@RequestMapping("/api/rotas")
public class RotaController {

    private final RotaService rotaService;

    public RotaController(RotaService rotaService) {
        this.rotaService = rotaService;
    }

    @GetMapping
    public List<HorarioRota> listarHorarios(@AuthenticationPrincipal UsuarioAutenticado usuario) {
        return rotaService.listarHorarios(usuario);
    }

    @GetMapping("/pontos")
    public List<PontoVenda> listarPontos(@AuthenticationPrincipal UsuarioAutenticado usuario) {
        return rotaService.listarPontos(usuario);
    }

    /** O corpo e opcional: so o Adm precisa de enviar {"idVendedor": ...}. */
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> registar(@AuthenticationPrincipal UsuarioAutenticado usuario,
            @RequestBody(required = false) NovaRotaRequest pedido) {
        Long idVendedor = (pedido == null) ? null : pedido.idVendedor();
        Long rotaId = rotaService.registar(usuario, idVendedor);
        return Map.of("rotaId", rotaId);
    }

    @PostMapping("/{id}/horarios")
    @ResponseStatus(HttpStatus.CREATED)
    public void adicionarHorario(@AuthenticationPrincipal UsuarioAutenticado usuario, @PathVariable("id") Long id,
            @Valid @RequestBody NovoHorarioRequest pedido) {
        rotaService.adicionarHorario(usuario, id, pedido.dia(), pedido.inicio(), pedido.fim());
    }

    @PostMapping("/{id}/pontos")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> adicionarPonto(@AuthenticationPrincipal UsuarioAutenticado usuario,
            @PathVariable("id") Long id, @Valid @RequestBody NovoPontoRequest pedido) {
        Long pontoId = rotaService.adicionarPonto(usuario, id, pedido.localizacao());
        return Map.of("pontoId", pontoId);
    }

    @DeleteMapping("/pontos/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removerPonto(@AuthenticationPrincipal UsuarioAutenticado usuario, @PathVariable("id") Long id) {
        rotaService.removerPonto(usuario, id);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void apagar(@AuthenticationPrincipal UsuarioAutenticado usuario, @PathVariable("id") Long id) {
        rotaService.apagar(usuario, id);
    }
}
