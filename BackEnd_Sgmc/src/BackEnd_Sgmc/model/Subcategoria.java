package mz.isctem.BackEnd_Sgmc.model;

/** Subcategoria de produtos. */
public record Subcategoria(
        Long subcategoriaId,
        String tipoSubcategoria,
        Long categoriaId) {
}
