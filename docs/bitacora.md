# Bitácora

Diario de decisiones y hechos del proyecto.

| Fecha | Decisión o hecho | Responsable |
|---|---|---|
| 2026-12-13 | Arquitectura v2 aprobada por el profesor (repositorio único organizado por componentes: backend, mobile, chat, database, docs) | Profesor |
| 2026-12-13 | Fase 1 completada: estructura inicial del repositorio (24 archivos) revisada y aprobada | Profesor |
| 2026-12-14 | Roadmap A → B → C aprobado: primero el producto DAM con MySQL local; después el laboratorio ASIR en repositorio independiente; retos de ingeniería inversa tras cada producto (decisión de la demo) | Profesor |
| 2026-12-14 | La API usará un usuario exclusivo con solo SELECT; la cuenta administrativa nunca se usa en la aplicación (decisión de la demo) | Profesor |
| 2026-12-14 | Repositorio privado hasta preparar el kit de alumno; docs/ es material del profesor (decisión de la demo) | Profesor |
| 2026-12-15 | A2 completada: API REST Spring Boot de solo lectura (GET /api/contenidos con filtros opcionales tipo, genero y q; GET /api/contenidos/{id}); 10 pruebas unitarias (servicio y controlador) en verde, sin MySQL; comprobada contra MySQL 8.4 con la cuenta uditflix_api (solo SELECT): catálogo 12, tipo=video 4, genero=aventura 2, búsqueda sin acentos correcta, detalle 200, id inexistente 404 y tipo no válido 400; corregido en la prueba real el nombre del atributo en la consulta JPQL del repositorio (idContenido en lugar de id_contenido); colección de Postman en backend/postman/ y documentación en docs/api/endpoints.md | Profesor |
