package com.uditflix.api.contenidos;

/**
 * Se lanza cuando no existe ningún contenido con el id solicitado.
 */
public class ContenidoNoEncontradoException extends RuntimeException {

    public ContenidoNoEncontradoException(String id) {
        super("No existe ningún contenido con id '" + id + "'.");
    }
}
