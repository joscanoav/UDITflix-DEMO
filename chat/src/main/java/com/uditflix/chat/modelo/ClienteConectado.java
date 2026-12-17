package com.uditflix.chat.modelo;

import java.io.BufferedWriter;
import java.io.IOException;
import java.net.Socket;

/**
 * Representa a un cliente conectado al chat.
 * Guarda su nombre, su socket y el canal de salida para enviarle mensajes.
 */
public class ClienteConectado {

    private final String nombre;
    private final Socket socket;
    private final BufferedWriter salida;

    public ClienteConectado(String nombre, Socket socket, BufferedWriter salida) {
        this.nombre = nombre;
        this.socket = socket;
        this.salida = salida;
    }

    public String getNombre() {
        return nombre;
    }

    public Socket getSocket() {
        return socket;
    }

    /**
     * Envía un mensaje al cliente.
     * El método es synchronized para evitar que dos hilos escriban a la vez
     * sobre el mismo canal de salida.
     */
    public synchronized void enviar(String mensaje) throws IOException {
        salida.write(mensaje);
        salida.newLine();
        salida.flush();
    }

    /**
     * Cierra la conexión del cliente.
     */
    public synchronized void cerrar() {
        try {
            socket.close();
        } catch (IOException e) {
            // Si ya estaba cerrado, no hay nada que hacer.
        }
    }
}
