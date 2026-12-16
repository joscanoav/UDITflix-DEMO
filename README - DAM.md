# Reto · Ingeniería inversa de UDITflix-DEMO

## Análisis, reproducción y comprensión de una aplicación móvil con Flutter, Java, Spring Boot y MySQL

| | |
|---|---|
| **Módulos** | 0490 · Programación de Servicios y Procesos / 0486 · Acceso a Datos / 0489 · Programación Multimedia y Dispositivos Móviles |
| **Ciclo** | 2.º DAM |
| **Curso** | 2026/2027 |
| **Proyecto de referencia** | UDITflix-DEMO |
| **Modalidad** | Individual o por equipos, según organización docente |
| **Herramientas** | Git Bash, MySQL 8.4, DBeaver, IntelliJ IDEA o VS Code, Postman, Android Studio y Flutter |

---

## Índice

1. Introducción
2. Objetivos
3. Arquitectura
4. Requisitos previos
5. Descargar el proyecto
6. Fase 1: base de datos
7. Fase 2: analizar la API
8. Fase 3: arrancar Spring Boot
9. Fase 4: Postman
10. Fase 5: levantar y analizar Flutter
11. Fase 6: experimentar con la conexión
12. Fase 7: aplicarlo al proyecto del equipo
13. Entregables
14. Evidencias
15. Criterios de evaluación
16. Consideraciones importantes
17. Conclusión

---

## 1. Introducción

En este reto trabajarás sobre una aplicación real de demostración desarrollada por el profesor: **UDITflix-DEMO**.

No comenzarás desde cero. Recibirás un proyecto funcional que tendrás que descargar, reproducir, ejecutar, analizar y comprender.

El objetivo es aplicar una metodología de **ingeniería inversa**: estudiar un producto terminado para identificar su arquitectura, sus componentes, las tecnologías utilizadas y la forma en que se comunican.

Una vez comprendido su funcionamiento, deberás trasladar lo aprendido a tu propio proyecto intermodular.

> **Importante:** UDITflix-DEMO es un proyecto didáctico de referencia. No es el proyecto oficial de ningún equipo. Cada equipo deberá adaptar los conocimientos a su propio diseño, modelo de datos, API y aplicación móvil.

## 2. Objetivos del reto

Al finalizar la actividad deberás ser capaz de:

1. Clonar un repositorio GitHub y comprender su estructura.
2. Identificar los componentes de una arquitectura cliente-servidor.
3. Reproducir una base de datos MySQL a partir de scripts SQL.
4. Comprender cómo se desarrolla una API REST con Java y Spring Boot.
5. Identificar la función de controladores, servicios, repositorios y entidades.
6. Ejecutar y comprobar endpoints mediante Postman.
7. Levantar una aplicación Flutter en un emulador Android.
8. Comprender cómo Flutter consume y representa la información de una API REST.
9. Analizar la gestión de errores y la pérdida de conexión con el servidor.
10. Aplicar la arquitectura estudiada al proyecto real de tu equipo.

## 3. Arquitectura de UDITflix-DEMO

**Flutter → API REST Spring Boot → MySQL 8.4**

| Componente | Tecnología | Responsabilidad |
|---|---|---|
| Aplicación móvil | Flutter / Dart | Interfaz, catálogo y navegación |
| API REST | Java / Spring Boot | Recibir solicitudes y devolver información |
| Persistencia | Spring Data JPA | Acceso a los datos |
| Base de datos | MySQL 8.4 | Almacenar contenidos |
| Administración SQL | DBeaver | Consultar y administrar MySQL |
| Pruebas de la API | Postman | Verificar endpoints y respuestas |
| Control de versiones | Git / GitHub | Gestionar el código fuente |

```text
              USUARIO
                 |
                 v
        +--------------------+
        |    APP FLUTTER     |
        | Catálogo, ficha    |
        | Imágenes locales   |
        +--------------------+
                 |
                 | HTTP / JSON
                 v
        +--------------------+
        |     API REST       |
        | Java + Spring Boot |
        | Controller         |
        | Service            |
        | Repository         |
        | Entity             |
        +--------------------+
                 |
                 | JDBC / JPA
                 v
        +--------------------+
        |     MYSQL 8.4      |
        | Base: uditflix     |
        | Tabla: contenidos  |
        +--------------------+
```

