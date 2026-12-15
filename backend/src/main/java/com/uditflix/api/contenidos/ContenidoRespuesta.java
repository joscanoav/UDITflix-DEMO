package com.uditflix.api.contenidos;

import java.time.LocalDateTime;

/**
 * Respuesta JSON con todos los campos de la tabla `contenidos`.
 */
public record ContenidoRespuesta(
        String idContenido,
        String titulo,
        String descripcion,
        String tipo,
        String genero,
        int anio,
        String caratula,
        LocalDateTime fechaAlta) {

    public static ContenidoRespuesta desde(Contenido contenido) {
        return new ContenidoRespuesta(
                contenido.getIdContenido(),
                contenido.getTitulo(),
                contenido.getDescripcion(),
                contenido.getTipo(),
                contenido.getGenero(),
                contenido.getAnio(),
                contenido.getCaratula(),
                contenido.getFechaAlta());
    }
}
