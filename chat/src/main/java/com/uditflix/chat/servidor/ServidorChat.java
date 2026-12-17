package com.uditflix.chat.servidor;

import com.uditflix.chat.modelo.RegistroClientes;

import java.io.IOException;
import java.io.PrintStream;
import java.net.InetAddress;
import java.net.ServerSocket;
import java.net.Socket;
import java.net.SocketException;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * Servidor TCP del chat.
 * El hilo principal acepta conexiones y crea un hilo nuevo por cada cliente.
 */
public class ServidorChat {

    public static final String HOST = "127.0.0.1";
    public static final int PUERTO_POR_DEFECTO = 5000;
    public static final String VARIABLE_PUERTO = "CHAT_PORT";

    private final int puertoConfigurado;
    private final RegistroClientes registro = new RegistroClientes();
    private final AtomicInteger contadorClientes = new AtomicInteger(0);
    private volatile boolean enMarcha = false;
    private volatile ServerSocket serverSocket;

    public ServidorChat(int puertoConfigurado) {
        this.puertoConfigurado = puertoConfigurado;
    }

    /**
     * Inicia el servidor y se queda aceptando clientes.
     * Este método bloquea el hilo actual, que debe ser el hilo principal.
     */
    public void iniciar() throws IOException {
        // Se enlaza solo a localhost para que el chat sea local.
        ServerSocket socketServidor = new ServerSocket(puertoConfigurado, 50, InetAddress.getByName(HOST));
        // Publicación volatile: otros hilos ven siempre el socket ya enlazado.
        serverSocket = socketServidor;
        enMarcha = true;

        System.out.println("========================================");
        System.out.println("  UDITflix Chat - Servidor");
        System.out.println("  Escuchando en " + HOST + ":" + getPuerto());
        System.out.println("  Hilo principal: " + Thread.currentThread().getName());
        System.out.println("========================================");

        // El hilo principal se dedica exclusivamente a aceptar conexiones.
        while (enMarcha) {
            try {
                Socket socketCliente = socketServidor.accept();

                // Se imprime antes de arrancar el hilo para que el orden de la consola sea claro.
                int numeroCliente = contadorClientes.incrementAndGet();
                String nombreHilo = "cliente-" + numeroCliente;
                System.out.println("* Nueva conexión aceptada desde "
                        + socketCliente.getRemoteSocketAddress()
                        + " -> hilo " + nombreHilo);

                // Cada cliente recibe un hilo propio con nombre identificable.
                ManejadorCliente manejador = new ManejadorCliente(socketCliente, registro, nombreHilo);
                Thread hiloCliente = new Thread(manejador, nombreHilo);
                // Un hilo de cliente no debe impedir que el servidor termine.
                hiloCliente.setDaemon(true);
                hiloCliente.start();

            } catch (SocketException e) {
                // Si el servidor se está cerrando, esta excepción es esperable.
                if (enMarcha) {
                    System.err.println("* Error al aceptar conexión: " + e.getMessage());
                }
            }
        }

        System.out.println("* Servidor detenido.");
    }

    /**
     * Cierra el servidor para dejar de aceptar conexiones.
     */
    public void cerrar() {
        enMarcha = false;

        // Primero liberamos el accept() y después las conexiones de los clientes.
        ServerSocket socketServidor = this.serverSocket;
        if (socketServidor != null && !socketServidor.isClosed()) {
            try {
                socketServidor.close();
            } catch (IOException e) {
                System.err.println("* Error al cerrar el servidor: " + e.getMessage());
            }
        }

        registro.cerrarTodo();
    }

    /**
     * Devuelve el puerto real del servidor.
     * Si se configuró con 0, este valor solo es válido después de iniciar.
     */
    public int getPuerto() {
        if (serverSocket != null && serverSocket.isBound()) {
            return serverSocket.getLocalPort();
        }
        return puertoConfigurado;
    }

    public boolean estaEnMarcha() {
        return enMarcha;
    }

    public RegistroClientes getRegistro() {
        return registro;
    }

    /**
     * Lee el puerto desde la variable de entorno CHAT_PORT.
     * Si no existe o no es válida, usa 5000.
     */
    public static int leerPuertoDesdeEntorno() {
        String valor = System.getenv(VARIABLE_PUERTO);
        if (valor == null || valor.isBlank()) {
            return PUERTO_POR_DEFECTO;
        }

        try {
            int puerto = Integer.parseInt(valor.trim());
            if (puerto < 1 || puerto > 65535) {
                System.err.println("* Puerto inválido en " + VARIABLE_PUERTO + ": " + valor
                        + ". Se usará " + PUERTO_POR_DEFECTO + ".");
                return PUERTO_POR_DEFECTO;
            }
            return puerto;
        } catch (NumberFormatException e) {
            System.err.println("* No se pudo leer " + VARIABLE_PUERTO + ": " + valor
                    + ". Se usará " + PUERTO_POR_DEFECTO + ".");
            return PUERTO_POR_DEFECTO;
        }
    }

    public static void main(String[] args) {
        configurarConsolaUtf8();

        int puerto = leerPuertoDesdeEntorno();
        ServidorChat servidor = new ServidorChat(puerto);

        // Permite parar el servidor con Ctrl+C.
        Runtime.getRuntime().addShutdownHook(new Thread(() -> {
            System.out.println();
            System.out.println("* Cerrando servidor...");
            servidor.cerrar();
        }, "cierre-servidor"));

        try {
            servidor.iniciar();
        } catch (IOException e) {
            System.err.println("* No se pudo iniciar el servidor: " + e.getMessage());
        }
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
}
