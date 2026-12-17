package com.uditflix.chat;

import com.uditflix.chat.servidor.ServidorChat;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.net.Socket;
import java.net.SocketTimeoutException;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class ServidorChatTest {

    private ServidorChat servidor;
    private Thread hiloServidor;

    @BeforeEach
    void setUp() throws Exception {
        // Puerto 0 = el sistema operativo asigna un puerto libre.
        servidor = new ServidorChat(0);
        hiloServidor = new Thread(() -> {
            try {
                servidor.iniciar();
            } catch (IOException e) {
                // Si el servidor se cierra durante la prueba, esta excepción es normal.
                if (servidor.estaEnMarcha()) {
                    throw new RuntimeException("Error inesperado en el servidor", e);
                }
            }
        }, "servidor-test");
        hiloServidor.start();

        esperarServidorListo();
    }

    @AfterEach
    void tearDown() throws Exception {
        if (servidor != null) {
            servidor.cerrar();
        }
        if (hiloServidor != null) {
            hiloServidor.join(3000);
        }
    }

    @Test
    void unClientePuedeConectarseYRegistrarse() throws Exception {
        try (ClientePrueba ana = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana")) {
            String bienvenida = ana.leerLineaQueContenga("Bienvenido");

            assertNotNull(bienvenida);
            assertTrue(bienvenida.contains("ana"));
        }
    }

    @Test
    void dosClientesPuedenIntercambiarMensajes() throws Exception {
        try (ClientePrueba ana = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana");
             ClientePrueba luis = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "luis")) {

            ana.leerLineaQueContenga("Bienvenido");
            luis.leerLineaQueContenga("Bienvenido");

            // Ana debe recibir el aviso de que Luis se ha unido.
            ana.leerLineaQueContenga("luis se ha unido");

            ana.enviar("Hola Luis");
            String recibidoPorLuis = luis.leerLineaQueContenga("Hola Luis");

            assertEquals("ana: Hola Luis", recibidoPorLuis);
        }
    }

    @Test
    void elEmisorNoRecibeSuPropioMensaje() throws Exception {
        try (ClientePrueba ana = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana");
             ClientePrueba luis = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "luis")) {

            ana.leerLineaQueContenga("Bienvenido");
            luis.leerLineaQueContenga("Bienvenido");
            ana.leerLineaQueContenga("luis se ha unido");

            ana.enviar("mensaje privado de prueba");

            // Luis sí lo recibe.
            assertEquals("ana: mensaje privado de prueba", luis.leerLineaQueContenga("mensaje privado de prueba"));

            // Ana no debe recibir su propio mensaje difundido.
            assertFalse(ana.recibeMensajeEnTiempo("ana: mensaje privado de prueba", 700));
        }
    }

    @Test
    void elDestinatarioRecibeElMensaje() throws Exception {
        try (ClientePrueba ana = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana");
             ClientePrueba luis = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "luis")) {

            ana.leerLineaQueContenga("Bienvenido");
            luis.leerLineaQueContenga("Bienvenido");
            ana.leerLineaQueContenga("luis se ha unido");

            luis.enviar("¿Qué tal, Ana?");
            String recibido = ana.leerLineaQueContenga("¿Qué tal, Ana?");

            assertEquals("luis: ¿Qué tal, Ana?", recibido);
        }
    }

    @Test
    void seRechazanNombresDuplicados() throws Exception {
        try (ClientePrueba ana1 = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana")) {
            ana1.leerLineaQueContenga("Bienvenido");

            try (ClientePrueba ana2 = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana")) {
                String error = ana2.leerLineaQueContenga("ERROR");

                assertNotNull(error);
                assertTrue(error.contains("ya está en uso"));

                // El servidor debe cerrar la conexión rechazada.
                assertTimeoutPreemptively(Duration.ofSeconds(2), () -> {
                    String fin = ana2.leerLinea();
                    assertNull(fin);
                });
            }
        }
    }

    @Test
    void comandoUsuariosDevuelveLosUsuariosConectados() throws Exception {
        try (ClientePrueba ana = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana");
             ClientePrueba luis = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "luis")) {

            ana.leerLineaQueContenga("Bienvenido");
            luis.leerLineaQueContenga("Bienvenido");
            ana.leerLineaQueContenga("luis se ha unido");

            ana.enviar("/usuarios");
            String respuesta = ana.leerLineaQueContenga("Usuarios conectados");

            assertTrue(respuesta.contains("ana"));
            assertTrue(respuesta.contains("luis"));
        }
    }

    @Test
    void salirDesconectaAlClienteYAvisaAlResto() throws Exception {
        try (ClientePrueba ana = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana");
             ClientePrueba luis = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "luis")) {

            ana.leerLineaQueContenga("Bienvenido");
            luis.leerLineaQueContenga("Bienvenido");
            ana.leerLineaQueContenga("luis se ha unido");

            luis.enviar("/salir");

            String aviso = ana.leerLineaQueContenga("luis ha salido del chat");
            assertNotNull(aviso);

            // La conexión de Luis debe cerrarse.
            assertTimeoutPreemptively(Duration.ofSeconds(2), () -> {
                String cierre = luis.leerLineaQueContenga("Hasta pronto", 2000);
                assertNotNull(cierre);
            });
        }
    }

    @Test
    void elServidorSigueFuncionandoDespuesDeDesconectarUnCliente() throws Exception {
        try (ClientePrueba ana = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana")) {
            ana.leerLineaQueContenga("Bienvenido");

            try (ClientePrueba luis = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "luis")) {
                luis.leerLineaQueContenga("Bienvenido");
                ana.leerLineaQueContenga("luis se ha unido");
                luis.enviar("/salir");
                ana.leerLineaQueContenga("luis ha salido");
            }

            // Tras la salida de Luis, Ana sigue conectada y un nuevo cliente puede entrar.
            try (ClientePrueba marta = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "marta")) {
                marta.leerLineaQueContenga("Bienvenido");
                ana.leerLineaQueContenga("marta se ha unido");

                marta.enviar("Hola, sigo aquí");
                String recibido = ana.leerLineaQueContenga("Hola, sigo aquí");
                assertEquals("marta: Hola, sigo aquí", recibido);
            }
        }
    }

    @Test
    void seRechazanMensajesDemasiadoLargos() throws Exception {
        try (ClientePrueba ana = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana");
             ClientePrueba luis = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "luis")) {

            ana.leerLineaQueContenga("Bienvenido");
            luis.leerLineaQueContenga("Bienvenido");
            ana.leerLineaQueContenga("luis se ha unido");

            ana.enviar("x".repeat(501));
            String error = ana.leerLineaQueContenga("supera los 500 caracteres");
            assertNotNull(error);

            assertFalse(luis.recibeMensajeEnTiempo("xxx", 500));
        }
    }

    @Test
    void seRechazanNombresInvalidos() throws Exception {
        try (ClientePrueba sinNombre = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "")) {
            String error = sinNombre.leerLineaQueContenga("El nombre no puede estar vacío");
            assertNotNull(error);
        }

        try (ClientePrueba conEspacios = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana luis")) {
            String error = conEspacios.leerLineaQueContenga("no puede contener espacios");
            assertNotNull(error);
        }
    }

    @Test
    void seGestionanMensajesUtf8() throws Exception {
        try (ClientePrueba ana = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "ana");
             ClientePrueba luis = new ClientePrueba(ServidorChat.HOST, servidor.getPuerto(), "luis")) {

            ana.leerLineaQueContenga("Bienvenido");
            luis.leerLineaQueContenga("Bienvenido");
            ana.leerLineaQueContenga("luis se ha unido");

            String mensaje = "Hola ¿qué tal? Me gustan los ñandús y la programación 😊";
            ana.enviar(mensaje);

            String recibido = luis.leerLineaQueContenga("ñandús");
            assertEquals("ana: " + mensaje, recibido);
        }
    }

    /**
     * Espera a que el servidor haya abierto el puerto.
     */
    private void esperarServidorListo() throws InterruptedException {
        long limite = System.currentTimeMillis() + 3000;
        while (System.currentTimeMillis() < limite) {
            // enMarcha se publica después de enlazar el ServerSocket.
            if (servidor.estaEnMarcha() && servidor.getPuerto() > 0) {
                return;
            }
            Thread.sleep(20);
        }
        fail("El servidor no arrancó a tiempo");
    }

    /**
     * Cliente de prueba real basado en sockets.
     * Se usa solo en tests para no depender de System.in/System.out.
     */
    private static class ClientePrueba implements AutoCloseable {

        private final Socket socket;
        private final BufferedReader entrada;
        private final BufferedWriter salida;

        ClientePrueba(String host, int puerto, String nombre) throws IOException {
            this.socket = new Socket(host, puerto);
            this.socket.setSoTimeout(3000);
            this.entrada = new BufferedReader(
                    new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
            this.salida = new BufferedWriter(
                    new OutputStreamWriter(socket.getOutputStream(), StandardCharsets.UTF_8));
            enviar(nombre);
        }

        void enviar(String mensaje) throws IOException {
            salida.write(mensaje);
            salida.newLine();
            salida.flush();
        }

        String leerLinea() throws IOException {
            return entrada.readLine();
        }

        String leerLineaQueContenga(String textoEsperado) throws IOException {
            return leerLineaQueContenga(textoEsperado, 3000);
        }

        String leerLineaQueContenga(String textoEsperado, int timeoutMs) throws IOException {
            int timeoutAnterior = socket.getSoTimeout();
            long limite = System.currentTimeMillis() + timeoutMs;
            List<String> leidas = new ArrayList<>();

            try {
                socket.setSoTimeout(Math.max(200, timeoutMs));
                while (System.currentTimeMillis() < limite) {
                    try {
                        String linea = entrada.readLine();
                        if (linea == null) {
                            fail("La conexión se cerró antes de encontrar '" + textoEsperado
                                    + "'. Líneas leídas: " + leidas);
                        }
                        leidas.add(linea);
                        if (linea.contains(textoEsperado)) {
                            return linea;
                        }
                    } catch (SocketTimeoutException e) {
                        // Seguimos intentando hasta agotar el tiempo total.
                    }
                }
            } finally {
                socket.setSoTimeout(timeoutAnterior);
            }

            fail("No se encontró '" + textoEsperado + "'. Líneas leídas: " + leidas);
            return null; // Inalcanzable, pero necesario para compilar.
        }

        /**
         * Comprueba si llega un mensaje que contenga el texto dentro del tiempo indicado.
         * Devuelve false si se agota el tiempo sin encontrarlo.
         */
        boolean recibeMensajeEnTiempo(String textoEsperado, int timeoutMs) throws IOException {
            int timeoutAnterior = socket.getSoTimeout();
            long limite = System.currentTimeMillis() + timeoutMs;

            try {
                socket.setSoTimeout(Math.max(200, timeoutMs));
                while (System.currentTimeMillis() < limite) {
                    try {
                        String linea = entrada.readLine();
                        if (linea == null) {
                            return false;
                        }
                        if (linea.contains(textoEsperado)) {
                            return true;
                        }
                    } catch (SocketTimeoutException e) {
                        // Seguimos esperando hasta agotar el tiempo.
                    }
                }
            } finally {
                socket.setSoTimeout(timeoutAnterior);
            }

            return false;
        }

        @Override
        public void close() throws IOException {
            try {
                socket.close();
            } catch (IOException e) {
                // Ignoramos errores al cerrar en tests.
            }
        }
    }
}
