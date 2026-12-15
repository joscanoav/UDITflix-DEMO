package com.uditflix.api.contenidos;

import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * API REST de solo lectura para el catálogo de contenidos.
 */
@RestController
@RequestMapping("/api/contenidos")
public class ContenidoController {

    private final ContenidoService contenidoService;

    public ContenidoController(ContenidoService contenidoService) {
        this.contenidoService = contenidoService;
    }

    @GetMapping
    public List<ContenidoRespuesta> listar(
            @RequestParam(name = "tipo", required = false) String tipo,
            @RequestParam(name = "genero", required = false) String genero,
            @RequestParam(name = "q", required = false) String q) {
        return contenidoService.listar(tipo, genero, q);
    }

    @GetMapping("/{id}")
    public ContenidoRespuesta obtener(@PathVariable String id) {
        return contenidoService.obtener(id);
    }
}
