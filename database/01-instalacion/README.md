# 01-instalacion

**Propósito:** Instalación y configuración de MySQL 8.4 en local.
**Módulo docente:** ASGBD
**Fase prevista:** A1 (ver docs/plan-de-fases.md)
**Estado:** Contenido de A1 incluido. El estado de la fase está en docs/plan-de-fases.md.

## Servidor local

UDITflix-DEMO usa un servidor **MySQL Community Server 8.4 (LTS)** instalado en el propio equipo de desarrollo, como servicio de Windows. Versión verificada: 8.4.13.

| Dato | Valor |
|---|---|
| Servidor | `127.0.0.1` |
| Puerto | `3306` |
| Base de datos de la demo | `uditflix` (se crea con los scripts de `02-modelo-y-datos/`) |
| Cliente | DBeaver |

Para comprobar la versión desde DBeaver:

    SELECT VERSION();

Las contraseñas no se guardan en el repositorio.
