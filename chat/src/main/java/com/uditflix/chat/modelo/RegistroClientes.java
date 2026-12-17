package com.uditflix.chat.modelo;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Registro compartido de clientes conectados.
 * Todos los hilos de cliente acceden a este objeto, por eso usa estructuras
 * y operaciones seguras para concurrencia.
 */
public class RegistroClientes {

    // Mapa concurrente: clave = nombre de usuario, valor = cliente conectado.
    private final ConcurrentHashMap<String, ClienteConectado> clientes = new ConcurrentHashMap<>();

    /**
     * Intenta registrar un cliente con un nombre único.
     * La operación es atómica gracias a putIfAbsent.
     *
     * @return true si se registró, false si el nombre ya existía.
     */
    public boolean registrar(ClienteConectado cliente) {
        ClienteConectado anterior = clientes.putIfAbsent(cliente.getNombre(), cliente);
        return anterior == null;
    }

    /**
     * Elimina un cliente del registro solo si sigue siendo el mismo objeto.
     */
    public void eliminar(ClienteConectado cliente) {
        clientes.remove(cliente.getNombre(), cliente);
    }

    /**
     * Devuelve una copia ordenada de los nombres conectados.
     */
    public List<String> listarUsuarios() {
        List<String> usuarios = new ArrayList<>(clientes.keySet());
        Collections.sort(usuarios);
        return usuarios;
    }

    /**
     * Devuelve cuántos clientes hay conectados.
     */
    public int cantidad() {
        return clientes.size();
    }

    /**
     * Envía un mensaje a todos los clientes excepto al emisor.
     * Si un cliente falla al recibir, se elimina del registro y se cierra.
     */
    public void difundir(String mensaje, String nombreEmisor) {
        for (ClienteConectado cliente : clientes.values()) {
            if (cliente.getNombre().equals(nombreEmisor)) {
                continue;
            }

            try {
                cliente.enviar(mensaje);
            } catch (IOException e) {
                // Si no se puede enviar, el cliente ya no sirve: se limpia.
                eliminar(cliente);
                cliente.cerrar();
            }
        }
    }

    /**
     * Envía un mensaje a todos los clientes, incluido el emisor.
     * Útil para mensajes de sistema que deben ver todos.
     */
    public void difundirATodos(String mensaje) {
        for (ClienteConectado cliente : clientes.values()) {
            try {
                cliente.enviar(mensaje);
            } catch (IOException e) {
                eliminar(cliente);
                cliente.cerrar();
            }
        }
    }

    /**
     * Cierra todas las conexiones cuando se detiene el servidor.
     * Así los hilos que esperan mensajes pueden terminar.
     */
    public void cerrarTodo() {
        for (ClienteConectado cliente : clientes.values()) {
            eliminar(cliente);
            cliente.cerrar();
        }
    }
}