La aplicación Flutter **no accede directamente a MySQL**. Todas las consultas pasan por la API REST.

## 4. Requisitos previos

| Herramienta | Versión o detalle | Comprobación (Git Bash) |
|---|---|---|
| Git y Git Bash | Reciente | `git --version` |
| Java (JDK) | 17 o superior | `java -version` |
| MySQL Server | 8.4 | Ver apartado 6.1 |
| DBeaver | Reciente | Abrir la aplicación |
| IntelliJ IDEA o VS Code | Con extensiones Flutter y Dart si usas VS Code | |
| Postman | Reciente | Abrir la aplicación |
| Android Studio | SDK de Android y un emulador (`Pixel_6`) | `flutter emulators` |
| Flutter SDK | 3.47.4, canal estable | `flutter --version` |

No hace falta reinstalar lo que ya tengas. La aplicación móvil **solo da soporte a Android**: no está preparada para navegador ni escritorio.

## 5. Descargar el proyecto

Repositorio: <https://github.com/joscanoav/UDITflix-DEMO>

```bash
git clone https://github.com/joscanoav/UDITflix-DEMO.git
cd UDITflix-DEMO
code .
```

Estructura principal:

```text
UDITflix-DEMO/
├── backend/    API Java Spring Boot
├── database/   Scripts SQL de MySQL
├── mobile/     Aplicación Flutter
├── chat/       Proyecto Java de comunicación
├── docs/       Documentación
└── README.md
```

En este reto nos centraremos en `database/`, `backend/` y `mobile/`.

## 6. Fase 1: reproducir la base de datos

### 6.1. Iniciar MySQL

En PowerShell:

```powershell
Get-Service *MySQL*
```

El servicio debe estar en estado `Running`. También puedes comprobarlo conectando desde DBeaver a tu servidor local.

### 6.2. Scripts y orden de ejecución

> **ATENCIÓN:** el primer script contiene `DROP DATABASE IF EXISTS uditflix`. Borra la base existente y todos sus datos. Utilízalo solo para reconstruir el entorno de demostración.

Ejecuta cada script completo en DBeaver (`Alt + X`), en este orden:

| Orden | Script (dentro de `database/`) | Cuenta | Qué hace |
|---|---|---|---|
| 1 | `02-modelo-y-datos/01_recrear_base.sql` | `root` | Borra y crea la base vacía |
| 2 | `02-modelo-y-datos/02_esquema.sql` | `root` | Crea la tabla `contenidos` |
| 3 | `02-modelo-y-datos/03_datos_ficticios.sql` | `root` | Inserta 12 contenidos |
| 4 | `03-usuarios-roles-privilegios/01_usuarios.sql` | `root` | Crea `uditflix_admin` y `uditflix_api` |
| 5 | `05-pruebas-y-evidencias/01_comprobacion.sql` | `root` y `uditflix_api` | Comprueba lo permitido y lo prohibido (lee sus comentarios: algunas sentencias deben fallar) |

**Contraseñas (script 4):**

1. Copia el contenido a un script **nuevo** de DBeaver.
2. Sustituye `CAMBIAR_CONTRASENA_ADMIN` y `CAMBIAR_CONTRASENA_API`.
3. Ejecuta la copia y ciérrala **sin guardar**.

Si las cuentas ya existen, `CREATE USER IF NOT EXISTS` no cambia sus contraseñas. Usa `ALTER USER`.

### 6.3. Comprobar la base de datos

```sql
SHOW DATABASES LIKE 'uditflix';
SHOW TABLES FROM uditflix;
DESCRIBE uditflix.contenidos;

SELECT COUNT(*) AS total FROM uditflix.contenidos;

SELECT tipo, COUNT(*) AS cantidad
FROM uditflix.contenidos
GROUP BY tipo
ORDER BY tipo;
```

