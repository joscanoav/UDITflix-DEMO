# 02-modelo-y-datos

**Propósito:** Esquema de tablas y datos ficticios (carga de datos).
**Módulo docente:** ASGBD
**Fase prevista:** A1 (ver docs/plan-de-fases.md)
**Estado:** Contenido de A1 incluido. El estado de la fase está en docs/plan-de-fases.md.

## Scripts

| Orden | Archivo | Qué hace |
|---|---|---|
| 1 | `01_recrear_base.sql` | Borra la base `uditflix` (con todos sus datos) y la crea vacía. **Destructivo** |
| 2 | `02_esquema.sql` | Crea la tabla `contenidos` |
| 3 | `03_datos_ficticios.sql` | Carga 12 contenidos ficticios (sin obras ni marcas reales) |

## Cómo ejecutarlos

1. Abre en DBeaver la conexión al servidor local (con `root` la primera vez; después se puede usar `uditflix_admin`).
2. Abre cada script y ejecútalo completo (en DBeaver, «Ejecutar script», `Alt + X`), en el orden indicado.
3. Para empezar de cero, repite los tres pasos y después ejecuta el script de usuarios de `../03-usuarios-roles-privilegios/`.

## Modelo

Tabla `contenidos`:

| Columna | Tipo | Notas |
|---|---|---|
| `id_contenido` | `VARCHAR(40)` | Clave primaria (`vid-0001`, `com-0001`, `img-0001`, `jue-0001`) |
| `titulo` | `VARCHAR(120)` | Obligatorio |
| `descripcion` | `VARCHAR(500)` | Texto de la ficha de detalle |
| `tipo` | `VARCHAR(10)` | `VIDEO`, `COMIC`, `IMAGEN` o `JUEGO` (restricción `CHECK`) |
| `genero` | `VARCHAR(40)` | Segundo criterio de filtro |
| `anio` | `SMALLINT UNSIGNED` | Año |
| `caratula` | `VARCHAR(120)` | Nombre de archivo ficticio de la carátula |
| `fecha_alta` | `TIMESTAMP` | Momento de la carga (automático) |

Este modelo es solo de UDITflix-DEMO. No es el esquema de ningún equipo de alumnos.
