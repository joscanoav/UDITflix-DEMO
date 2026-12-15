package com.uditflix.api.contenidos;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

/**
 * Traduce las excepciones de dominio al formato de error JSON de la demo.
 */
@RestControllerAdvice
public class ManejadorErrores {

    @ExceptionHandler(ContenidoNoEncontradoException.class)
    public ResponseEntity<CuerpoError> noEncontrado(ContenidoNoEncontradoException ex) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(new CuerpoError(404, "No encontrado", ex.getMessage()));
    }

    @ExceptionHandler(ParametroNoValidoException.class)
    public ResponseEntity<CuerpoError> parametroNoValido(ParametroNoValidoException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(new CuerpoError(400, "Petición no válida", ex.getMessage()));
    }

    public record CuerpoError(int estado, String error, String mensaje) {
    }
}
