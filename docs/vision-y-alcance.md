# Visión y alcance

Este documento describe qué demuestra UDITflix-DEMO y qué queda fuera de su alcance.

## Qué demuestra

Pendiente de redactar con el profesor.

## Qué NO incluye

- VPN, proxy, HTTPS, certificados, DNS, nube ni infraestructura de red;
- despliegue e integración continua;
- servidor de imágenes o SFTP.

## Requisitos del proyecto intermodular y decisiones de la demo

Este apartado separa dos cosas que no deben confundirse:

1. **Requisitos del proyecto intermodular** (definidos por la coordinación de ciclos): son los que deben cumplir los equipos de alumnos de DAM y ASIR. La demo los respeta como referencia, pero no los redefine ni los sustituye.
2. **Decisiones propias de UDITflix-DEMO**: las toma el profesor para construir una demostración funcional y preparar después los retos de ingeniería inversa. No son requisitos para ningún equipo.

UDITflix-DEMO no es el repositorio de ningún equipo de alumnos ni sustituye sus acuerdos técnicos. Cada equipo puede usar su propio modelo de datos, nombres de tablas, contratos de API y acuerdos sobre las carátulas.

### Requisitos del proyecto intermodular

| Módulo | Requisito | Dónde lo cubre la demo |
|---|---|---|
| PSP | API REST con endpoints de catálogo, detalle y búsqueda | A2 |
| PSP | Pruebas unitarias de la API | A2 |
| PSP | Chat Java con sockets e hilos (servidor local y dos clientes de prueba) | A4 |
| PMDM | Aplicación Flutter que consume la API | A3 |
| PMDM | Catálogo y detalle | A3 |
| PMDM | Gestión de carga, errores y falta de conexión | A3 |
| ASGBD | Carga de datos | A1 |
| ASGBD | Privilegios mínimos | A1 (usuario de la API) y B |
| ASGBD | Roles | B |
| ASGBD | Copias automáticas y restauración | B |

### Decisiones propias de UDITflix-DEMO

| Decisión | Observación |
|---|---|
| Spring Boot como tecnología de la API | Corresponde al módulo PSP del profesor; los equipos pueden usar otra |
| MySQL 8.4 instalado en local en el portátil del profesor | Coincide con la versión que usan los alumnos en sus prácticas |
| Base de datos propia `uditflix` | No es el esquema de ningún equipo |
| Usuario exclusivo de la API con solo `SELECT` | La API de la fase A2 es de solo lectura |
| MySQL escuchando solo en `localhost` durante el desarrollo | Decisión de seguridad de la demo |
| Repositorio del profesor organizado por componentes; laboratorio ASIR en un repositorio independiente; sin ramas por equipo | Organización propia |
| Orden de trabajo: producto DAM, laboratorio ASIR y retos de ingeniería inversa | Planificación propia (ver [plan-de-fases.md](plan-de-fases.md)) |
| Protección básica de la base de datos durante el desarrollo | Distinta de la práctica didáctica de copias |
| Material del profesor separado del kit de alumno | Preparación de los retos de ingeniería inversa |

### Precisiones

- **Carátulas locales y alcance del chat**: el proyecto intermodular permite carátulas locales de forma provisional y limita el chat al servidor local con sockets e hilos y dos clientes de prueba. La demo adopta ambos criterios; son criterios permitidos o confirmados, no decisiones propias.
- **Roles y copias**: son requisitos del proyecto intermodular para ASGBD. La decisión propia de la demo es cubrirlos en el laboratorio ASIR (Fase B) y no en el producto DAM. El aplazamiento es de la demo; el requisito no cambia.
