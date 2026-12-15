# Endpoints de la API REST

API REST de solo lectura de UDITflix-DEMO. Sirve el catálogo de la base `uditflix`, creada en la fase A1. No hay paginación: se devuelve el catálogo completo. La carátula es el nombre de archivo ficticio; no hay servidor de imágenes.

## Requisitos del proyecto intermodular y decisiones de la demo

Los **requisitos del proyecto intermodular** los define la coordinación de ciclos: API REST con endpoints de catálogo, detalle y búsqueda, y pruebas unitarias. La demo los cubre en la fase A2.

Las **decisiones propias de UDITflix-DEMO** las toma el profesor: Spring Boot, API de solo lectura, cuenta `uditflix_api` con permiso de `SELECT` exclusivamente y MySQL local. No son requisitos para ningún equipo de alumnos.

## Variables de entorno

La API lee la configuración del entorno. Los valores reales se guardan en un `.env` local, que no se versiona.

| Variable | Uso |
|---|---|
| `MYSQL_HOST` | Servidor MySQL (`localhost` en la demo) |
| `MYSQL_PORT` | Puerto MySQL (`3306` en la demo) |
| `MYSQL_DATABASE` | Base de datos (`uditflix` en la demo) |
| `DB_USER` | Usuario de la API: `uditflix_api` |
| `DB_PASSWORD` | Contraseña del usuario anterior; solo en el entorno local, nunca en el repositorio |
| `API_PORT` | Puerto de la API (`8080` por defecto) |

## GET /api/contenidos

Devuelve el catálogo ordenado por `id_contenido`. Parámetros opcionales y combinables:

| Parámetro | Descripción |
|---|---|
| `tipo` | `VIDEO`, `COMIC`, `IMAGEN` o `JUEGO`, sin distinguir mayúsculas |
| `genero` | Filtro por género |
| `q` | Búsqueda por título: contiene el texto indicado |

Si un parámetro llega vacío se ignora. Las mayúsculas y los acentos los resuelve la colación de MySQL `utf8mb4_0900_ai_ci`. Sin resultados: `200` con lista vacía.

Ejemplo (`GET /api/contenidos?tipo=VIDEO`):

```json
[
  {
    "idContenido": "vid-0001",
    "titulo": "El faro de cristal",
    "descripcion": "Un cartógrafo descubre un faro que ilumina rutas que nadie ha trazado.",
    "tipo": "VIDEO",
    "genero": "Aventura",
    "anio": 2021,
    "caratula": "vid-0001.jpg",
    "fechaAlta": "2026-01-01T10:00:00"
  }
]
```

Código de estado: `200 OK`. Si `tipo` no es válido: `400 Bad Request` con el formato de error indicado más abajo.

## GET /api/contenidos/{id}

Devuelve el detalle de un contenido. Ejemplo (`GET /api/contenidos/vid-0001`):

```json
{
  "idContenido": "vid-0001",
  "titulo": "El faro de cristal",
  "descripcion": "Un cartógrafo descubre un faro que ilumina rutas que nadie ha trazado.",
  "tipo": "VIDEO",
  "genero": "Aventura",
  "anio": 2021,
  "caratula": "vid-0001.jpg",
  "fechaAlta": "2026-01-01T10:00:00"
}
```

Código de estado: `200 OK`. Si el id no existe: `404 Not Found`.

## Formato de error

```json
{
  "estado": 404,
  "error": "No encontrado",
  "mensaje": "No existe ningún contenido con id 'no-existe'."
}
```

Para un `tipo` no válido:

```json
{
  "estado": 400,
  "error": "Petición no válida",
  "mensaje": "El tipo 'SERIE' no es válido. Use VIDEO, COMIC, IMAGEN o JUEGO."
}
```

## Colección de Postman

La colección `backend/postman/uditflix-api.postman_collection.json` usa la variable `baseUrl` con valor `http://localhost:8080` e incluye una petición para cada caso descrito.
