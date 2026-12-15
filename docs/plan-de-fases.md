# Plan de fases

Este plan es una decisión propia de UDITflix-DEMO, no un requisito del proyecto intermodular. Los requisitos y su cobertura en la demo están en [vision-y-alcance.md](vision-y-alcance.md).

| Fase | Contenido | Estado |
|---|---|---|
| A0 | Estructura del repositorio (antigua Fase 1) | Completada |
| A0.1 | Ajuste mínimo de la documentación al roadmap | Completada |
| A1 | MySQL 8.4 local: esquema, datos ficticios, usuario administrador y usuario de la API (solo SELECT), recreación desde cero, protección básica y comprobación | Completada |
| A2 | API REST Spring Boot: catálogo, detalle y búsqueda, pruebas unitarias, colección de Postman y documentación de endpoints | Completada |
| A3 | App Flutter: catálogo, ficha, navegación, carga, errores y falta de conexión | Pendiente |
| A4 | Chat Java: servidor con hilos y dos clientes de prueba | Pendiente |
| A5 | Cierre del producto DAM v1.0: puesta en marcha desde cero y documentación técnica | Pendiente |
| B | Laboratorio ASIR (repositorio independiente): se detallará al terminar A5 | Pendiente |
| C | Retos de ingeniería inversa: C1 (DAM) tras A5 y C2 (ASIR) tras terminar B. Se detallarán al llegar | Pendiente |

## Dependencias

**Dependencias técnicas** (lo que una fase necesita de otra para funcionar):

- A1 → A2 → A3: cada una necesita la anterior.
- A4 (chat) es independiente de A1, A2 y A3.
- B es técnicamente independiente de A: el laboratorio no es una dependencia de la aplicación.
- C1 necesita A5 y C2 necesita B.

**Orden de planificación** (decisión del profesor, no una dependencia técnica):

- B comienza después de terminar A5.

## Equivalencias con la numeración anterior

| Antes | Ahora |
|---|---|
| Fase 1 | A0 |
| Fase 2 | A1 |
| Fase 3 | A2 |
| Fase 4 | A3 |
| Fase 5 | A4 |
| Fase 6 (copias y restauración) | B |
| Fase 7 | A5 |

Los README de cada carpeta y las entradas históricas de la bitácora conservan la numeración anterior. Cada fase actualiza los README de sus carpetas cuando empieza.

Cada fase termina con evidencia comprobada y aprobación del profesor.
