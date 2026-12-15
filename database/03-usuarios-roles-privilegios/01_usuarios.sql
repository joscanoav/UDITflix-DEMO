-- ============================================================================
-- UDITflix-DEMO · A1 · Paso 4: cuentas de usuario y privilegios mínimos
-- ============================================================================
-- Cuenta: root. Ejecutar DESPUÉS de crear la tabla (el privilegio de la API
-- se concede sobre una tabla concreta, que debe existir).
--
-- CONTRASEÑAS: este archivo NO debe guardarse nunca con contraseñas reales.
--   1) Copia todo su contenido a un script NUEVO de DBeaver.
--   2) En esa copia, sustituye CAMBIAR_CONTRASENA_ADMIN y CAMBIAR_CONTRASENA_API.
--   3) Ejecuta la copia y ciérrala SIN guardar.
--
-- CREATE USER IF NOT EXISTS no cambia la contraseña de una cuenta que ya existe;
-- para cambiarla se usa ALTER USER.
--
-- En esta fase no hay roles: los privilegios se conceden directamente.
-- Los roles se estudian en el laboratorio ASIR (Fase B).
-- ============================================================================

-- Cuenta administradora de la base `uditflix`.
-- Sirve para administrar la base. NUNCA se usa en la configuración de la aplicación.
CREATE USER IF NOT EXISTS 'uditflix_admin'@'localhost'
    IDENTIFIED BY 'CAMBIAR_CONTRASENA_ADMIN';

-- Todos los privilegios, pero SOLO sobre la base `uditflix` (no sobre todo el servidor)
GRANT ALL PRIVILEGES ON uditflix.* TO 'uditflix_admin'@'localhost';

-- Cuenta exclusiva de la API (Spring Boot): la única que usará la aplicación.
CREATE USER IF NOT EXISTS 'uditflix_api'@'localhost'
    IDENTIFIED BY 'CAMBIAR_CONTRASENA_API';

-- Principio de mínimo privilegio: solo lectura y solo sobre la tabla necesaria.
-- La API de A2 solo ofrece catálogo, detalle y búsqueda, así que no necesita más.
GRANT SELECT ON uditflix.contenidos TO 'uditflix_api'@'localhost';

-- Comprobación inmediata de lo concedido
SHOW GRANTS FOR 'uditflix_admin'@'localhost';
SHOW GRANTS FOR 'uditflix_api'@'localhost';
