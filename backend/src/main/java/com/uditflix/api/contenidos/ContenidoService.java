package com.uditflix.api.contenidos;

import java.util.List;
import java.util.Locale;
import java.util.Set;

import org.springframework.stereotype.Service;

/**
 * Lógica de solo lectura del catálogo: normaliza filtros, valida el tipo y mapea la respuesta.
 */
@Service
public class ContenidoService {

    private static final Set<String> TIPOS = Set.of("VIDEO", "COMIC", "IMAGEN", "JUEGO");

    private final ContenidoRepository contenidoRepository;

    public ContenidoService(ContenidoRepository contenidoRepository) {
        this.contenidoRepository = contenidoRepository;
    }

    public List<ContenidoRespuesta> listar(String tipo, String genero, String q) {
        String tipoNormalizado = normalizarTipo(tipo);
        return contenidoRepository.buscar(tipoNormalizado, limpiar(genero), limpiar(q))
                .stream()
                .map(ContenidoRespuesta::desde)
                .toList();
    }

    public ContenidoRespuesta obtener(String id) {
        Contenido contenido = contenidoRepository.findByIdContenido(id)
                .orElseThrow(() -> new ContenidoNoEncontradoException(id));
        return ContenidoRespuesta.desde(contenido);
    }

    private String limpiar(String valor) {
        if (valor == null || valor.isBlank()) {
            return null;
        }
        return valor.trim();
    }

    private String normalizarTipo(String tipo) {
        String limpio = limpiar(tipo);
        if (limpio == null) {
            return null;
        }
        String mayusculas = limpio.toUpperCase(Locale.ROOT);
        if (!TIPOS.contains(mayusculas)) {
            throw new ParametroNoValidoException(
                    "El tipo '" + tipo + "' no es válido. Use VIDEO, COMIC, IMAGEN o JUEGO.");
        }
        return mayusculas;
    }
}
