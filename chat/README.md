# chat — servidor de chat Java con sockets e hilos

## 1. Objetivo de la práctica

Implementar la fase **A4** del proyecto UDITflix-DEMO: un servidor de chat local en Java capaz de atender simultáneamente a varios clientes mediante **sockets TCP** e **hilos**, junto con un cliente de consola sencillo para la demostración en clase.

Es un proyecto Maven independiente: no usa Spring Boot, no se conecta a MySQL, no usa Flutter, WebSocket, Docker, Azure ni servicios externos. Su único propósito pedagógico es hacer visible la programación concurrente exigida en el Sprint 2 de PSP:

> «Dos clientes de prueba intercambian mensajes con el servidor Java (sockets e hilos).»

---

## 2. Requisitos de ejecución

- Java 17.
- Apache Maven 3.10.1 (o compatible).
- Git Bash / terminal de Windows 11.
- JUnit 5 para las pruebas automáticas.
- Sin dependencias externas en la implementación del chat.
- Codificación UTF-8 en cliente, servidor y archivos fuente.
- Tres terminales independientes para la demostración: servidor, cliente Ana y cliente Luis.

Rama de trabajo preparada para esta fase: `a4-chat-java`.

---

## 3. Arquitectura cliente-servidor

```
                         ┌──────────────────────────────────────┐
                         │            ServidorChat              │
                         │  hilo principal: main / servidor     │
                         │  ServerSocket(127.0.0.1, puerto)     │
                         │  accept() en bucle                   │
                         └──────────────────┬───────────────────┘
                                            │ nuevo Socket por cliente
             ┌──────────────────────────────┼──────────────────────────────┐
             ▼                              ▼                              ▼
 ┌───────────────────────┐    ┌───────────────────────┐    ┌───────────────────────┐
 │ Thread "cliente-1"    │    │ Thread "cliente-2"    │    │ Thread "cliente-N"    │
 │ ManejadorCliente      │    │ ManejadorCliente      │    │ ManejadorCliente      │
 └──────────┬────────────┘    └──────────┬────────────┘    └──────────┬────────────┘
            │                            │                            │
            └───────────────┬────────────┴────────────┬─────────────────┘
                            ▼                         ▼
                  ┌───────────────────────┐   ┌────────────────────────────┐
                  │  RegistroClientes     │   │ ClienteConectado           │
                  │  ConcurrentHashMap    │   │ BufferedWriter synchronized│
                  │  registro / difusión  │   │ envía una línea por cliente│
                  └───────────────────────┘   └────────────────────────────┘
```

Ideas clave:

- El **hilo principal** del servidor solo acepta conexiones.
- Cada cliente es atendido por un **Thread explícito**, con nombre `cliente-1`, `cliente-2`, etc.
- Los hilos de cliente son `daemon`: no impiden que el servidor termine al cerrarse.
- No se usa `ExecutorService`: queremos ver claramente dónde se crea cada hilo.
- El registro compartido usa `ConcurrentHashMap`.
- Cada cliente tiene un `BufferedWriter` protegido con `synchronized` para que dos hilos no escriban a la vez en el mismo socket.

---

## 4. Uso de `ServerSocket` y `Socket`

- **`ServerSocket`** se enlaza a `127.0.0.1` en el puerto indicado por `CHAT_PORT` o en el `5000` por defecto.
- **`accept()`** bloquea al hilo principal hasta que llega una conexión y devuelve un `Socket` nuevo para ese cliente.
- Cada **`Socket`** representa un extremo de la conexión TCP. El servidor lee del `InputStream` del socket y escribe en su `OutputStream`.
- El cierre del servidor libera el `ServerSocket` y cierra los sockets de los clientes registrados.
- Todos los streams usan `StandardCharsets.UTF_8`, por lo que funcionan tildes, `ñ` y emoji.

---

## 5. Uso de `Thread` y `Runnable`

- `ManejadorCliente` implementa `Runnable`: contiene el código que ejecutará cada hilo de cliente.
- `ServidorChat` crea el hilo de forma explícita:

```java
Thread hiloCliente = new Thread(manejador, nombreHilo);
hiloCliente.setDaemon(true);
hiloCliente.start();
```

- `LectorServidor` también implementa `Runnable` y se ejecuta en el hilo `lector-servidor` de cada cliente de consola.
- No se utilizan pools ni abstracciones que oculten la creación de hilos.

