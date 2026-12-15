-- ============================================================================
-- UDITflix-DEMO · A1 · Paso 2: esquema (tabla `contenidos`)
-- ============================================================================
-- Este modelo es solo de UDITflix-DEMO. No es el esquema de ningún equipo.
-- Cuenta: root o uditflix_admin. Ejecutar DESPUÉS de 01_recrear_base.sql.
-- Los nombres van en minúsculas con guiones bajos: así funcionan igual en
-- Windows (donde MySQL guarda los nombres en minúsculas) y en Linux.
-- ============================================================================

CREATE TABLE uditflix.contenidos (
    -- Identificador legible: prefijo del tipo + número (vid-0001, com-0001...)
    id_contenido VARCHAR(40)       NOT NULL,
    titulo       VARCHAR(120)      NOT NULL,
    -- Texto de la ficha de detalle
    descripcion  VARCHAR(500)      NOT NULL,
    -- Tipo de contenido; el CHECK lo limita a cuatro valores
    tipo         VARCHAR(10)       NOT NULL,
    -- Segundo criterio de filtro del catálogo
    genero       VARCHAR(40)       NOT NULL,
    anio         SMALLINT UNSIGNED NOT NULL,
    -- Nombre de archivo ficticio de la carátula (por ejemplo vid-0001.jpg).
    -- La app lo resolverá con sus recursos locales; no hay servidor de imágenes.
    caratula     VARCHAR(120)      NOT NULL,
    -- Momento de la carga, rellenado automáticamente
    fecha_alta   TIMESTAMP         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_contenido),
    -- MySQL aplica los CHECK desde la versión 8.0.16
    CONSTRAINT chk_contenidos_tipo
        CHECK (tipo IN ('VIDEO', 'COMIC', 'IMAGEN', 'JUEGO'))
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;
