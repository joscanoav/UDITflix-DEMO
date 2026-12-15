# 05-pruebas-y-evidencias

**Propósito:** Comprobaciones de privilegios y resultados que demuestran que todo funciona.
**Módulo docente:** ASGBD
**Fase prevista:** A1 (ver docs/plan-de-fases.md)
**Estado:** Contenido de A1 incluido. El estado de la fase está en docs/plan-de-fases.md.

## Scripts

| Archivo | Qué hace |
|---|---|
| `01_comprobacion.sql` | Parte A (con `root`): estado de la base y privilegios concedidos. Parte B (con `uditflix_api`): lo permitido y lo prohibido |

## Cómo ejecutar la parte B

1. En DBeaver crea una conexión nueva al servidor local con el usuario `uditflix_api`.
2. Ejecuta **cada sentencia por separado** (`Ctrl + Enter`). Las sentencias prohibidas dan error a propósito.
3. Guarda una captura de cada resultado como evidencia.
