# database

**Propósito:** Administración de MySQL 8.4.
**Módulo docente:** ASGBD
**Fase prevista:** A1 (ver docs/plan-de-fases.md)
**Estado:** Contenido de A1 incluido. El estado de la fase está en docs/plan-de-fases.md.

## Subcarpetas

- [01-instalacion](01-instalacion/README.md)
- [02-modelo-y-datos](02-modelo-y-datos/README.md)
- [03-usuarios-roles-privilegios](03-usuarios-roles-privilegios/README.md)
- [04-proteccion-basica](04-proteccion-basica/README.md)
- [05-pruebas-y-evidencias](05-pruebas-y-evidencias/README.md)

## Orden de ejecución (A1)

Todos los scripts se ejecutan en DBeaver, **en este orden**:

| Orden | Script | Cuenta | Qué hace |
|---|---|---|---|
| 1 | `02-modelo-y-datos/01_recrear_base.sql` | `root` o `uditflix_admin` | Borra y crea la base `uditflix` vacía (**destructivo**) |
| 2 | `02-modelo-y-datos/02_esquema.sql` | `root` o `uditflix_admin` | Crea la tabla `contenidos` |
| 3 | `02-modelo-y-datos/03_datos_ficticios.sql` | `root` o `uditflix_admin` | Carga 12 contenidos ficticios |
| 4 | `03-usuarios-roles-privilegios/01_usuarios.sql` | `root` | Crea `uditflix_admin` y `uditflix_api` |
| 5 | `05-pruebas-y-evidencias/01_comprobacion.sql` | `root` y `uditflix_api` | Comprueba lo permitido y lo prohibido |

Las contraseñas nunca están en el repositorio. Consulta `03-usuarios-roles-privilegios/README.md`.

Este esquema y estas cuentas son decisiones propias de UDITflix-DEMO. No son el modelo ni los acuerdos de ningún equipo de alumnos.
