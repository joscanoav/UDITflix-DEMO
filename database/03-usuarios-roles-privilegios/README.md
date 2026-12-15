# 03-usuarios-roles-privilegios

**Propósito:** Usuarios y privilegios mínimos (los roles se desarrollan en el laboratorio ASIR, Fase B).
**Módulo docente:** ASGBD
**Fase prevista:** A1 (ver docs/plan-de-fases.md)
**Estado:** Contenido de A1 incluido. El estado de la fase está en docs/plan-de-fases.md.

## Scripts

| Archivo | Cuenta | Qué hace |
|---|---|---|
| `01_usuarios.sql` | `root` | Crea `uditflix_admin` (todos los privilegios solo sobre `uditflix`) y `uditflix_api` (solo `SELECT` sobre `uditflix.contenidos`), ambas con origen `localhost` |

## Contraseñas

El script lleva los marcadores `CAMBIAR_CONTRASENA_ADMIN` y `CAMBIAR_CONTRASENA_API`. **Nunca se edita ni se guarda con contraseñas reales.** Copia su contenido a un script nuevo de DBeaver, sustituye los marcadores, ejecútalo y cierra sin guardar.

## Alcance de esta fase

La API usa una cuenta exclusiva de solo lectura; la cuenta administradora no se usa nunca en la aplicación. Los privilegios se conceden directamente a las cuentas. Los roles, las conexiones remotas y el cortafuegos corresponden al laboratorio ASIR (Fase B).
