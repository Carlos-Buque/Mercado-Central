package mz.isctem.BackEnd_Sgmc.config;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.context.HttpSessionSecurityContextRepository;
import org.springframework.security.web.context.SecurityContextRepository;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import jakarta.servlet.http.HttpServletResponse;

/**
 * Seguranca da API.
 *
 * - Autenticacao por SESSAO: o login (AuthController) cria a sessao e o browser
 *   guarda o cookie JSESSIONID. Os pedidos seguintes enviam o cookie.
 * - Duas permissoes: ROLE_ADM (Adm) e ROLE_LOJA (user de loja).
 * - Sem login -> 401. Com login mas sem permissao -> 403.
 * - O que o user de loja pode ver/alterar dentro da sua loja e verificado nos servicos (AcessoService).
 * - CSRF desligado: a API e chamada por um frontend separado com JSON; o cookie e SameSite=Lax
 *   e o CORS so aceita as origens configuradas em sgmc.cors.origens.
 */
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Value("${sgmc.cors.origens}")
    private String origensPermitidas;

    /** Guarda o contexto de seguranca (quem esta autenticado) na sessao HTTP. */
    @Bean
    public SecurityContextRepository securityContextRepository() {
        return new HttpSessionSecurityContextRepository();
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http, SecurityContextRepository repositorio)
            throws Exception {
        http
                .csrf(csrf -> csrf.disable())
                .cors(Customizer.withDefaults())
                .securityContext(contexto -> contexto.securityContextRepository(repositorio))
                .authorizeHttpRequests(auth -> auth
                        // publicos
                        .requestMatchers("/api/saude", "/api/auth/login").permitAll()
                        // so Adm
                        .requestMatchers(HttpMethod.GET, "/api/lojas/verificadas", "/api/lojas/areas-livres").hasRole("ADM")
                        .requestMatchers(HttpMethod.POST, "/api/lojas", "/api/lojas/*/inspecoes").hasRole("ADM")
                        .requestMatchers(HttpMethod.PUT, "/api/lojas/users/*", "/api/lojas/*/user").hasRole("ADM")
                        .requestMatchers(HttpMethod.DELETE, "/api/lojas/*").hasRole("ADM")
                        .requestMatchers(HttpMethod.PUT, "/api/vendedores/*/loja").hasRole("ADM")
                        .requestMatchers(HttpMethod.POST, "/api/categorias", "/api/categorias/*/subcategorias")
                                .hasRole("ADM")
                        .requestMatchers(HttpMethod.GET, "/api/relatorios/top-produtos").hasRole("ADM")
                        .requestMatchers(HttpMethod.POST, "/api/certificacoes").hasRole("ADM")
                        // so Loja: os fornecedores sao informacao propria da loja
                        .requestMatchers(HttpMethod.POST, "/api/fornecedores", "/api/fornecedores/*/contactos")
                                .hasRole("LOJA")
                        .requestMatchers(HttpMethod.DELETE, "/api/fornecedores/*").hasRole("LOJA")
                        // tudo o resto: qualquer utilizador autenticado (Adm ou Loja)
                        .anyRequest().authenticated())
                .exceptionHandling(erros -> erros
                        .authenticationEntryPoint((pedido, resposta, excepcao) ->
                                escreverErro(resposta, 401, "Sessao nao iniciada ou expirada. Faca login."))
                        .accessDeniedHandler((pedido, resposta, excepcao) ->
                                escreverErro(resposta, 403, "Nao tem permissao para esta operacao.")));

        return http.build();
    }

    /** Aceita pedidos do frontend (React) com cookies. */
    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        List<String> origens = new ArrayList<>();
        for (String origem : origensPermitidas.split(",")) {
            origens.add(origem.trim());
        }

        CorsConfiguration configuracao = new CorsConfiguration();
        configuracao.setAllowedOriginPatterns(origens);
        configuracao.setAllowedMethods(List.of("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        configuracao.setAllowedHeaders(List.of("*"));
        configuracao.setAllowCredentials(true);

        UrlBasedCorsConfigurationSource fonte = new UrlBasedCorsConfigurationSource();
        fonte.registerCorsConfiguration("/api/**", configuracao);
        return fonte;
    }

    private static void escreverErro(HttpServletResponse resposta, int estado, String mensagem) throws IOException {
        resposta.setStatus(estado);
        resposta.setContentType("application/json;charset=UTF-8");
        resposta.getWriter().write("{\"status\":" + estado + ",\"erro\":\"" + mensagem + "\"}");
    }
}
