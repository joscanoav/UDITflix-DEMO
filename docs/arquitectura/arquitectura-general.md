# Arquitectura general

Este documento describe la arquitectura general del proyecto.

Flutter → API REST Spring Boot → MySQL 8.4. El chat (Java, sockets e hilos) es un módulo independiente y NO se mezcla con la API REST.

| Componente | Carpeta | Módulo docente |
|---|---|---|
| Backend | backend/ | PSP |
| Chat | chat/ | PSP |
| Mobile | mobile/ | PMDM |
| Base de datos | database/ | ASGBD |

Estado: esqueleto, se completará en su fase.
