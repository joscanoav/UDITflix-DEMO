-- ============================================================================
-- UDITflix-DEMO · A1 · Comprobación de la base de datos y de los privilegios
-- ============================================================================

-- ============================================================================
-- PARTE A · Estado de la base (ejecutar con root, todo el bloque)
-- ============================================================================

-- Debe aparecer la base `uditflix`
SHOW DATABASES LIKE 'uditflix';

-- Debe aparecer la tabla `contenidos`
SHOW TABLES FROM uditflix;

-- Estructura de la tabla
DESCRIBE uditflix.contenidos;

-- Esperado: 12
SELECT COUNT(*) AS total_contenidos FROM uditflix.contenidos;

-- Esperado: COMIC 3, IMAGEN 2, JUEGO 3, VIDEO 4
SELECT tipo, COUNT(*) AS cantidad
FROM uditflix.contenidos
GROUP BY tipo
ORDER BY tipo;

-- Privilegios concedidos a cada cuenta
SHOW GRANTS FOR 'uditflix_admin'@'localhost';
SHOW GRANTS FOR 'uditflix_api'@'localhost';

-- ============================================================================
-- PARTE B · Lo permitido y lo prohibido para uditflix_api
-- ============================================================================
-- Conecta en DBeaver con una conexión nueva que use el usuario uditflix_api
-- y ejecuta CADA sentencia por separado (Ctrl + Enter). No uses "ejecutar
-- script": las sentencias prohibidas dan error a propósito y detendrían el resto.
-- Haz una captura de cada resultado como evidencia.

-- B0. Comprueba con qué cuenta estás conectado. Esperado: uditflix_api@localhost
SELECT CURRENT_USER();

-- B1. Privilegios propios. Esperado: GRANT USAGE y GRANT SELECT sobre uditflix.contenidos
SHOW GRANTS;

-- B2. PERMITIDO: leer el catálogo. Esperado: 12 filas
SELECT id_contenido, titulo, tipo, genero, anio
FROM uditflix.contenidos
ORDER BY id_contenido;

-- B3. PERMITIDO: buscar por título. Esperado: 1 fila (El faro de cristal)
SELECT * FROM uditflix.contenidos WHERE titulo LIKE '%faro%';

-- B4. PROHIBIDO: leer una tabla del sistema.
-- Esperado: error 1142, SELECT command denied
SELECT * FROM mysql.user LIMIT 1;

-- ----------------------------------------------------------------------------
-- Las pruebas prohibidas B5 a B9 están diseñadas para ser SEGURAS: MySQL comprueba
-- los privilegios antes de tocar ningún dato, y cada sentencia usa un valor u objeto
-- que no alteraría nada aunque llegara a ejecutarse.
-- Esperado en TODAS: error 1142 (command denied). Si aparece otro resultado
-- (error 3819, "0 rows affected" o error 1051), la cuenta tiene un privilegio
-- de más: hay que revisarlo. En ningún caso se pierde información.
-- ----------------------------------------------------------------------------

-- B5. PROHIBIDO: insertar. Esperado: error 1142, INSERT command denied.
-- (El tipo 'PRUEBA' incumple el CHECK: aunque el privilegio existiera, no se insertaría nada)
INSERT INTO uditflix.contenidos
    (id_contenido, titulo, descripcion, tipo, genero, anio, caratula)
VALUES
    ('tst-0001', 'Prueba prohibida', 'No debería insertarse.', 'PRUEBA', 'Prueba', 2026, 'tst-0001.jpg');

-- B6. PROHIBIDO: modificar. Esperado: error 1142, UPDATE command denied.
-- (El WHERE no coincide con ninguna fila: aunque el privilegio existiera, no cambiaría nada)
UPDATE uditflix.contenidos SET titulo = 'Modificado' WHERE id_contenido = 'no-existe';

-- B7. PROHIBIDO: borrar filas. Esperado: error 1142, DELETE command denied.
-- (El WHERE no coincide con ninguna fila: aunque el privilegio existiera, no borraría nada)
DELETE FROM uditflix.contenidos WHERE id_contenido = 'no-existe';

-- B8. PROHIBIDO: crear tablas. Esperado: error 1142, CREATE command denied.
-- Si por error se creara, se borra después con uditflix_admin:
--   DROP TABLE uditflix.prueba_api;
CREATE TABLE uditflix.prueba_api (id INT);

-- B9. PROHIBIDO: eliminar tablas. Esperado: error 1142, DROP command denied.
-- (La tabla no existe: aunque el privilegio existiera, no se eliminaría nada.
-- Un error 1051 "Unknown table" significaría que el privilegio DROP SÍ existe.)
DROP TABLE uditflix.tabla_que_no_existe;
