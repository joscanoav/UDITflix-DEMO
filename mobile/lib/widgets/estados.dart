/// Widgets para los estados de carga, error y lista vacía.
///
/// Separarlos de las pantallas permite reutilizar el mismo aspecto en el
/// catálogo y en la ficha de detalle.
library;

import 'package:flutter/material.dart';

/// Estado mientras llega la respuesta de la API.
class EstadoCargando extends StatelessWidget {
  /// Crea el indicador de carga.
  const EstadoCargando({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Cargando…'),
        ],
      ),
    );
  }
}

/// Estado cuando no se pudo conectar con el servidor.
class EstadoSinConexion extends StatelessWidget {
  /// Crea el estado con la dirección intentada y la acción de reintentar.
  const EstadoSinConexion({
    super.key,
    required this.urlBase,
    required this.alReintentar,
  });

  /// Dirección base de la API que se muestra para ayudar a depurar.
  final String urlBase;

  /// Acción del botón «Reintentar».
  final VoidCallback alReintentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Sin conexión con el servidor',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'No se pudo conectar con la API. Comprueba que está encendida y '
              'que la dirección es correcta: $urlBase',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: alReintentar,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado cuando la API respondió con un error HTTP.
class EstadoError extends StatelessWidget {
  /// Crea el estado con el código, el mensaje y la acción de reintentar.
  const EstadoError({
    super.key,
    required this.estado,
    required this.mensaje,
    required this.alReintentar,
  });

  /// Código HTTP recibido de la API.
  final int estado;

  /// Mensaje recibido de la API o texto explicativo del cliente.
  final String mensaje;

  /// Acción del botón «Reintentar».
  final VoidCallback alReintentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            const Text(
              'La API respondió con un error',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Código: $estado', textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(mensaje, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: alReintentar,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado cuando la API devuelve una lista vacía con los filtros puestos.
class EstadoVacio extends StatelessWidget {
  /// Crea el estado con la acción que quita los filtros.
  const EstadoVacio({super.key, required this.alQuitarFiltros});

  /// Acción del botón «Quitar filtros».
  final VoidCallback alQuitarFiltros;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 48),
            const SizedBox(height: 16),
            const Text(
              'No hay contenidos que coincidan con la búsqueda.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: alQuitarFiltros,
              child: const Text('Quitar filtros'),
            ),
          ],
        ),
      ),
    );
  }
}
