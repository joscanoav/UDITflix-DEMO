// Pruebas del cliente HTTP con un cliente falso: nunca usan la red.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:uditflix_app/servicios/api_cliente.dart';
import 'package:uditflix_app/servicios/excepciones_api.dart';

void main() {
  /// Objeto JSON válido reutilizado por varias pruebas.
  const contenidoJson = {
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

  test('el catálogo devuelve la lista y solo envía los filtros indicados',
      () async {
    Uri? uriRecibida;
    final cliente = MockClient((request) async {
      uriRecibida = request.url;
      return http.Response.bytes(
        utf8.encode(jsonEncode([contenidoJson])),
        200,
      );
    });
    final api = ApiCliente(cliente: cliente, urlBase: 'http://localhost:8080');

    final contenidos = await api.obtenerCatalogo(tipo: 'VIDEO', q: 'faro');

    expect(contenidos, hasLength(1));
    expect(contenidos.first.titulo, 'El faro de cristal');
    expect(uriRecibida!.path, '/api/contenidos');
    expect(uriRecibida!.queryParameters, {'tipo': 'VIDEO', 'q': 'faro'});
    api.cerrar();
  });

  test('conserva los acentos sin charset en la cabecera', () async {
    final cliente = MockClient((request) async {
      final cuerpo = jsonEncode([
        {...contenidoJson, 'titulo': 'Capitán de cristal'},
      ]);
      return http.Response.bytes(
        utf8.encode(cuerpo),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = ApiCliente(cliente: cliente, urlBase: 'http://localhost:8080');

    final contenidos = await api.obtenerCatalogo();

    expect(contenidos.single.titulo, 'Capitán de cristal');
    api.cerrar();
  });

  test('un 404 con JSON de error lanza ErrorApiException', () async {
    final cliente = MockClient((request) async {
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'estado': 404,
            'error': 'No encontrado',
            'mensaje': "No existe ningún contenido con id 'no-existe'.",
          }),
        ),
        404,
      );
    });
    final api = ApiCliente(cliente: cliente, urlBase: 'http://localhost:8080');

    expect(
      () => api.obtenerDetalle('no-existe'),
      throwsA(
        isA<ErrorApiException>()
            .having((error) => error.estado, 'estado', 404)
            .having(
              (error) => error.mensaje,
              'mensaje',
              "No existe ningún contenido con id 'no-existe'.",
            ),
      ),
    );
    api.cerrar();
  });

  test('un SocketException se convierte en SinConexionException', () async {
    final cliente = MockClient((request) async {
      throw const SocketException('API apagada');
    });
    final api = ApiCliente(cliente: cliente, urlBase: 'http://localhost:8080');

    expect(
      () => api.obtenerCatalogo(),
      throwsA(isA<SinConexionException>()),
    );
    api.cerrar();
  });

  test('un 200 que no es una lista lanza RespuestaInesperadaException',
      () async {
    final cliente = MockClient((request) async {
      return http.Response.bytes(utf8.encode(jsonEncode(contenidoJson)), 200);
    });
    final api = ApiCliente(cliente: cliente, urlBase: 'http://localhost:8080');

    expect(
      () => api.obtenerCatalogo(),
      throwsA(isA<RespuestaInesperadaException>()),
    );
    api.cerrar();
  });
}
