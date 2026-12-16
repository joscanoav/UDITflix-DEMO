// Pruebas del modelo Contenido.
// Comprueban el parseo del JSON de la API y el formato manual de la fecha.
import 'package:flutter_test/flutter_test.dart';

import 'package:uditflix_app/modelos/contenido.dart';

void main() {
  /// JSON de ejemplo con la forma exacta que devuelve la API.
  const jsonEjemplo = <String, dynamic>{
    'idContenido': 'vid-0001',
    'titulo': 'El faro de cristal',
    'descripcion': 'Un cartógrafo descubre un faro que ilumina rutas '
        'que nadie ha trazado.',
    'tipo': 'VIDEO',
    'genero': 'Aventura',
    'anio': 2021,
    'caratula': 'vid-0001.jpg',
    'fechaAlta': '2026-12-15T11:38:57',
  };

  group('Contenido.fromJson', () {
    test('parsea todos los campos del JSON de la API', () {
      final contenido = Contenido.fromJson(jsonEjemplo);

      expect(contenido.idContenido, 'vid-0001');
      expect(contenido.titulo, 'El faro de cristal');
      expect(
        contenido.descripcion,
        'Un cartógrafo descubre un faro que ilumina rutas que nadie ha trazado.',
      );
      expect(contenido.tipo, 'VIDEO');
      expect(contenido.genero, 'Aventura');
      expect(contenido.anio, 2021);
      expect(contenido.caratula, 'vid-0001.jpg');
      expect(contenido.fechaAlta, DateTime.parse('2026-12-15T11:38:57'));
    });

    test('fechaAltaTexto devuelve la fecha como dd/mm/aaaa', () {
      final contenido = Contenido.fromJson(jsonEjemplo);

      expect(contenido.fechaAltaTexto, '15/12/2026');
    });

    test('lanza FormatException si falta el título', () {
      final jsonIncompleto = Map<String, dynamic>.from(jsonEjemplo)
        ..remove('titulo');

      expect(
        () => Contenido.fromJson(jsonIncompleto),
        throwsFormatException,
      );
    });
  });
}
