/// Tarjeta usada en la rejilla del catálogo.
library;

import 'package:flutter/material.dart';

import '../modelos/contenido.dart';
import 'caratula.dart';

/// Muestra la carátula, el título, el tipo y una indicación de detalle.
class TarjetaContenido extends StatelessWidget {
  /// Crea la tarjeta para un contenido y la acción al pulsarla.
  const TarjetaContenido({
    super.key,
    required this.contenido,
    required this.alPulsar,
  });

  /// Contenido que se representa.
  final Contenido contenido;

  /// Acción que se ejecuta al pulsar la tarjeta (abrir la ficha).
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Toda la tarjeta es pulsable; no se añade otro gesto aparte.
        onTap: alPulsar,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Expanded hace que la carátula ocupe el espacio disponible y evita
            // que la zona inferior desborde la tarjeta en la rejilla.
            Expanded(
              child: SizedBox.expand(
                child: Caratula(
                  caratula: contenido.caratula,
                  titulo: contenido.titulo,
                  tipo: contenido.tipo,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    contenido.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Chip(
                        label: Text(contenido.tipo),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        labelStyle: tema.textTheme.labelSmall,
                      ),
                      const Spacer(),
                      // Indicación visual discreta: la navegación real la hace
                      // el InkWell de la tarjeta, así no se duplica la acción.
                      Flexible(
                        child: Text(
                          'Ver detalle',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.labelSmall?.copyWith(
                            color: tema.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: tema.colorScheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
