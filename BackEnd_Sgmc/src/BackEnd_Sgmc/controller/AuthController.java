package mz.isctem.BackEnd_Sgmc.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.context.SecurityContextRepository;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;

import mz.isctem.BackEnd_Sgmc.dto.AuthDtos.LoginRequest;
import mz.isctem.BackEnd_Sgmc.dto.AuthDtos.LoginResponse;
import mz.isctem.BackEnd_Sgmc.dto.AuthDtos.MudarPasswordRequest;
import mz.isctem.BackEnd_Sgmc.model.UsuarioAutenticado;
import mz.isctem.BackEnd_Sgmc.service.AuthService;

/**
 * Autenticacao por sessao.
 *   POST /api/auth/login     -> valida na BD (pr_login), cria a sessao (cookie JSESSIONID)
 *   POST /api/auth/logout    -> termina a sessao
 *   GET  /api/auth/me        -> quem esta autenticado (o React usa isto ao abrir/recarregar)
 *   PUT  /api/auth/password  -> o proprio user muda a password
 */
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;
    private final SecurityContextRepository securityContextRepository;

    public AuthController(AuthService authService, SecurityContextRepository securityContextRepository) {
        this.authService = authService;
        this.securityContextRepository = securityContextRepository;
    }

    @PostMapping("/login")
    public LoginResponse login(@Valid @RequestBody LoginRequest pedido, HttpServletRequest request,
            HttpServletResponse response) {
        UsuarioAutenticado usuario = authService.autenticar(pedido.nome(), pedido.password());

        // Se ja havia uma sessao, muda-lhe o id (protege contra roubo de sessao)
        if (request.getSession(false) != null) {
            request.changeSessionId();
        }

        // "Adm" -> ROLE_ADM ; "Loja" -> ROLE_LOJA (usados no SecurityConfig)
        Authentication autenticacao = UsernamePasswordAuthenticationToken.authenticated(
                usuario, null, List.of(new SimpleGrantedAuthority("ROLE_" + usuario.tipo().toUpperCase())));

        SecurityContext contexto = SecurityContextHolder.createEmptyContext();
        contexto.setAuthentication(autenticacao);
        SecurityContextHolder.setContext(contexto);
        securityContextRepository.saveContext(contexto, request, response);

        return LoginResponse.de(usuario);
    }

    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void logout(HttpServletRequest request) {
        HttpSession sessao = request.getSession(false);
        if (sessao != null) {
            sessao.invalidate();
        }
        SecurityContextHolder.clearContext();
    }

    @GetMapping("/me")
    public LoginResponse eu(@AuthenticationPrincipal UsuarioAutenticado usuario) {
        return LoginResponse.de(usuario);
    }

    @PutMapping("/password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void mudarPassword(@AuthenticationPrincipal UsuarioAutenticado usuario,
            @Valid @RequestBody MudarPasswordRequest pedido) {
        authService.mudarPassword(usuario, pedido.passwordAntiga(), pedido.passwordNova());
    }
}
