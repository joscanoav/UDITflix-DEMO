# mobile

**Propósito:** Aplicación Flutter (Dart): catálogo, ficha, navegación entre pantallas, estados de carga y error. Consume la API REST.
**Módulo docente:** PMDM
**Fase prevista:** A3 (ver docs/plan-de-fases.md)
**Estado:** Contenido de A3 incluido. El estado de la fase está en docs/plan-de-fases.md.

## Requisitos

- Flutter 3.47.4 (canal estable; no actualizar durante la demo).
- Android SDK y el emulador `Pixel_6`.
- Solo se da soporte a Android.

## Cómo ejecutarla

1. Poner MySQL en marcha.
2. Arrancar la API (instrucciones en `backend/README.md`).
3. Lanzar el emulador con `flutter emulators --launch Pixel_6`.
4. Dentro de `mobile/`, ejecutar `flutter run`.

## Dirección de la API

Por defecto la app usa `http://10.0.2.2:8080`, que es la forma que tiene el
emulador de Android de referirse al ordenador anfitrión. Se puede cambiar al
arrancar con:

```sh
flutter run --dart-define=API_BASE_URL=http://...
```

Con un móvil real conectado por USB, otra opción es
`adb reverse tcp:8080 tcp:8080` y usar `http://localhost:8080`.

## Estructura

| Carpeta | Qué contiene |
|---|---|
| `lib/config/` | Dirección base de la API. |
| `lib/modelos/` | Clase inmutable `Contenido` y conversión desde JSON. |
| `lib/servicios/` | Cliente HTTP y excepciones de la API. |
| `lib/pantallas/` | Catálogo con filtros y pantalla de detalle. |
| `lib/widgets/` | Carátulas, tarjetas y widgets de estado. |
| `assets/images/` | Carátulas ficticias (actualmente solo `.gitkeep`). |
| `test/` | Pruebas del modelo y del cliente HTTP. |

## Estados de la pantalla

- **Cargando:** se muestra un indicador circular mientras llega la respuesta.
- **OK:** aparece la rejilla de contenidos o la ficha del contenido.
- **Vacío:** la API respondió, pero no hay contenidos con esos filtros.
- **Error de la API:** la API respondió con un código de error y su mensaje.
- **Sin conexión:** no se pudo contactar con la API en el tiempo de espera.

## Carátulas

La API entrega el nombre del archivo (por ejemplo `vid-0001.jpg`) y la app lo
busca en `assets/images/`. Si el archivo falta, dibuja un recuadro de color
según el tipo con el título centrado. Las imágenes son ficticias: cuando se
añadan archivos a esa carpeta no hay que cambiar el código.

## Limitaciones

- El tráfico HTTP sin cifrar se permite solo en la variante de depuración.
- No hay versión de escritorio ni web: el proyecto se dirige solo a Android.
- La API de la demo es de solo lectura.

## Pruebas

Dentro de `mobile/`, ejecutar `flutter test`. Las pruebas usan un cliente HTTP
falso: no necesitan la red ni la API en marcha.
