package com.uditflix.chat.cliente;

import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.PrintStream;
import java.net.ConnectException;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.atomic.AtomicBoolean;

/**
 * Cliente de consola para el chat UDITflix.
 * Usa un hilo lector para mostrar mensajes mientras el hilo principal envía.
 */
public class ClienteChat {

    public static final String HOST_POR_DEFECTO = "127.0.0.1";
    public static final int PUERTO_POR_DEFECTO = 5000;
    public static final String VARIABLE_PUERTO = "CHAT_PORT";

    public static void main(String[] args) {
        configurarConsolaUtf8();

        String host = HOST_POR_DEFECTO;
        int puerto = leerPuertoDesdeEntorno();

        try (
                BufferedReader consola = new BufferedReader(
                        new InputStreamReader(System.in, StandardCharsets.UTF_8))
        ) {
            System.out.print("Introduce tu nombre de usuario: ");
            String nombre = consola.readLine();
            if (nombre == null || nombre.trim().isEmpty()) {
                System.out.println("* Nombre vacío. Saliendo.");
                return;
            }

            try (
                    Socket socket = new Socket(host, puerto);
                    BufferedReader entradaServidor = new BufferedReader(
                            new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
                    BufferedWriter salidaServidor = new BufferedWriter(
                            new OutputStreamWriter(socket.getOutputStream(), StandardCharsets.UTF_8))
            ) {
                // El hilo lector recibe mensajes del servidor en paralelo.
                AtomicBoolean salidaVoluntaria = new AtomicBoolean(false);
                Thread hiloLector = new Thread(
                        new LectorServidor(entradaServidor, socket, salidaVoluntaria), "lector-servidor");
                hiloLector.setDaemon(true);
                hiloLector.start();

                // La primera línea que se envía al servidor es el nombre.
                enviarLinea(salidaServidor, nombre.trim());

                System.out.println("* Conectado a " + host + ":" + puerto + ". Escribe /salir para salir.");
                System.out.println("* Escribe /usuarios para ver quién está conectado.");
                System.out.println("--------------------------------------------------");

                // El hilo principal se dedica a leer teclado y enviar mensajes.
                String linea;
                while ((linea = consola.readLine()) != null) {
                    String mensaje = linea.trim();
                    if (mensaje.isEmpty()) {
                        continue;
                    }

                    enviarLinea(salidaServidor, mensaje);

                    if (mensaje.equalsIgnoreCase("/salir")) {
                        // La salida es voluntaria: el lector no debe terminar el proceso solo.
                        salidaVoluntaria.set(true);
                        break;
                    }
                }

                // Esperamos un tiempo acotado a que el lector muestre la respuesta del servidor.
                try {
                    hiloLector.join(500);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }

        } catch (ConnectException e) {
            System.err.println("* No se pudo conectar con el servidor en " + host + ":" + puerto);
            System.err.println("* Comprueba que el servidor está arrancado.");
        } catch (IOException e) {
            System.err.println("* Conexión cerrada: " + e.getMessage());
        }

        System.out.println("* Cliente finalizado.");
    }

    /**
     * Envía una línea de texto al servidor usando UTF-8.
     */
    private static void enviarLinea(BufferedWriter salida, String mensaje) throws IOException {
        salida.write(mensaje);
        salida.newLine();
        salida.flush();
    }

    /**
     * Lee el puerto desde la variable de entorno CHAT_PORT.
     */
    private static int leerPuertoDesdeEntorno() {
        String valor = System.getenv(VARIABLE_PUERTO);
        if (valor == null || valor.isBlank()) {
            return PUERTO_POR_DEFECTO;
        }
        try {
            int puerto = Integer.parseInt(valor.trim());
            if (puerto >= 1 && puerto <= 65535) {
                return puerto;
            }
        } catch (NumberFormatException e) {
            // Se usará el puerto por defecto.
        }
        System.err.println("* Valor de " + VARIABLE_PUERTO + " inválido. Se usará " + PUERTO_POR_DEFECTO + ".");
        return PUERTO_POR_DEFECTO;
    }

    /**
     * Ajusta la salida de consola a UTF-8 para mostrar bien acentos en Windows.
     */
    private static void configurarConsolaUtf8() {
        try {
            System.setOut(new PrintStream(System.out, true, StandardCharsets.UTF_8));
            System.setErr(new PrintStream(System.err, true, StandardCharsets.UTF_8));
        } catch (Exception e) {
            // Si no se puede cambiar, se usa la configuración por defecto.
        }
    }

    /**
     * Hilo lector: muestra por pantalla todo lo que envía el servidor.
     */
    private static class LectorServidor implements Runnable {

        private final BufferedReader entrada;
        private final Socket socket;
        private final AtomicBoolean salidaVoluntaria;

        private LectorServidor(BufferedReader entrada, Socket socket, AtomicBoolean salidaVoluntaria) {
            this.entrada = entrada;
            this.socket = socket;
            this.salidaVoluntaria = salidaVoluntaria;
        }

        @Override
        public void run() {
            try {
                String mensaje;
                while ((mensaje = entrada.readLine()) != null) {
                    System.out.println(mensaje);
                }

                // Si readLine() devuelve null, el servidor cerró la conexión.
                System.out.println("* El servidor ha cerrado la conexión.");
            } catch (IOException e) {
                // Si el socket se cerró localmente, es una salida normal.
                if (!socket.isClosed()) {
                    System.out.println("* Se perdió la conexión con el servidor.");
                }
            } finally {
                cerrarSocket();

                // Si el servidor cerró la conexión, evita que el usuario quede
                // bloqueado indefinidamente en System.in. En /salir no terminamos
                // desde aquí para que el hilo principal cierre sus recursos.
                if (!salidaVoluntaria.get()) {
                    System.exit(0);
                }
            }
        }

        private void cerrarSocket() {
            try {
                if (!socket.isClosed()) {
                    socket.close();
                }
            } catch (IOException e) {
                // No hay más acciones posibles.
            }
        }
    }
}
