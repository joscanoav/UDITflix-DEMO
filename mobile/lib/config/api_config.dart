/// Configuración centralizada de la dirección de la API.
///
/// Tener la URL en un único archivo evita repetirla en el cliente HTTP y
/// facilita cambiarla sin tocar el resto de la aplicación.
library;

/// Dirección base de la API REST de UDITflix-DEMO.
///
/// `10.0.2.2` es el nombre que usa el emulador de Android para referirse al
/// `localhost` del ordenador anfitrión; desde dentro del emulador, `localhost`
/// sería el propio emulador y no la API que corre en el ordenador.
///
/// El valor se puede cambiar al arrancar la aplicación con:
/// `--dart-define=API_BASE_URL=http://...`
///
/// Con un móvil real conectado por USB también se puede usar
/// `adb reverse tcp:8080 tcp:8080` y dejar la URL en `http://localhost:8080`.
const String urlBaseApi = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080',
);
