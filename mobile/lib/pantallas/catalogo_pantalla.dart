/// Pantalla principal con el catálogo y los filtros.
library;

import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../modelos/contenido.dart';
import '../servicios/api_cliente.dart';
import '../servicios/excepciones_api.dart';
import '../widgets/estados.dart';
import '../widgets/tarjeta_contenido.dart';
import 'detalle_pantalla.dart';

/// Los estados posibles de la carga del catálogo.
enum _EstadoCarga { cargando, ok, vacio, error, sinConexion }

/// Pareja de valor y etiqueta para cada opción de la fila de tipos.
typedef _OpcionTipo = ({String? valor, String etiqueta});

/// Opciones fijas de la barra de filtros; `null` significa «Todos».
const List<_OpcionTipo> _opcionesTipo = [
  (valor: null, etiqueta: 'Todos'),
  (valor: 'VIDEO', etiqueta: 'Vídeo'),
  (valor: 'COMIC', etiqueta: 'Cómic'),
  (valor: 'IMAGEN', etiqueta: 'Imagen'),
  (valor: 'JUEGO', etiqueta: 'Juego'),
];

/// Pantalla que muestra el catálogo devuelto por la API.
class CatalogoPantalla extends StatefulWidget {
  /// Crea la pantalla principal.
  const CatalogoPantalla({super.key});

  @override
  State<CatalogoPantalla> createState() => _CatalogoPantallaState();
}

class _CatalogoPantallaState extends State<CatalogoPantalla> {
  final ApiCliente _api = ApiCliente();
  final TextEditingController _buscador = TextEditingController();

  _EstadoCarga _estado = _EstadoCarga.cargando;
  List<Contenido> _contenidos = const [];
  String? _tipo;
  String _q = '';
  int _estadoError = 0;
  String _mensajeError = '';

  @override
  void initState() {
    super.initState();
    _cargarCatalogo();
  }

  @override
  void dispose() {
    _buscador.dispose();
    _api.cerrar();
    super.dispose();
  }

  /// Pone el estado en cargando y pide el catálogo con los filtros actuales.
  Future<void> _cargarCatalogo() async {
    setState(() {
      _estado = _EstadoCarga.cargando;
    });

    try {
      final datos = await _api.obtenerCatalogo(tipo: _tipo, q: _q);
      // mounted evita usar el State después de que la pantalla se cerrara
      // mientras esperábamos la respuesta.
      if (!mounted) return;
      setState(() {
        _contenidos = datos;
        _estado = datos.isEmpty ? _EstadoCarga.vacio : _EstadoCarga.ok;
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

  /// Quita tipo y búsqueda, limpia el campo y vuelve a cargar.
  void _quitarFiltros() {
    _buscador.clear();
    setState(() {
      _tipo = null;
      _q = '';
    });
    _cargarCatalogo();
  }

  /// Abre la ficha del contenido pulsado.
  void _abrirDetalle(Contenido contenido) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => DetallePantalla(contenido.idContenido),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UDITflix')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _buscador,
              decoration: InputDecoration(
                hintText: 'Buscar por título',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Borrar búsqueda',
                  onPressed: _buscador.clear,
                ),
                border: const OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (texto) {
                setState(() {
                  _q = texto.trim();
                });
                _cargarCatalogo();
              },
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final opcion in _opcionesTipo)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(opcion.etiqueta),
                      selected: _tipo == opcion.valor,
                      onSelected: (_) {
                        setState(() {
                          _tipo = opcion.valor;
                        });
                        _cargarCatalogo();
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: _construirCuerpo()),
        ],
      ),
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
          alReintentar: _cargarCatalogo,
        );
      case _EstadoCarga.error:
        return EstadoError(
          estado: _estadoError,
          mensaje: _mensajeError,
          alReintentar: _cargarCatalogo,
        );
      case _EstadoCarga.vacio:
        return EstadoVacio(alQuitarFiltros: _quitarFiltros);
      case _EstadoCarga.ok:
        return RefreshIndicator(
          onRefresh: _cargarCatalogo,
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              // Proporción total de la tarjeta; la carátula usa Expanded dentro
              // de la tarjeta para adaptarse sin desbordar.
              childAspectRatio: 0.68,
            ),
            itemCount: _contenidos.length,
            itemBuilder: (context, indice) {
              final contenido = _contenidos[indice];
              return TarjetaContenido(
                contenido: contenido,
                alPulsar: () => _abrirDetalle(contenido),
              );
            },
          ),
        );
    }
  }
}
