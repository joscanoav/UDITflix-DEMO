package com.uditflix.api.contenidos;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

/**
 * Pruebas unitarias del servicio, sin Spring, sin MySQL y sin red.
 */
@ExtendWith(MockitoExtension.class)
class ContenidoServiceTest {

    @Mock
    private ContenidoRepository contenidoRepository;

    @InjectMocks
    private ContenidoService contenidoService;

    @Test
    void listarSinFiltrosDevuelveElCatalogo() {
        when(contenidoRepository.buscar(null, null, null)).thenReturn(List.of(
                contenido("vid-0001", "El faro de cristal", "VIDEO", "Aventura"),
                contenido("com-0001", "Capitán Brújula y el mapa mudo", "COMIC", "Aventura")));

        List<ContenidoRespuesta> resultado = contenidoService.listar(null, null, null);

        assertThat(resultado).hasSize(2);
        assertThat(resultado.get(0).idContenido()).isEqualTo("vid-0001");
        assertThat(resultado.get(0).titulo()).isEqualTo("El faro de cristal");
        assertThat(resultado.get(1).tipo()).isEqualTo("COMIC");
        verify(contenidoRepository).buscar(null, null, null);
    }

    @Test
    void filtrarTipoEnMinusculasSeNormalizaAMayusculas() {
        when(contenidoRepository.buscar("VIDEO", null, null))
                .thenReturn(List.of(contenido("vid-0001", "El faro de cristal", "VIDEO", "Aventura")));

        List<ContenidoRespuesta> resultado = contenidoService.listar("video", null, null);

        assertThat(resultado).hasSize(1);
        assertThat(resultado.get(0).tipo()).isEqualTo("VIDEO");
        verify(contenidoRepository).buscar("VIDEO", null, null);
    }

    @Test
    void tipoNoValidoLanzaExcepcion() {
        assertThatThrownBy(() -> contenidoService.listar("SERIE", null, null))
                .isInstanceOf(ParametroNoValidoException.class)
                .hasMessageContaining("SERIE");
        verifyNoInteractions(contenidoRepository);
    }

    @Test
    void obtenerExistenteDevuelveTodosLosCampos() {
        when(contenidoRepository.findByIdContenido("vid-0001"))
                .thenReturn(Optional.of(contenido("vid-0001", "El faro de cristal", "VIDEO", "Aventura")));

        ContenidoRespuesta resultado = contenidoService.obtener("vid-0001");

        assertThat(resultado.idContenido()).isEqualTo("vid-0001");
        assertThat(resultado.titulo()).isEqualTo("El faro de cristal");
        assertThat(resultado.descripcion()).isEqualTo("Descripción ficticia.");
        assertThat(resultado.tipo()).isEqualTo("VIDEO");
        assertThat(resultado.genero()).isEqualTo("Aventura");
        assertThat(resultado.anio()).isEqualTo(2021);
        assertThat(resultado.caratula()).isEqualTo("vid-0001.jpg");
        assertThat(resultado.fechaAlta()).isEqualTo(LocalDateTime.of(2026, 1, 1, 10, 0));
        verify(contenidoRepository).findByIdContenido("vid-0001");
    }

    @Test
    void obtenerInexistenteLanzaExcepcion() {
        when(contenidoRepository.findByIdContenido("no-existe")).thenReturn(Optional.empty());

        assertThatThrownBy(() -> contenidoService.obtener("no-existe"))
                .isInstanceOf(ContenidoNoEncontradoException.class)
                .hasMessageContaining("no-existe");
        verify(contenidoRepository).findByIdContenido("no-existe");
    }

    private Contenido contenido(String id, String titulo, String tipo, String genero) {
        return new Contenido(id, titulo, "Descripción ficticia.", tipo, genero, 2021,
                id + ".jpg", LocalDateTime.of(2026, 1, 1, 10, 0));
    }
}
