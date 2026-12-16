/// Widget que muestra la carátula de un contenido o un respaldo visual.
library;

import 'package:flutter/material.dart';

/// Muestra la imagen indicada por la API.
///
/// En la demo las imágenes son ficticias: si el archivo no está en
/// `assets/images/`, `errorBuilder` dibuja un recuadro con color e icono
/// según el tipo y el título centrado. Así la app siempre se ve completa.
class Caratula extends StatelessWidget {
  /// Crea la carátula a partir del nombre de archivo, título y tipo.
  const Caratula({
    super.key,
    required this.caratula,
    required this.titulo,
    required this.tipo,
  });

  /// Nombre del archivo que envía la API (por ejemplo `vid-0001.jpg`).
  final String caratula;

  /// Título que se muestra si la imagen no existe.
  final String titulo;

  /// Tipo usado para elegir color e icono de respaldo.
  final String tipo;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/$caratula',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: _colorRespaldo(),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(_iconoRespaldo(), size: 36, color: Colors.white),
              const SizedBox(height: 8),
              Text(
                titulo,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Devuelve el color del recuadro de respaldo para cada tipo.
  Color _colorRespaldo() {
    switch (tipo) {
      case 'VIDEO':
        return Colors.blue.shade800;
      case 'COMIC':
        return Colors.orange.shade800;
      case 'IMAGEN':
        return Colors.green.shade800;
      case 'JUEGO':
        return Colors.purple.shade800;
      default:
        return Colors.grey.shade800;
    }
  }

  /// Devuelve un icono reconocible para cada tipo de contenido.
  IconData _iconoRespaldo() {
    switch (tipo) {
      case 'VIDEO':
        return Icons.movie;
      case 'COMIC':
        return Icons.menu_book;
      case 'IMAGEN':
        return Icons.image;
      case 'JUEGO':
        return Icons.sports_esports;
      default:
        return Icons.play_circle_outline;
    }
  }
}
