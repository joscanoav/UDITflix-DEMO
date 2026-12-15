package com.uditflix.api.contenidos;

/**
 * Se lanza cuando un parámetro de la petición no es válido.
 */
public class ParametroNoValidoException extends RuntimeException {

    public ParametroNoValidoException(String mensaje) {
        super(mensaje);
    }
}