| Tipo | Registros |
|---|---:|
| COMIC | 3 |
| IMAGEN | 2 |
| JUEGO | 3 |
| VIDEO | 4 |
| **Total** | **12** |

**Evidencia 01:** DBeaver mostrando la base de datos.
**Evidencia 02:** la tabla con los doce registros.

## 7. Fase 2: analizar la API REST Java

No tienes que programar otra API. Primero debes comprender la que ya existe.

### 7.1. Localizar el backend

Desde la raíz del proyecto:

```bash
ls backend
```

Identifica `pom.xml` (dependencias y configuración de Maven), `mvnw` (lanzador de Maven), `src/main/java`, `src/main/resources` y `application.properties` (configuración de Spring Boot).

### 7.2. La conexión a MySQL

Archivo `backend/src/main/resources/application.properties`:

```properties
spring.application.name=api
server.port=${API_PORT:8080}
spring.datasource.url=jdbc:mysql://${MYSQL_HOST:localhost}:${MYSQL_PORT:3306}/${MYSQL_DATABASE:uditflix}?allowPublicKeyRetrieval=true
spring.datasource.username=${DB_USER}
spring.datasource.password=${DB_PASSWORD}
spring.jpa.hibernate.ddl-auto=none
spring.jpa.open-in-view=false
```

| Propiedad | Función |
|---|---|
| `server.port` | Puerto de la API |
| `spring.datasource.url` | Dirección de MySQL y base de datos |
| `spring.datasource.username` | Usuario de conexión |
| `spring.datasource.password` | Contraseña |
| `spring.jpa.hibernate.ddl-auto` | Con `none`, Hibernate no modifica el esquema |
| `spring.jpa.open-in-view` | Con `false`, la sesión JPA no queda abierta durante toda la petición web |

La API usa la cuenta `uditflix_api`, que **solo puede leer** `uditflix.contenidos`. No se conecta con `root` ni con la cuenta administradora (principio de mínimo privilegio).

### 7.3. Las capas de la API

Paquete `backend/src/main/java/com/uditflix/api/contenidos/`:

| Componente | Responsabilidad |
|---|---|
| `Contenido.java` | Entidad de datos |
| `ContenidoRepository.java` | Acceso a la base de datos |
| `ContenidoService.java` | Lógica de negocio |
| `ContenidoController.java` | Recibe las solicitudes HTTP |
| `ContenidoRespuesta.java` | Datos que se devuelven al cliente |
| `ManejadorErrores.java` | Convierte las excepciones en respuestas de error |

Responde:

1. ¿Qué representa una entidad?
2. ¿Para qué sirve un repositorio?
3. ¿Qué responsabilidad tiene un servicio?
4. ¿Qué función cumple un controlador REST?
5. ¿Por qué conviene separar estas responsabilidades?
6. ¿Por qué puede interesar devolver un objeto de respuesta distinto de la entidad?

## 8. Fase 3: arrancar Spring Boot

Debes ser capaz de arrancar la API desde Git Bash sin escribir contraseñas en el código.

### 8.1. Entrar en `backend`

```bash
cd backend
ls        # debe aparecer mvnw
```

### 8.2. Definir las variables de entorno

```bash
export MYSQL_HOST="localhost"
export MYSQL_PORT="3306"
export MYSQL_DATABASE="uditflix"
export DB_USER="uditflix_api"
read -s -p "Contraseña de uditflix_api: " DB_PASSWORD; echo
export DB_PASSWORD
```

La contraseña no se ve al escribirla. Las variables solo existen en esa terminal: si abres otra, repite el bloque.

### 8.3. Arrancar la API

```bash
./mvnw spring-boot:run
```

Espera un mensaje similar a `Started ApiApplication in X.XXX seconds`. **No cierres esta terminal** mientras uses Postman o la aplicación.

### 8.4. Comprobar que responde

Abre <http://localhost:8080/api/contenidos>. Debe aparecer un JSON con 12 contenidos.

| Síntoma | Qué revisar |
|---|---|
| `Access denied for user` | Usuario, contraseña y variables de entorno |
| `Communications link failure` | El servicio MySQL y el puerto |
| `Unknown database` | Repetir la fase 1 |
| `Port 8080 was already in use` | Otra API abierta: ciérrala |

