package mz.isctem.BackEnd_Sgmc.service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

import org.springframework.stereotype.Service;

import mz.isctem.BackEnd_Sgmc.model.Categoria;
import mz.isctem.BackEnd_Sgmc.model.ProdutoAlerta;
import mz.isctem.BackEnd_Sgmc.model.ProdutoInspecao;
import mz.isctem.BackEnd_Sgmc.model.ProdutoStock;
import mz.isctem.BackEnd_Sgmc.model.Subcategoria;
import mz.isctem.BackEnd_Sgmc.repository.ProdutoRepository;

@Service
public class ProdutoService {

    private final ProdutoRepository produtoRepository;

    public ProdutoService(ProdutoRepository produtoRepository) {
        this.produtoRepository = produtoRepository;
    }

    public List<ProdutoStock> listarStock() {
        return produtoRepository.listarStock();
    }

    public List<ProdutoAlerta> listarAlertas() {
        return produtoRepository.listarAlertas();
    }

    public List<ProdutoInspecao> listarInspecoes() {
        return produtoRepository.listarInspecoes();
    }

    public Long registar(String descricao, String localFabrico, String marca, BigDecimal peso, Long categoriaId,
            LocalDate prazoValidade) {
        return produtoRepository.registar(descricao, localFabrico, marca, peso, categoriaId, prazoValidade);
    }

    public void apagar(Long codProduto) {
        produtoRepository.apagar(codProduto);
    }

    public List<Categoria> listarCategorias() {
        return produtoRepository.listarCategorias();
    }

    public List<Subcategoria> listarSubcategorias() {
        return produtoRepository.listarSubcategorias();
    }

    public Long registarCategoria(String tipoCategoria) {
        return produtoRepository.registarCategoria(tipoCategoria);
    }

    public Long registarSubcategoria(String tipoSubcategoria, Long categoriaId) {
        return produtoRepository.registarSubcategoria(tipoSubcategoria, categoriaId);
    }
}
