package mz.isctem.BackEnd_Sgmc.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;

import mz.isctem.BackEnd_Sgmc.dto.ProdutoDtos.NovaCategoriaRequest;
import mz.isctem.BackEnd_Sgmc.dto.ProdutoDtos.NovaSubcategoriaRequest;
import mz.isctem.BackEnd_Sgmc.dto.ProdutoDtos.NovoProdutoRequest;
import mz.isctem.BackEnd_Sgmc.model.Categoria;
import mz.isctem.BackEnd_Sgmc.model.ProdutoAlerta;
import mz.isctem.BackEnd_Sgmc.model.ProdutoInspecao;
import mz.isctem.BackEnd_Sgmc.model.ProdutoStock;
import mz.isctem.BackEnd_Sgmc.model.Subcategoria;
import mz.isctem.BackEnd_Sgmc.service.ProdutoService;

/** Produtos, categorias e subcategorias. */
@RestController
@RequestMapping("/api")
public class ProdutoController {

    private final ProdutoService produtoService;

    public ProdutoController(ProdutoService produtoService) {
        this.produtoService = produtoService;
    }

    @GetMapping("/produtos")
    public List<ProdutoStock> listar() {
        return produtoService.listarStock();
    }

    /** Produtos expirados, a expirar em 7 dias ou com stock baixo. */
    @GetMapping("/produtos/alertas")
    public List<ProdutoAlerta> listarAlertas() {
        return produtoService.listarAlertas();
    }

    /** Inspecção de produtos (ecrãs de administração). */
    @GetMapping("/produtos/inspecoes")
    public List<ProdutoInspecao> listarInspecoes() {
        return produtoService.listarInspecoes();
    }

    @PostMapping("/produtos")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> registar(@Valid @RequestBody NovoProdutoRequest pedido) {
        Long codProduto = produtoService.registar(pedido.descricao(), pedido.localFabrico(), pedido.marca(),
                pedido.peso(), pedido.categoriaId(), pedido.prazoValidade());
        return Map.of("codProduto", codProduto);
    }

    @DeleteMapping("/produtos/{cod}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void apagar(@PathVariable("cod") Long cod) {
        produtoService.apagar(cod);
    }

    @GetMapping("/categorias")
    public List<Categoria> listarCategorias() {
        return produtoService.listarCategorias();
    }

    @GetMapping("/subcategorias")
    public List<Subcategoria> listarSubcategorias() {
        return produtoService.listarSubcategorias();
    }

    /** So Adm. */
    @PostMapping("/categorias")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> registarCategoria(@Valid @RequestBody NovaCategoriaRequest pedido) {
        Long categoriaId = produtoService.registarCategoria(pedido.tipoCategoria());
        return Map.of("categoriaId", categoriaId);
    }

    /** So Adm. */
    @PostMapping("/categorias/{id}/subcategorias")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> registarSubcategoria(@PathVariable("id") Long id,
            @Valid @RequestBody NovaSubcategoriaRequest pedido) {
        Long subcategoriaId = produtoService.registarSubcategoria(pedido.tipoSubcategoria(), id);
        return Map.of("subcategoriaId", subcategoriaId);
    }
}
