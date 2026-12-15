package com.uditflix.api.contenidos;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.LocalDateTime;
import java.util.List;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

/**
 * Pruebas de la capa web con el servicio simulado, sin MySQL y sin red.
 */
@WebMvcTest(controllers = ContenidoController.class)
class ContenidoControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ContenidoService contenidoService;

    @Test
    void catalogoDevuelve200YLaLista() throws Exception {
        when(contenidoService.listar(null, null, null)).thenReturn(List.of(respuesta("vid-0001")));

        mockMvc.perform(get("/api/contenidos"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].idContenido").value("vid-0001"))
                .andExpect(jsonPath("$[0].titulo").value("El faro de cristal"))
                .andExpect(jsonPath("$[0].tipo").value("VIDEO"))
                .andExpect(jsonPath("$[0].caratula").value("vid-0001.jpg"));
    }

    @Test
    void catalogoSinResultadosDevuelve200YListaVacia() throws Exception {
        when(contenidoService.listar(null, null, null)).thenReturn(List.of());

        mockMvc.perform(get("/api/contenidos"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$").isArray())
                .andExpect(jsonPath("$").isEmpty());
    }

    @Test
    void detalleExistenteDevuelve200ConTodosLosCampos() throws Exception {
        when(contenidoService.obtener("vid-0001")).thenReturn(respuesta("vid-0001"));

        mockMvc.perform(get("/api/contenidos/vid-0001"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.idContenido").value("vid-0001"))
                .andExpect(jsonPath("$.titulo").value("El faro de cristal"))
                .andExpect(jsonPath("$.descripcion").value("Descripción ficticia."))
                .andExpect(jsonPath("$.tipo").value("VIDEO"))
                .andExpect(jsonPath("$.genero").value("Aventura"))
                .andExpect(jsonPath("$.anio").value(2021))
                .andExpect(jsonPath("$.caratula").value("vid-0001.jpg"));
    }

    @Test
    void detalleInexistenteDevuelve404ConError() throws Exception {
        when(contenidoService.obtener("no-existe"))
                .thenThrow(new ContenidoNoEncontradoException("no-existe"));

        mockMvc.perform(get("/api/contenidos/no-existe"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.estado").value(404))
                .andExpect(jsonPath("$.error").value("No encontrado"))
                .andExpect(jsonPath("$.mensaje").value("No existe ningún contenido con id 'no-existe'."));
    }

    @Test
    void tipoNoValidoDevuelve400ConError() throws Exception {
        when(contenidoService.listar(any(), any(), any()))
                .thenThrow(new ParametroNoValidoException("El tipo 'SERIE' no es válido."));

        mockMvc.perform(get("/api/contenidos").param("tipo", "SERIE"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.estado").value(400))
                .andExpect(jsonPath("$.error").value("Petición no válida"))
                .andExpect(jsonPath("$.mensaje").value("El tipo 'SERIE' no es válido."));
    }

    private ContenidoRespuesta respuesta(String id) {
        return new ContenidoRespuesta(id, "El faro de cristal", "Descripción ficticia.",
                "VIDEO", "Aventura", 2021, id + ".jpg", LocalDateTime.of(2026, 1, 1, 10, 0));
    }
}
