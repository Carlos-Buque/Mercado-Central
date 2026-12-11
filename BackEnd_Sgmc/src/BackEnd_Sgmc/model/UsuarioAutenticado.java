package mz.isctem.BackEnd_Sgmc.model;

/**
 * O utilizador que fez login. Guarda-se na sessao e e o "principal" do Spring Security.
 * tipo: "Adm" (ve tudo) ou "Loja" (so a sua loja, identificada por lojaId).
 */
public record UsuarioAutenticado(
        Long userId,
        String nome,
        String tipo,
        Long lojaId) {

    public boolean ehAdmin() {
        return "Adm".equals(tipo);
    }
}
