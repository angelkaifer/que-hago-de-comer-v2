import 'package:datos/src/semilla/guiones.dart';
import 'package:datos/src/semilla/pasos_ampliados.dart';
import 'package:datos/src/semilla/recetas.dart';
import 'package:datos/src/semilla/semilla.dart';
import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

void main() {
  test('403 recetas: ninguna con 3-4 pasos tras ampliar', () {
    expect(recetasSemilla.length, 403);
    final histograma = <int, int>{};
    for (final s in recetasSemilla) {
      final receta = recetaDeSemilla(s, const []);
      histograma[receta.pasos.length] =
          (histograma[receta.pasos.length] ?? 0) + 1;
      expect(
        receta.pasos.length,
        greaterThanOrEqualTo(6),
        reason: '${s.titulo}: ${receta.pasos.length} pasos',
      );
      // Preparación primero, con ingredientes de la propia receta.
      expect(
        receta.pasos.first,
        startsWith('Prepara y deja a mano'),
        reason: s.titulo,
      );
      // Último paso: finalización con aspecto, punto y presentación.
      expect(
        receta.pasos.last,
        startsWith('Comprueba el punto'),
        reason: s.titulo,
      );
      expect(receta.pasos.last, contains('Sirve'), reason: s.titulo);
    }
    // Antes: 337 de 403 con 4 pasos o menos. Después: ninguna.
    expect(histograma.keys.where((n) => n <= 4), isEmpty);
  });

  test('la ampliación separa acciones sin inventar ingredientes', () {
    final pasos = ampliarPasosTexto(
      titulo: 'Conejo al ajillo',
      grupo: 'carne',
      ingredientes: const ['1 conejo', 'Ajos', 'Vino blanco', 'Sal'],
      pasos: const [
        'Añade el vino y el romero, raspa el fondo, tapa y guisa '
            'durante 25 minutos.',
      ],
    );
    expect(pasos, contains('Añade el vino y el romero.'));
    expect(pasos, contains('Raspa el fondo.'));
    expect(pasos, contains('Tapa y guisa durante 25 minutos.'));
    expect(pasos.any((p) => p.contains('deja reposar')), isTrue);
  });

  test('poner al día amplía la sembrada y respeta la editada', () {
    final s = recetasSemilla.firstWhere(
      (r) => guionesSemilla[r.titulo] == null,
    );
    final nueva = recetaDeSemilla(s, const []);
    final sembradaAntes = nueva.copiar(pasos: s.pasos, sinGuion: true);
    final puesta = ponerAlDia(sembradaAntes, nueva, corta: s);
    expect(puesta.pasos.length, nueva.pasos.length);

    final editada = nueva.copiar(
      pasos: ['Mi paso cambiado a mano.', ...s.pasos.skip(1)],
      sinGuion: true,
    );
    final respetada = ponerAlDia(editada, nueva, corta: s);
    expect(respetada.pasos.first, 'Mi paso cambiado a mano.');
  });

  test('el guion conserva temporizadores al separar acciones', () {
    for (final s in recetasSemilla) {
      final guionOriginal = guionesSemilla[s.titulo]?.aGuion();
      if (guionOriginal == null) continue;
      final receta = recetaDeSemilla(s, const []);
      final minutosAntes = guionOriginal.pasos
          .where((p) => p.minutos != null)
          .length;
      final minutosDespues = receta.guion!.pasos
          .where((p) => p.minutos != null)
          .length;
      expect(minutosDespues, minutosAntes, reason: s.titulo);
    }
  });

  test('versión de semilla subida para poner al día las bases', () {
    expect(versionSemilla, greaterThanOrEqualTo(11));
    expect(GrupoPlato.values, isNotEmpty);
  });
}
