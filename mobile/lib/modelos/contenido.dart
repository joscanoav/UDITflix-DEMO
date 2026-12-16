/// Modelo inmutable de un contenido del catálogo de UDITflix.
///
/// Corresponde campo a campo con el objeto JSON que devuelve la API.
library;

/// Representa una fila del catálogo (vídeo, cómic, imagen o juego).
///
/// Es inmutable: una vez creado, ninguno de sus campos puede cambiar. Eso
/// simplifica el razonamiento sobre el estado de las pantallas.
class Contenido {
  /// Crea un contenido a partir de todos sus campos.
  ///
  /// Todos son obligatorios porque la API los declara como no nulos.
  const Contenido({
    required this.idContenido,
    required this.titulo,
    required this.descripcion,
    required this.tipo,
    required this.genero,
    required this.anio,
    required this.caratula,
    required this.fechaAlta,
  });

  /// Identificador único usado también por el endpoint de detalle.
  final String idContenido;

  /// Título que aparece en la tarjeta y en la ficha.
  final String titulo;

  /// Descripción larga del contenido.
  final String descripcion;

  /// Tipo del contenido: VIDEO, COMIC, IMAGEN o JUEGO.
  final String tipo;

  /// Género del contenido.
  final String genero;

  /// Año del contenido.
  final int anio;

  /// Nombre del archivo de carátula (ficticio en esta demo).
  final String caratula;

  /// Fecha de alta, parseada desde el texto ISO de la API.
  final DateTime fechaAlta;

  /// Convierte el JSON de la API en un [Contenido].
  ///
  /// Comprueba de forma explícita cada campo: si falta o tiene un tipo
  /// distinto del esperado se lanza [FormatException]. Así el error se
  /// detecta aquí y no más adelante, cuando la interfaz intente pintarlo.
  factory Contenido.fromJson(Map<String, dynamic> json) {
    return Contenido(
      idContenido: _leerTexto(json, 'idContenido'),
      titulo: _leerTexto(json, 'titulo'),
      descripcion: _leerTexto(json, 'descripcion'),
      tipo: _leerTexto(json, 'tipo'),
      genero: _leerTexto(json, 'genero'),
      anio: _leerEntero(json, 'anio'),
      caratula: _leerTexto(json, 'caratula'),
      fechaAlta: _leerFecha(json, 'fechaAlta'),
    );
  }

  /// Devuelve la fecha de alta con el formato dd/mm/aaaa.
  ///
  /// Se formatea a mano para no añadir dependencias: `Intl` no está
  /// permitida en esta demo.
  String get fechaAltaTexto {
    final dia = fechaAlta.day.toString().padLeft(2, '0');
    final mes = fechaAlta.month.toString().padLeft(2, '0');
    final anioTexto = fechaAlta.year.toString().padLeft(4, '0');
    return '$dia/$mes/$anioTexto';
  }

  /// Lee un campo de texto obligatorio y valida su tipo.
  static String _leerTexto(Map<String, dynamic> json, String clave) {
    final valor = json[clave];
    if (valor is! String) {
      throw FormatException('Falta o no es texto el campo $clave');
    }
    return valor;
  }

  /// Lee un campo entero obligatorio y valida su tipo.
  static int _leerEntero(Map<String, dynamic> json, String clave) {
    final valor = json[clave];
    if (valor is! int) {
      throw FormatException('Falta o no es entero el campo $clave');
    }
    return valor;
  }

  /// Lee la fecha ISO y la convierte en [DateTime].
  static DateTime _leerFecha(Map<String, dynamic> json, String clave) {
    final valor = json[clave];
    if (valor is! String) {
      throw FormatException('Falta o no es texto el campo $clave');
    }
    return DateTime.parse(valor);
  }
}
