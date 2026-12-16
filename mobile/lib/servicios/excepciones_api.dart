/// Excepciones propias de la capa de servicios de la aplicación.
///
/// Las pantallas distinguen estos tipos para mostrar un estado u otro sin
/// tener que interpretar códigos de red ni formatos de JSON.
library;

/// Indica que no se pudo hablar con el servidor.
///
/// Se usa cuando la API está apagada, no hay red o se agota el tiempo de
/// espera; es decir, cuando no llegó ninguna respuesta HTTP usable.
class SinConexionException implements Exception {
  /// Crea la excepción con un mensaje legible para depuración.
  const SinConexionException([this.mensaje = 'No se pudo conectar con la API']);

  /// Detalle del problema de conexión.
  final String mensaje;

  @override
  String toString() => 'SinConexionException: $mensaje';
}

/// Indica que la API respondió con un código de error.
///
/// Se usa para errores HTTP como el 404 (id inexistente) o el 400 (tipo no
/// válido). Guarda los tres campos del JSON de error de la API.
class ErrorApiException implements Exception {
  /// Crea la excepción con los datos recibidos en el JSON de error.
  const ErrorApiException({
    required this.estado,
    required this.error,
    required this.mensaje,
  });

  /// Código HTTP devuelto por la API.
  final int estado;

  /// Etiqueta corta del error que envía la API.
  final String error;

  /// Explicación del error que envía la API.
  final String mensaje;

  @override
  String toString() => 'ErrorApiException($estado, $error): $mensaje';
}

/// Indica que la respuesta no tiene el formato esperado.
///
/// Se usa cuando el código HTTP es correcto pero el JSON no es una lista, no
/// es un objeto o sus campos no coinciden con el contrato de la API.
class RespuestaInesperadaException implements Exception {
  /// Crea la excepción con un mensaje que explica el problema.
  const RespuestaInesperadaException([
    this.mensaje = 'La respuesta del servidor no tiene el formato esperado',
  ]);

  /// Detalle del formato inesperado.
  final String mensaje;

  @override
  String toString() => 'RespuestaInesperadaException: $mensaje';
}