---

## 6. Gestión concurrente de clientes

### Mapa de hilos

| Hilo | Código que ejecuta | Responsabilidad |
|------|--------------------|-----------------|
| `main` (servidor) | `ServidorChat.iniciar()` | Crear el `ServerSocket`, aceptar conexiones y lanzar hilos de cliente. |
| `cliente-1`, `cliente-2`, ... | `ManejadorCliente.run()` | Registrar nombre, leer mensajes de un cliente y difundirlos. |
| `lector-servidor` (por cada cliente) | `LectorServidor.run()` | Mostrar mensajes del servidor mientras el usuario escribe. |
| `cierre-servidor` | `shutdown hook` | Cerrar el servidor al pulsar `Ctrl+C`. |
| `servidor-test` | `ServidorChatTest.setUp()` | Arrancar el servidor en un puerto libre durante las pruebas. |

### Problemas resueltos

1. **Dos clientes registran el mismo nombre a la vez.**
   `ConcurrentHashMap.putIfAbsent()` es atómico: solo uno consigue insertar. El otro recibe `* ERROR: El nombre ... ya está en uso.` y se cierra.

2. **Dos hilos escriben al mismo cliente al mismo tiempo.**
   `ClienteConectado.enviar()` y `ClienteConectado.cerrar()` son `synchronized`, por lo que no se mezclan líneas ni se cierra un socket mientras se está escribiendo.

3. **Un cliente se desconecta mientras otro difunde.**
   Si `enviar()` lanza `IOException`, `RegistroClientes` elimina ese cliente con `remove(nombre, cliente)` y cierra su socket. La iteración sobre `ConcurrentHashMap` sigue siendo segura.

4. **El hilo principal se bloquea esperando un cliente.**
   No: `accept()` se ejecuta en el hilo principal del servidor; los hilos `cliente-N` atienden la lectura y escritura de cada conexión.

5. **El cliente de consola se queda colgado si muere el servidor.**
   El hilo `lector-servidor` detecta `readLine() == null`, cierra el socket y termina el proceso. En `/salir`, el lector no fuerza la salida: el hilo principal cierra sus recursos de forma ordenada.

6. **Un cliente no recibe su propio mensaje.**
   `difundir(mensaje, nombreEmisor)` omite al cliente cuyo nombre coincide con el emisor.

---

## 7. Protocolo de comunicación

El protocolo está delimitado por líneas: cada mensaje termina con `\n` y se lee con `BufferedReader.readLine()`. No hay cabeceras binarias ni JSON.

1. El cliente crea un `Socket` contra `127.0.0.1:puerto`.
2. Envía como primera línea su nombre de usuario.
3. El `ManejadorCliente` valida longitud (1-20 caracteres), ausencia de espacios y unicidad.
4. `RegistroClientes.registrar()` usa `ConcurrentHashMap.putIfAbsent()`.
5. Si el registro es correcto, el servidor envía la bienvenida y difunde `* nombre se ha unido al chat.` al resto.
6. Cada línea posterior se interpreta como comando o mensaje normal.
7. Los mensajes normales se envían a todos menos al emisor como `nombre: mensaje`.
8. Los mensajes de sistema empiezan por `* `.
9. El límite de un mensaje es de 500 caracteres; si se supera, el servidor responde con `* ERROR: El mensaje supera los 500 caracteres.`
10. `/salir` cierra la conexión del cliente y avisa al resto.

Si el nombre no es válido o ya está en uso, el servidor envía `* ERROR: ...` y cierra la conexión.

---

## 8. Comandos disponibles

| Comando | Efecto |
|---------|--------|
| `/usuarios` | Muestra al cliente solicitante la lista ordenada de usuarios conectados. |
| `/salir` | Cierra la conexión del cliente y avisa al resto con `* nombre ha salido del chat.`. |
| Cualquier otra línea | Se difunde a los demás clientes como `nombre: mensaje`. |

---

## 9. Estructura de carpetas

```
chat/
├── pom.xml
├── README.md
└── src/
    ├── main/
    │   └── java/
    │       └── com/
    │           └── uditflix/
    │               └── chat/
    │                   ├── cliente/
    │                   │   └── ClienteChat.java
    │                   ├── modelo/
    │                   │   ├── ClienteConectado.java
    │                   │   └── RegistroClientes.java
    │                   └── servidor/
    │                       ├── ManejadorCliente.java
    │                       └── ServidorChat.java
    └── test/
        └── java/
            └── com/
                └── uditflix/
                    └── chat/
                        └── ServidorChatTest.java
```

