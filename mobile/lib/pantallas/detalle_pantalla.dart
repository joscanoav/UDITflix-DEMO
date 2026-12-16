/// Pantalla con la ficha completa de un contenido.
library;

import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../modelos/contenido.dart';
import '../servicios/api_cliente.dart';
import '../servicios/excepciones_api.dart';
import '../widgets/caratula.dart';
import '../widgets/estados.dart';

/// Los estados posibles de la carga de la ficha (no hay estado vacío).
enum _EstadoCarga { cargando, ok, error, sinConexion }

/// Pantalla que muestra el detalle de un contenido.
class DetallePantalla extends StatefulWidget {
  /// Crea la pantalla a partir del identificador del contenido.
  const DetallePantalla(this.idContenido, {super.key});

  /// Identificador que se envía a `GET /api/contenidos/{id}`.
  final String idContenido;

  @override
  State<DetallePantalla> createState() => _DetallePantallaState();
}

class _DetallePantallaState extends State<DetallePantalla> {
  final ApiCliente _api = ApiCliente();

  _EstadoCarga _estado = _EstadoCarga.cargando;
  Contenido? _contenido;
  int _estadoError = 0;
  String _mensajeError = '';

  @override
  void initState() {
    super.initState();
    _cargarDetalle();
  }

  @override
  void dispose() {
    _api.cerrar();
    super.dispose();
  }

  /// Pide el detalle a la API y actualiza el estado de la pantalla.
  Future<void> _cargarDetalle() async {
    setState(() {
      _estado = _EstadoCarga.cargando;
    });

    try {
      final contenido = await _api.obtenerDetalle(widget.idContenido);
      if (!mounted) return;
      setState(() {
        _contenido = contenido;
        _estado = _EstadoCarga.ok;
      });
    } on SinConexionException {
      if (!mounted) return;
      setState(() {
        _estado = _EstadoCarga.sinConexion;
      });
    } on ErrorApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _estadoError = error.estado;
        _mensajeError = error.mensaje;
        _estado = _EstadoCarga.error;
      });
    } on RespuestaInesperadaException {
      if (!mounted) return;
      setState(() {
        _estadoError = 0;
        _mensajeError = 'La respuesta del servidor no tiene el formato esperado.';
        _estado = _EstadoCarga.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final titulo = switch (_estado) {
      _EstadoCarga.ok => _contenido!.titulo,
      _ => 'Detalle',
    };

    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: _construirCuerpo(),
    );
  }

  /// Elige el widget visible según el estado actual.
  Widget _construirCuerpo() {
    switch (_estado) {
      case _EstadoCarga.cargando:
        return const EstadoCargando();
      case _EstadoCarga.sinConexion:
        return EstadoSinConexion(
          urlBase: urlBaseApi,
          alReintentar: _cargarDetalle,
        );
      case _EstadoCarga.error:
        return EstadoError(
          estado: _estadoError,
          mensaje: _mensajeError,
          alReintentar: _cargarDetalle,
        );
      case _EstadoCarga.ok:
        return _construirFicha(_contenido!);
    }
  }

  /// Pinta la carátula grande y todos los datos del contenido.
  Widget _construirFicha(Contenido contenido) {
    final tema = Theme.of(context);

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 2 / 3,
                    child: Caratula(
                      caratula: contenido.caratula,
                      titulo: contenido.titulo,
                      tipo: contenido.tipo,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(contenido.titulo, style: tema.textTheme.headlineSmall),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text(contenido.tipo)),
                    Chip(label: Text(contenido.genero)),
                    Chip(label: Text('${contenido.anio}')),
                  ],
                ),
                const SizedBox(height: 16),
                Text(contenido.descripcion, style: tema.textTheme.bodyLarge),
                const SizedBox(height: 16),
                Text('Añadido el ${contenido.fechaAltaTexto}'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
