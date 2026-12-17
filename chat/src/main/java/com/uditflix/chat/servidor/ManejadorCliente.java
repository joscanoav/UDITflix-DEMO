package com.uditflix.chat.servidor;

import com.uditflix.chat.modelo.ClienteConectado;
import com.uditflix.chat.modelo.RegistroClientes;

import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.net.Socket;
import java.nio.charset.StandardCharsets;

/**
 * Atiende a un cliente concreto.
 * Se ejecuta en un hilo independiente creado por el servidor.
 */
public class ManejadorCliente implements Runnable {

    private static final int MAX_NOMBRE = 20;
    private static final int MAX_MENSAJE = 500;

    private final Socket socket;
    private final RegistroClientes registro;
    private final String nombreHilo;

    public ManejadorCliente(Socket socket, RegistroClientes registro, String nombreHilo) {
        this.socket = socket;
        this.registro = registro;
        this.nombreHilo = nombreHilo;
    }

    @Override
    public void run() {
        ClienteConectado cliente = null;

        try (
                Socket socketCliente = this.socket;
                BufferedReader entrada = new BufferedReader(
                        new InputStreamReader(socketCliente.getInputStream(), StandardCharsets.UTF_8));
                BufferedWriter salida = new BufferedWriter(
                        new OutputStreamWriter(socketCliente.getOutputStream(), StandardCharsets.UTF_8))
        ) {
            // La primera línea que envía el cliente es su nombre.
            String nombreRecibido = entrada.readLine();
            String errorNombre = validarNombre(nombreRecibido);
            if (errorNombre != null) {
                enviarLinea(salida, "* ERROR: " + errorNombre);
                System.out.println("[" + nombreHilo + "] Conexión rechazada: " + errorNombre);
                return;
            }

            String nombre = nombreRecibido.trim();
            cliente = new ClienteConectado(nombre, socketCliente, salida);

            // El registro comprueba la unicidad de forma atómica.
            if (!registro.registrar(cliente)) {
                enviarLinea(salida, "* ERROR: El nombre '" + nombre + "' ya está en uso.");
                System.out.println("[" + nombreHilo + "] Nombre duplicado rechazado: " + nombre);
                cliente = null;
                return;
            }

            System.out.println("[" + nombreHilo + "] Usuario registrado: " + nombre);
            cliente.enviar("* Bienvenido al chat, " + nombre + ".");
            cliente.enviar("* Comandos disponibles: /usuarios, /salir");
            registro.difundir("* " + nombre + " se ha unido al chat.", nombre);

            // Bucle principal: escucha mensajes hasta que el cliente salga o se desconecte.
            String linea;
            while ((linea = entrada.readLine()) != null) {
                // Se valida la línea recibida; no se recorta para no alterar el mensaje.
                if (linea.isBlank()) {
                    continue;
                }

                if (linea.length() > MAX_MENSAJE) {
                    cliente.enviar("* ERROR: El mensaje supera los " + MAX_MENSAJE + " caracteres.");
                    continue;
                }

                String mensaje = linea;

                if (mensaje.equalsIgnoreCase("/salir")) {
                    cliente.enviar("* Hasta pronto, " + nombre + ".");
                    System.out.println("[" + nombreHilo + "] " + nombre + " ha solicitado salir.");
                    break;
                }

                if (mensaje.equalsIgnoreCase("/usuarios")) {
                    cliente.enviar("* Usuarios conectados: " + String.join(", ", registro.listarUsuarios()));
                    continue;
                }

                // Mensaje normal: se difunde al resto de clientes.
                System.out.println("[" + nombreHilo + "] Mensaje de " + nombre + ": " + mensaje);
                registro.difundir(nombre + ": " + mensaje, nombre);
            }

        } catch (IOException e) {
            System.out.println("[" + nombreHilo + "] Conexión interrumpida: " + e.getMessage());
        } finally {
            if (cliente != null) {
                // remove(nombre, cliente) evita borrar una conexión distinta con el mismo nombre.
                registro.eliminar(cliente);
                registro.difundir("* " + cliente.getNombre() + " ha salido del chat.", cliente.getNombre());
                cliente.cerrar();
                System.out.println("[" + nombreHilo + "] Usuario desconectado: " + cliente.getNombre());
            } else {
                System.out.println("[" + nombreHilo + "] Hilo finalizado sin usuario registrado.");
            }
        }
    }

    /**
     * Valida el nombre de usuario según el protocolo del chat.
     */
    private String validarNombre(String nombre) {
        if (nombre == null) {
            return "No se recibió nombre de usuario.";
        }

        String limpio = nombre.trim();
        if (limpio.isEmpty()) {
            return "El nombre no puede estar vacío.";
        }
        if (limpio.length() > MAX_NOMBRE) {
            return "El nombre debe tener entre 1 y " + MAX_NOMBRE + " caracteres.";
        }
        if (contieneEspacios(limpio)) {
            return "El nombre no puede contener espacios.";
        }

        return null;
    }

    private boolean contieneEspacios(String texto) {
        for (int i = 0; i < texto.length(); i++) {
            if (Character.isWhitespace(texto.charAt(i))) {
                return true;
            }
        }
        return false;
    }

    private void enviarLinea(BufferedWriter salida, String mensaje) throws IOException {
        salida.write(mensaje);
        salida.newLine();
        salida.flush();
    }
}
