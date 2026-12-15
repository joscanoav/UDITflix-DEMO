# 04-proteccion-basica

**Propósito:** Protección básica de la base de datos durante el desarrollo de UDITflix-DEMO.
**Módulo docente:** ASGBD
**Fase prevista:** A1 (ver docs/plan-de-fases.md)
**Estado:** Contenido de A1 incluido. El estado de la fase está en docs/plan-de-fases.md.

## Qué es y qué no es

Es una protección **operativa y mínima**, para no perder el trabajo mientras se desarrolla la demo. No es la práctica didáctica de copias automáticas y restauración: esa práctica pertenece al laboratorio ASIR (Fase B), en un repositorio independiente.

## Qué incluye

1. **Recreación desde cero con los scripts versionados.** Los datos son ficticios, así que el repositorio contiene todo lo necesario para reconstruir la base: ejecutar en DBeaver, en este orden, `02-modelo-y-datos/01_recrear_base.sql`, `02_esquema.sql`, `03_datos_ficticios.sql` y después `03-usuarios-roles-privilegios/01_usuarios.sql` (este último con `root`).
2. **Exportación manual antes de cambios arriesgados.** Se guarda **fuera del repositorio**. El procedimiento exacto se documentará aquí cuando se haya probado.

## Regla

Ninguna copia de la base de datos se guarda dentro del repositorio.
