-- ============================================================================
-- UDITflix-DEMO · A1 · Paso 1: recrear la base de datos desde cero
-- ============================================================================
-- ¡ATENCIÓN! Este script BORRA la base de datos `uditflix` con TODOS sus datos
-- y la vuelve a crear vacía. Úsalo solo cuando quieras empezar de cero.
--
-- Cuenta: root (la primera vez) o uditflix_admin (después).
-- Orden completo para recrear todo:
--   1) 02-modelo-y-datos/01_recrear_base.sql   (este script)
--   2) 02-modelo-y-datos/02_esquema.sql
--   3) 02-modelo-y-datos/03_datos_ficticios.sql
--   4) 03-usuarios-roles-privilegios/01_usuarios.sql   (solo con root)
-- ============================================================================

-- Elimina la base si existe (así el script se puede repetir sin errores)
DROP DATABASE IF EXISTS uditflix;

-- Crea la base con utf8mb4 (admite tildes, ñ y emojis) y la colación por
-- defecto de MySQL 8.x (ai = sin distinguir acentos, ci = sin distinguir mayúsculas)
CREATE DATABASE uditflix
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
