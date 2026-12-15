package com.uditflix.api.contenidos;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.Repository;
import org.springframework.data.repository.query.Param;

/**
 * Repositorio de solo lectura: no expone save, delete ni ningún otro método de escritura.
 */
public interface ContenidoRepository extends Repository<Contenido, String> {

    @Query("""
            select c from Contenido c
            where (:tipo is null or c.tipo = :tipo)
              and (:genero is null or c.genero = :genero)
              and (:q is null or c.titulo like concat('%', :q, '%'))
            order by c.idContenido
            """)
    List<Contenido> buscar(@Param("tipo") String tipo,
            @Param("genero") String genero,
            @Param("q") String q);

    Optional<Contenido> findByIdContenido(String idContenido);
}