La carpeta `target/` se genera con Maven y ya está ignorada por el `.gitignore` del repositorio.

---

## 10. Compilación

Desde Git Bash, situándonos en la carpeta `chat/`:

```bash
cd chat
mvn clean compile
```

Maven usa el plugin `maven-compiler-plugin` 3.16.0 con `release 17` y codificación UTF-8.

---

## 11. Cómo compilar y ejecutar el servidor

Puerto por defecto: `5000`. Escucha solo en `127.0.0.1`.

Opción A, usando el plugin `exec-maven-plugin` configurado en `pom.xml`:

```bash
cd chat
mvn exec:java
```

Opción B, usando las clases compiladas:

```bash
cd chat
mvn clean compile
java -cp target/classes com.uditflix.chat.servidor.ServidorChat
```

Si queremos usar otro puerto:

```bash
export CHAT_PORT=5010
mvn exec:java
```

También funciona con la sintaxis directa:

```bash
CHAT_PORT=5010 java -cp target/classes com.uditflix.chat.servidor.ServidorChat
```

Para detenerlo: `Ctrl+C` en la terminal del servidor. Con `mvn exec:java`, el nombre del hilo principal puede aparecer como `com.uditflix.chat.servidor.ServidorChat.main()`; con `java -cp` aparece simplemente `main`.

---

## 12. Cómo abrir dos clientes: tres terminales de Git Bash

### Terminal 1 — servidor

```bash
cd /c/JORGE/UDIT/proyectos-udit/UDITflix-DEMO/chat
mvn clean compile
java -cp target/classes com.uditflix.chat.servidor.ServidorChat
```

### Terminal 2 — cliente Ana

```bash
cd /c/JORGE/UDIT/proyectos-udit/UDITflix-DEMO/chat
java -cp target/classes com.uditflix.chat.cliente.ClienteChat
```

Introducir cuando lo pregunte:

```
ana
```

### Terminal 3 — cliente Luis

```bash
cd /c/JORGE/UDIT/proyectos-udit/UDITflix-DEMO/chat
java -cp target/classes com.uditflix.chat.cliente.ClienteChat
```

Introducir cuando lo pregunte:

```
luis
```

Si se usa un puerto alternativo, hay que ejecutar `export CHAT_PORT=5010` en **las tres terminales** antes de arrancar cada proceso.

---

## 13. Cómo ejecutar los tests

```bash
cd chat
mvn clean test
```

Las pruebas usan JUnit 5 y sockets reales, sin mocks. Cada prueba levanta el servidor en el puerto `0` (libre asignado por el sistema), usa timeouts y cierra sockets y servidor al terminar.

Casos cubiertos:

1. Un cliente puede conectarse y registrarse.
2. Dos clientes intercambian mensajes.
3. El emisor no recibe su propio mensaje.
4. El destinatario recibe el mensaje.
5. Se rechazan nombres duplicados.
6. `/usuarios` devuelve los usuarios conectados.
7. `/salir` desconecta al cliente y avisa al resto.
8. El servidor continúa funcionando después de desconectarse un cliente.
9. Se gestionan mensajes UTF-8 (`¿`, `ñ`, acentos y emoji).
10. Se rechazan mensajes de más de 500 caracteres.
11. Se rechazan nombres vacíos y con espacios.

---

## 14. Resultado esperado de la demostración

En la terminal del cliente Luis:

```
Introduce tu nombre de usuario: luis
* Bienvenido al chat, luis.
* Comandos disponibles: /usuarios, /salir
* Conectado a 127.0.0.1:5000. Escribe /salir para salir.
--------------------------------------------------
* ana se ha unido al chat.
¡Hola, ana! ¿Qué tal? ñandú 😊
ana: Hola luis, muy bien 😊
/usuarios
* Usuarios conectados: ana, luis
/salir
* Hasta pronto, luis.
* El servidor ha cerrado la conexión.
* Cliente finalizado.
```

En la terminal del cliente Ana:

