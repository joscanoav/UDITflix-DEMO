# backend

**Propósito:** API REST con Java y Spring Boot: catálogo, detalle y búsqueda de contenidos, con persistencia en MySQL, pruebas unitarias y colección de Postman. Proyecto Maven independiente.
**Módulo docente:** PSP
**Fase prevista:** A2 (ver docs/plan-de-fases.md)
**Estado:** Contenido de A2 incluido. El estado de la fase está en docs/plan-de-fases.md.

## Requisitos

- JDK 17 o superior.
- MySQL 8.4 con la base `uditflix` creada en la fase A1.

## Variables de entorno

| Variable | Uso |
|---|---|
| `MYSQL_HOST` | Host de MySQL |
| `MYSQL_PORT` | Puerto de MySQL |
| `MYSQL_DATABASE` | Nombre de la base de datos |
| `DB_USER` | Usuario de la API: `uditflix_api` |
| `DB_PASSWORD` | Contraseña del usuario anterior; no se guarda en el repositorio |
| `API_PORT` | Puerto en el que escucha la API |

## Cómo ejecutar las pruebas

    ./mvnw test

No necesita MySQL.

## Cómo arrancar la API

Define las variables de entorno en la terminal y ejecuta:

    ./mvnw spring-boot:run

## Endpoints

Consulta [../docs/api/endpoints.md](../docs/api/endpoints.md).