**Evidencia 03:** la API arrancada.
**Evidencia 04:** el JSON en el navegador.

## 9. Fase 4: comprobar la API con Postman

1. En Postman, pulsa **Import** y elige `backend/postman/uditflix-api.postman_collection.json`.
2. Abre la colección **UDITflix-DEMO · API REST A2**.
3. Comprueba que la variable `baseUrl` vale `http://localhost:8080`.

| Operación | Método | Endpoint |
|---|---|---|
| Catálogo completo | GET | `/api/contenidos` |
| Filtro por tipo | GET | `/api/contenidos?tipo=VIDEO` |
| Filtro por género | GET | `/api/contenidos?genero=Aventura` |
| Búsqueda por título | GET | `/api/contenidos?q=faro` |
| Detalle | GET | `/api/contenidos/vid-0001` |
| Detalle inexistente | GET | `/api/contenidos/no-existe` |
| Tipo no válido | GET | `/api/contenidos?tipo=SERIE` |

En cada petición observa el método, la URL, el código de respuesta, el JSON, el número de registros y los mensajes de error.

Preguntas de investigación:

1. ¿Qué diferencia hay entre GET y POST?
2. ¿Qué significan los códigos 200, 400 y 404?
3. ¿Qué formato de datos devuelve la API?
4. ¿Por qué Postman permite comprobar la API sin ejecutar Flutter?
5. ¿Qué sucede al pedir un contenido que no existe? ¿Y un tipo no válido?

**Evidencia 05:** catálogo completo.
**Evidencia 06:** búsqueda por título.
**Evidencia 07:** consulta de detalle.
**Evidencia 08:** una respuesta de error.

## 10. Fase 5: levantar y analizar la aplicación Flutter

Necesitas **dos terminales**: la primera sigue con la API arrancada (fase 3) y en la segunda trabajarás con Flutter.

### Paso 1. Comprobar Flutter y Android

```bash
flutter --version
flutter doctor
```

`Flutter` y `Android toolchain` deben salir correctos. Si faltan licencias:

```bash
flutter doctor --android-licenses
```

Los avisos de Visual Studio (escritorio Windows) o Chrome (web) no afectan a este reto.

### Paso 2. Descargar las dependencias

Desde la raíz del proyecto:

```bash
cd mobile
flutter pub get
```

### Paso 3. Arrancar el emulador

```bash
flutter emulators
flutter emulators --launch Pixel_6
```

Si `Pixel_6` no aparece en la lista, créalo en Android Studio: **Device Manager → Create Virtual Device → Pixel 6**, descarga una imagen del sistema y finaliza.

Espera a ver la pantalla de inicio del móvil.

### Paso 4. Comprobar el dispositivo

```bash
flutter devices
```

Debe aparecer algo como `emulator-5554`. Anota el identificador.

### Paso 5. Comprobar que la API está encendida

```bash
curl -s http://localhost:8080/api/contenidos | grep -o idContenido | wc -l
```

Debe imprimir `12`.

### Paso 6. Ejecutar la aplicación

Dentro de `mobile/`:

```bash
# Sustituye emulator-5554 por el identificador que te haya salido
flutter run -d emulator-5554
```

La primera compilación puede tardar varios minutos porque Gradle descarga componentes. Deja la terminal abierta.

| Tecla | Acción |
|---|---|
| `r` | Recarga rápida tras cambiar código |
| `R` | Reinicia la aplicación |
| `q` | Detiene la aplicación |

Si añades o cambias imágenes en `assets/`, pulsa `q` y vuelve a ejecutar `flutter run`.

**Alternativa en VS Code:** abre la carpeta `mobile/`, elige el emulador en la barra inferior, abre `lib/main.dart` y pulsa `F5`.

### Paso 7. Comprobar el funcionamiento

