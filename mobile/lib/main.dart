/// Punto de entrada de la aplicación Android de UDITflix-DEMO.
library;

import 'package:flutter/material.dart';

import 'pantallas/catalogo_pantalla.dart';

/// Arranca Flutter y muestra el widget raíz de la aplicación.
void main() {
  runApp(const UditflixApp());
}

/// Widget raíz: configura el título y el tema oscuro de estilo streaming.
class UditflixApp extends StatelessWidget {
  /// Crea la aplicación.
  const UditflixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UDITflix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.dark,
        ),
      ),
      home: const CatalogoPantalla(),
    );
  }
}