```
Introduce tu nombre de usuario: ana
* Bienvenido al chat, ana.
* Comandos disponibles: /usuarios, /salir
* Conectado a 127.0.0.1:5000. Escribe /salir para salir.
--------------------------------------------------
* luis se ha unido al chat.
luis: ¡Hola, ana! ¿Qué tal? ñandú 😊
Hola luis, muy bien 😊
/usuarios
* Usuarios conectados: ana, luis
* luis ha salido del chat.
```

En la terminal del servidor:

```
========================================
  UDITflix Chat - Servidor
  Escuchando en 127.0.0.1:5000
  Hilo principal: main
========================================
* Nueva conexión aceptada desde /127.0.0.1:xxxxx -> hilo cliente-1
[cliente-1] Usuario registrado: ana
* Nueva conexión aceptada desde /127.0.0.1:xxxxx -> hilo cliente-2
[cliente-2] Usuario registrado: luis
[cliente-2] Mensaje de luis: ¡Hola, ana! ¿Qué tal? ñandú 😊
[cliente-1] Mensaje de ana: Hola luis, muy bien 😊
[cliente-2] luis ha solicitado salir.
[cliente-2] Usuario desconectado: luis
```

La demostración permite comprobar:

- Conexión de ambos clientes con hilos distintos (`cliente-1`, `cliente-2`).
- Intercambio de mensajes en ambos sentidos.
- Mensajes con tildes, `ñ` y emoji.
- Comando `/usuarios`.
- Salida de un cliente con aviso al otro.
- El servidor sigue funcionando después de esa salida.

---

## 15. Preguntas para la comprobación individual

1. **¿Qué hace exactamente `ServerSocket.accept()`?**
   Bloquea al hilo principal hasta que llega una conexión y devuelve un `Socket` nuevo para ese cliente.

2. **¿Por qué no usamos `ExecutorService`?**
   Porque el objetivo es ver explícitamente `new Thread(...)` y el nombre de cada hilo en la consola.

3. **¿Quién imprime `cliente-1`, `cliente-2`, etc.?**
   El nombre se pone al crear el `Thread` y se muestra en los mensajes de log del `ManejadorCliente`.

4. **¿Cómo se evitan nombres duplicados?**
   Con `ConcurrentHashMap.putIfAbsent()`, que inserta solo si la clave no existía. Es una operación atómica.

5. **¿Por qué `ClienteConectado.enviar()` es `synchronized`?**
   Para que dos hilos no escriban líneas mezcladas en el mismo `BufferedWriter`.

6. **¿Qué ocurre si un cliente se desconecta de golpe?**
   `readLine()` devuelve `null` o salta una `IOException`; su hilo limpia el registro y avisa al resto.

7. **¿Cómo sabe el servidor que un mensaje es de sistema?**
   Porque empieza por `* `. Los mensajes normales se envían como `nombre: mensaje`.

8. **¿Por qué el emisor no ve su propio mensaje?**
   El bucle de `difundir()` compara el nombre del receptor con el del emisor y lo omite.

9. **¿Para qué sirve el hilo `lector-servidor` del cliente?**
   Para recibir mensajes del servidor mientras el hilo principal lee el teclado. Permite enviar y recibir a la vez.

10. **¿Por qué el cliente no se queda colgado si el servidor cierra?**
    El hilo lector detecta el final del flujo, cierra el socket y termina el proceso. En `/salir`, el cierre lo hace el hilo principal de forma ordenada.

11. **¿Dónde se configura el puerto?**
    En la variable de entorno `CHAT_PORT`. Si no existe, se usa `5000`. En las pruebas se usa el puerto `0`.

12. **¿Cómo se consigue UTF-8?**
    Todos los `InputStreamReader` y `OutputStreamWriter` usan `StandardCharsets.UTF_8`, y el `pom.xml` declara `UTF-8` como codificación del proyecto.

13. **¿Qué diferencia hay entre `Thread` y `Runnable`?**
    `Thread` es el hilo en sí; `Runnable` es la tarea que ejecuta. Aquí `ManejadorCliente implements Runnable` y se pasa a `new Thread(...)`.

14. **¿Por qué `ConcurrentHashMap` y no un `HashMap` normal?**
    Porque varios hilos consultan, insertan y eliminan al mismo tiempo. `HashMap` no garantiza seguridad entre hilos.

15. **¿Qué demuestra la prueba con dos clientes?**
    Que los mensajes TCP llegan al otro cliente, que el emisor no se recibe a sí mismo y que el servidor sigue vivo tras una desconexión.