1. Aparece el catálogo con 12 contenidos y sus carátulas.
2. El filtro «Vídeo» muestra 4 y «Todos» vuelve a mostrar 12.
3. Al buscar `capitan` aparece 1 resultado.
4. Se abre la ficha de detalle.
5. Los datos coinciden con los registros de MySQL.
6. Al buscar `zzzz` se indica que no hay resultados.

Puedes pasar las pruebas automáticas (no necesitan la API):

```bash
flutter analyze
flutter test
```

### La dirección de la API

La URL base está en `lib/config/api_config.dart`. Por defecto es `http://10.0.2.2:8080`, porque dentro del emulador `localhost` es el propio emulador y `10.0.2.2` apunta a tu ordenador. No tienes que cambiarla para usar el emulador.

**Con un móvil real por USB (opcional):** activa la depuración USB y ejecuta:

```bash
adb reverse tcp:8080 tcp:8080
flutter run --dart-define=API_BASE_URL=http://localhost:8080
```

Si Git Bash no encuentra `adb`, está en la carpeta `platform-tools` del SDK de Android.

### Problemas frecuentes

| Síntoma | Solución |
|---|---|
| `No supported devices connected` | Arranca el emulador y repite `flutter devices` |
| `No pubspec.yaml file found` | No estás en `mobile/` |
| «Sin conexión con el servidor» | Comprueba la API (paso 5) y la URL base |
| Error al compilar tras un intento fallido | `flutter clean`, `flutter pub get` y `flutter run` |
| Salen recuadros de color en vez de carátulas | Revisa `assets/images/` y reinicia con `q` y `flutter run` |

### Analizar la comunicación Flutter–API

| Qué buscar | Dónde |
|---|---|
| Punto de entrada | `lib/main.dart` |
| URL de la API | `lib/config/api_config.dart` |
| Modelo y conversión desde JSON | `lib/modelos/contenido.dart` |
| Peticiones HTTP | `lib/servicios/api_cliente.dart` |
| Excepciones | `lib/servicios/excepciones_api.dart` |
| Catálogo y ficha | `lib/pantallas/` |
| Carátulas, tarjetas y estados | `lib/widgets/` |
| Declaración de imágenes | `pubspec.yaml` y `assets/images/` |

Preguntas de investigación:

1. ¿Qué es un modelo de datos en Flutter?
2. ¿Qué representa una respuesta JSON?
3. ¿Cómo se transforma el JSON en objetos Dart?
4. ¿Qué función tiene el servicio que hace las peticiones HTTP?
5. ¿Cómo se actualiza la interfaz cuando llegan los datos?
6. ¿Por qué Flutter no debe conectarse directamente a MySQL?
7. ¿Qué diferencia hay entre una imagen local y una obtenida desde un servidor?

**Evidencia 09:** el catálogo.
**Evidencia 10:** una ficha de detalle.

## 11. Fase 6: experimentar con la conexión

1. Con MySQL y Spring Boot activos, comprueba que el catálogo carga.
2. Detén Spring Boot con `Ctrl + C`.
3. En la aplicación, pulsa un filtro para forzar una petición.
4. Debe aparecer «Sin conexión con el servidor» y el botón «Reintentar».
5. Arranca de nuevo Spring Boot en la misma terminal con `./mvnw spring-boot:run`.
6. Pulsa «Reintentar» y comprueba que se recupera.

Responde:

- ¿Por qué falla la consulta al detener la API?
- ¿Puede Flutter seguir consultando MySQL directamente?
- ¿Qué componentes deben estar activos para que funcione el catálogo?
- ¿Qué diferencia hay entre un error de conexión y un error de consulta?
- ¿Cómo informa la aplicación al usuario? ¿Lo mejorarías?

**Evidencia 11:** la aplicación con la API detenida.

## 12. Fase 7: aplicarlo al proyecto de tu equipo

**Esta es la parte principal del reto.** No debes copiar la base de datos de UDITflix ni sus contenidos: utiliza los criterios técnicos aprendidos para construir la solución que necesita vuestro proyecto.

### 12.1. Modelo de datos

- Qué información necesita almacenar la aplicación.
- Qué tablas son necesarias y qué campos tiene cada una.
- Qué relaciones existen.
- Qué claves primarias y foráneas necesitáis.

