-- ============================================================================
-- UDITflix-DEMO · A1 · Paso 3: datos ficticios
-- ============================================================================
-- 12 contenidos inventados (sin obras, personajes ni marcas reales).
-- Cuenta: root o uditflix_admin. Ejecutar DESPUÉS de 02_esquema.sql, sobre la
-- tabla vacía (por eso no se usa INSERT IGNORE: un error no debe quedar oculto).
-- ============================================================================

INSERT INTO uditflix.contenidos
    (id_contenido, titulo, descripcion, tipo, genero, anio, caratula)
VALUES
    ('vid-0001', 'El faro de cristal',
     'Un cartógrafo descubre un faro que ilumina rutas que nadie ha trazado.',
     'VIDEO', 'Aventura', 2021, 'vid-0001.jpg'),
    ('vid-0002', 'Ciudad sin relojes',
     'En una ciudad donde nadie mide el tiempo, una ingeniera empieza a notar que los días se repiten.',
     'VIDEO', 'Ciencia ficción', 2023, 'vid-0002.jpg'),
    ('vid-0003', 'La receta del abuelo Teo',
     'Tres hermanos compiten por recuperar una receta secreta antes de la gran feria del pueblo.',
     'VIDEO', 'Comedia', 2019, 'vid-0003.jpg'),
    ('vid-0004', 'Ecos del desierto azul',
     'Un viaje por un desierto imaginario donde las dunas cambian de color según la hora del día.',
     'VIDEO', 'Documental', 2022, 'vid-0004.jpg'),
    ('com-0001', 'Capitán Brújula y el mapa mudo',
     'Un capitán de barco de papel busca un mapa que solo se deja leer cuando nadie lo mira.',
     'COMIC', 'Aventura', 2020, 'com-0001.jpg'),
    ('com-0002', 'Las gatas del tejado',
     'Tres gatas rivales organizan cada noche un concurso de maullidos sobre los tejados de la ciudad.',
     'COMIC', 'Comedia', 2022, 'com-0002.jpg'),
    ('com-0003', 'Nube Roja',
     'Una nube con vida propia recorre el planeta tratando de recordar de dónde viene.',
     'COMIC', 'Ciencia ficción', 2024, 'com-0003.jpg'),
    ('img-0001', 'Amanecer en la cumbre',
     'Fotografía imaginaria de una cima nevada justo cuando sale el sol.',
     'IMAGEN', 'Paisaje', 2021, 'img-0001.jpg'),
    ('img-0002', 'Mercado de las linternas',
     'Ilustración de un mercado nocturno iluminado únicamente por linternas de papel.',
     'IMAGEN', 'Ilustración', 2023, 'img-0002.jpg'),
    ('jue-0001', 'Laberinto de espejos',
     'Un puzle en el que hay que orientar espejos para guiar un rayo de luz hasta la salida.',
     'JUEGO', 'Puzle', 2022, 'jue-0001.jpg'),
    ('jue-0002', 'Granja estelar',
     'Simulación de una granja en un asteroide donde las cosechas dependen de la órbita.',
     'JUEGO', 'Simulación', 2023, 'jue-0002.jpg'),
    ('jue-0003', 'Carrera de globos',
     'Un arcade de carreras en el que se esquivan tormentas pilotando un globo aerostático.',
     'JUEGO', 'Arcade', 2020, 'jue-0003.jpg');
