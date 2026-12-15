package com.uditflix.api.contenidos;

import java.time.LocalDateTime;

import org.hibernate.annotations.Immutable;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/**
 * Entidad inmutable que representa una fila de la tabla `contenidos`.
 * La API de esta fase solo lee: no hay métodos de escritura.
 */
@Entity
@Immutable
@Table(name = "contenidos")
public class Contenido {

    @Id
    @Column(name = "id_contenido", nullable = false, length = 40)
    private String idContenido;

    @Column(name = "titulo", nullable = false, length = 120)
    private String titulo;

    @Column(name = "descripcion", nullable = false, length = 500)
    private String descripcion;

    @Column(name = "tipo", nullable = false, length = 10)
    private String tipo;

    @Column(name = "genero", nullable = false, length = 40)
    private String genero;

    @Column(name = "anio", nullable = false)
    private int anio;

    @Column(name = "caratula", nullable = false, length = 120)
    private String caratula;

    @Column(name = "fecha_alta", nullable = false)
    private LocalDateTime fechaAlta;

    protected Contenido() {
    }

    public Contenido(String idContenido, String titulo, String descripcion, String tipo,
            String genero, int anio, String caratula, LocalDateTime fechaAlta) {
        this.idContenido = idContenido;
        this.titulo = titulo;
        this.descripcion = descripcion;
        this.tipo = tipo;
        this.genero = genero;
        this.anio = anio;
        this.caratula = caratula;
        this.fechaAlta = fechaAlta;
    }

    public String getIdContenido() {
        return idContenido;
    }

    public String getTitulo() {
        return titulo;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public String getTipo() {
        return tipo;
    }

    public String getGenero() {
        return genero;
    }

    public int getAnio() {
        return anio;
    }

    public String getCaratula() {
        return caratula;
    }

    public LocalDateTime getFechaAlta() {
        return fechaAlta;
    }
}