### 12.2. API

Qué debe proporcionar el backend a Flutter: listado principal, detalle, búsqueda, filtrado y gestión de errores. Cada equipo adapta los endpoints a sus funcionalidades.

### 12.3. Comunicación con Flutter

- Qué pantallas necesitan información del backend.
- Qué modelos Dart representan los datos.
- Qué servicios harán las peticiones.
- Cómo se mostrarán la carga, los errores y los datos.

### 12.4. Diagrama de arquitectura

```text
USUARIO → APP FLUTTER → (HTTP/JSON) → API REST JAVA → SERVICIOS → REPOSITORIOS → MYSQL
```

El diagrama debe reflejar las decisiones reales del equipo, no copiar las capas del ejemplo.

**Evidencia 12:** diagrama de arquitectura del equipo.

## 13. Entregables

### Parte A. Reproducción y análisis

1. Repositorio clonado y operativo.
2. Base de datos creada y cargada.
3. API arrancada correctamente.
4. Endpoints probados con Postman.
5. Aplicación Flutter ejecutada.
6. Evidencias 01 a 11.
7. Documento breve sobre la arquitectura y el funcionamiento, con las respuestas a las preguntas.

### Parte B. Aplicación al proyecto intermodular

1. Diagrama de arquitectura del equipo (evidencia 12).
2. Modelo de datos.
3. Endpoints necesarios.
4. Comunicación entre Flutter y la API.
5. Propuesta de organización del backend.
6. Conocimientos de UDITflix-DEMO que aplicaréis.

## 14. Organización de evidencias

```text
evidencias/
└── ingenieria-inversa/
    ├── 01_base_datos.png
    ├── 02_datos_mysql.png
    ├── 03_api_arrancada.png
    ├── 04_json_navegador.png
    ├── 05_postman_catalogo.png
    ├── 06_postman_busqueda.png
    ├── 07_postman_detalle.png
    ├── 08_postman_error.png
    ├── 09_flutter_catalogo.png
    ├── 10_flutter_detalle.png
    ├── 11_api_desconectada.png
    └── 12_arquitectura_equipo.png
```

No incluyas contraseñas, archivos `.env` reales ni datos personales. Revisa las capturas antes de entregarlas.

## 15. Criterios de evaluación

| Criterio | Qué se valorará |
|---|---|
| Reproducción del entorno | Capacidad para clonar y ejecutar el proyecto |
| Base de datos | Creación correcta del esquema y carga de datos |
| API REST | Comprensión de la arquitectura Java / Spring Boot |
| Postman | Capacidad para probar y analizar endpoints |
| Flutter | Puesta en marcha y comprensión de la comunicación con el backend |
| Ingeniería inversa | Identificación de componentes y responsabilidades |
| Aplicación al proyecto | Adaptación de los conocimientos al proyecto real |
| Documentación | Claridad de las explicaciones y evidencias |

## 16. Consideraciones importantes

- UDITflix-DEMO es un proyecto de referencia del profesor.
- No modifiques la rama principal del repositorio de referencia.
- No guardes contraseñas reales en el repositorio.
- No conectes Flutter directamente a MySQL.
- No uses `root` para la conexión de Spring Boot.
- No copies el modelo de datos de UDITflix a tu proyecto.
- El tráfico HTTP sin cifrar solo se permite en la versión de depuración; en producción se usa HTTPS.
- Las decisiones de arquitectura deben coordinarse con el equipo.
- El chat Java con sockets e hilos es independiente y no forma parte de esta actividad.

## 17. Conclusión

El objetivo no es solo conseguir que una aplicación funcione, sino comprender por qué funciona, cómo se ha construido y qué decisiones permiten que sus componentes trabajen juntos.

Has recorrido la arquitectura completa:

**MySQL → Java / Spring Boot → API REST → Postman → Flutter.**

Ahora demuestra que sabes interpretarla y aplicarla a tu propio proyecto intermodular.

**La ingeniería inversa es el punto de partida. La aplicación práctica a vuestro proyecto es el verdadero objetivo.**
