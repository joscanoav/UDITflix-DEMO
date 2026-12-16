/// Cliente HTTP que habla con la API REST de UDITflix-DEMO.
///
/// Es el único lugar de la aplicación que conoce las rutas y el formato de
/// los errores de la API.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../modelos/contenido.dart';
import 'excepciones_api.dart';

/// Tiempo máximo que espera la aplicación a cada petición.
const Duration _tiempoEspera = Duration(seconds: 8);

/// Cliente de la API de contenidos.
class ApiCliente {
  /// Crea el cliente.
  ///
  /// Los argumentos son opcionales para poder inyectar un cliente falso en
  /// las pruebas y cambiar la URL sin depender de la configuración global.
  ApiCliente({http.Client? cliente, String? urlBase})
    : _cliente = cliente ?? http.Client(),
      _urlBase = urlBase ?? urlBaseApi;

  final http.Client _cliente;
  final String _urlBase;

  /// Obtiene el catálogo, con filtros opcionales.
  ///
  /// Solo se envían los parámetros que llegan con un valor no nulo y no
  /// vacío; la API ignora los parámetros vacíos pero evitamos enviarlos.
  Future<List<Contenido>> obtenerCatalogo({
    String? tipo,
    String? genero,
    String? q,
  }) async {
    final parametros = <String, String>{};
    if (tipo != null && tipo.isNotEmpty) {
      parametros['tipo'] = tipo;
    }
    if (genero != null && genero.isNotEmpty) {
      parametros['genero'] = genero;
    }
    if (q != null && q.isNotEmpty) {
      parametros['q'] = q;
    }

    final uri = Uri.parse(
      '$_urlBase/api/contenidos',
    ).replace(queryParameters: parametros.isEmpty ? null : parametros);

    final cuerpo = await _obtenerCuerpo(uri);
    final datos = _decodificarJson(cuerpo);

    if (datos is! List) {
      throw const RespuestaInesperadaException(
        'El catálogo recibido no es una lista',
      );
    }

    try {
      return datos
          .map(
            (elemento) => Contenido.fromJson(elemento as Map<String, dynamic>),
          )
          .toList();
    } on FormatException {
      // fromJson ya explica qué campo falta o tiene el tipo incorrecto.
      throw const RespuestaInesperadaException();
    } on TypeError {
      throw const RespuestaInesperadaException(
        'Un elemento del catálogo no es un objeto JSON',
      );
    }
  }

  /// Obtiene la ficha de un contenido por su identificador.
  ///
  /// El id se codifica para que caracteres como el espacio o la barra no
  /// cambien el significado de la ruta.
  Future<Contenido> obtenerDetalle(String id) async {
    final uri = Uri.parse(
      '$_urlBase/api/contenidos/${Uri.encodeComponent(id)}',
    );

    final cuerpo = await _obtenerCuerpo(uri);
    final datos = _decodificarJson(cuerpo);

    if (datos is! Map<String, dynamic>) {
      throw const RespuestaInesperadaException(
        'El detalle recibido no es un objeto JSON',
      );
    }

    try {
      return Contenido.fromJson(datos);
    } on FormatException catch (error) {
      throw RespuestaInesperadaException(error.message);
    }
  }

  /// Cierra el cliente HTTP para liberar sus recursos.
  void cerrar() {
    _cliente.close();
  }

  /// Hace la petición GET y devuelve el cuerpo decodificado como texto.
  ///
  /// Convierte los problemas de red y de tiempo de espera en
  /// [SinConexionException] y los códigos de error en [ErrorApiException].
  Future<String> _obtenerCuerpo(Uri uri) async {
    late final http.Response respuesta;
    try {
      respuesta = await _cliente.get(uri).timeout(_tiempoEspera);
    } on SocketException catch (error) {
      throw SinConexionException(error.message);
    } on http.ClientException catch (error) {
      throw SinConexionException(error.message);
    } on TimeoutException {
      throw const SinConexionException('Tiempo de espera agotado');
    }

    // La API responde con Content-Type application/json SIN indicar charset.
    // http.Response.body usa latin1 por defecto en ese caso y los acentos se
    // leerían mal; bodyBytes son los bytes originales y utf8.decode los
    // convierte correctamente a texto.
    final cuerpo = utf8.decode(respuesta.bodyBytes);

    if (respuesta.statusCode != 200) {
      throw _leerError(cuerpo, respuesta.statusCode);
    }
    return cuerpo;
  }

  /// Decodifica el texto JSON y reporta un formato inesperado si falla.
  Object? _decodificarJson(String cuerpo) {
    try {
      return jsonDecode(cuerpo);
    } on FormatException catch (error) {
      throw RespuestaInesperadaException(error.message);
    }
  }

  /// Interpreta el JSON de error de la API.
  ///
  /// Si el cuerpo no sigue la forma {estado, error, mensaje}, se devuelve un
  /// [ErrorApiException] con un mensaje genérico y el código HTTP recibido.
  ErrorApiException _leerError(String cuerpo, int codigoHttp) {
    try {
      final datos = jsonDecode(cuerpo);
      if (datos is Map<String, dynamic>) {
        final estado = datos['estado'];
        final error = datos['error'];
        final mensaje = datos['mensaje'];
        if (estado is int && error is String && mensaje is String) {
          return ErrorApiException(
            estado: estado,
            error: error,
            mensaje: mensaje,
          );
        }
      }
    } on FormatException {
      // El cuerpo no era JSON: se usa el mensaje genérico de abajo.
    }
    return ErrorApiException(
      estado: codigoHttp,
      error: 'Error en la API',
      mensaje: 'La API devolvió el código $codigoHttp',
    );
  }
}
