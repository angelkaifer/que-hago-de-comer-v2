import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/app_localizations.dart';

/// Prefijo de las fotos que vienen con la app (recetario inicial).
const prefijoAsset = 'asset:';

/// Tamaño máximo de una foto descargada o copiada.
const bytesMaximosFoto = 4 * 1024 * 1024;

/// Guarda y localiza las fotos de las recetas.
///
/// Una receta guarda solo una referencia: `asset:<ruta>` para las fotos del
/// recetario inicial o `fotos/<nombre>` para las del usuario, relativa a la
/// carpeta de documentos de la app (que entra en la copia del sistema).
abstract interface class AlmacenFotos {
  /// Guarda como foto propia una imagen de la importación.
  ///
  /// Args:
  ///   fuente: URL `http(s)` o ruta de un fichero local.
  ///
  /// Returns:
  ///   La referencia guardada, o null si no se pudo obtener una imagen
  ///   válida (en ese caso la receta se queda sin foto).
  Future<String?> importar(String fuente);

  /// Guarda bytes de imagen como foto propia.
  ///
  /// Args:
  ///   bytes: contenido de la imagen.
  ///   extension: extensión sin punto (`jpg`, `png`…).
  ///
  /// Returns:
  ///   La referencia guardada.
  Future<String> guardar(Uint8List bytes, String extension);

  /// Borra las fotos propias que ya no usa ninguna receta.
  ///
  /// Una foto puede estar compartida entre una receta y sus versiones, así
  /// que no se borra al cambiarla: se recoge aquí, al arrancar.
  ///
  /// Args:
  ///   usadas: referencias que aparecen en alguna receta (archivadas
  ///     incluidas).
  ///
  /// Returns:
  ///   Cuántas se han borrado.
  Future<int> limpiar(Set<String> usadas);

  /// Imagen para mostrar una foto.
  ///
  /// Args:
  ///   foto: referencia guardada en la receta.
  ///
  /// Returns:
  ///   El proveedor de imagen.
  ImageProvider imagen(String foto);

  /// Todas las fotos propias, para la copia de seguridad.
  ///
  /// Returns:
  ///   Referencia → contenido en base64.
  Future<Map<String, String>> exportar();

  /// Restaura las fotos de una copia de seguridad.
  ///
  /// Args:
  ///   fotos: referencia → contenido en base64.
  Future<void> restaurar(Map<String, String> fotos);
}

/// Extensión de imagen a partir de los primeros bytes, o null si no es una
/// imagen admitida (JPEG, PNG, WebP o GIF).
///
/// Args:
///   bytes: contenido del fichero.
///
/// Returns:
///   `jpg`, `png`, `webp`, `gif` o null.
String? extensionDeImagen(List<int> bytes) {
  bool empieza(List<int> firma, [int desde = 0]) =>
      bytes.length >= desde + firma.length &&
      [for (var i = 0; i < firma.length; i++) bytes[desde + i] == firma[i]]
          .every((b) => b);
  if (empieza([0xFF, 0xD8, 0xFF])) return 'jpg';
  if (empieza([0x89, 0x50, 0x4E, 0x47])) return 'png';
  if (empieza([0x47, 0x49, 0x46, 0x38])) return 'gif';
  if (empieza([0x52, 0x49, 0x46, 0x46]) &&
      empieza([0x57, 0x45, 0x42, 0x50], 8)) {
    return 'webp';
  }
  return null;
}

/// Fotos en la carpeta de documentos de la app.
class AlmacenFotosLocal implements AlmacenFotos {
  /// Crea el almacén.
  ///
  /// Args:
  ///   carpeta: carpeta de documentos; por defecto, la de la app.
  ///   cliente: cliente HTTP para descargar fotos de recetas web.
  AlmacenFotosLocal({
    Future<Directory> Function()? carpeta,
    http.Client? cliente,
  }) : _carpeta = carpeta ?? getApplicationDocumentsDirectory,
       _cliente = cliente ?? http.Client();

  final Future<Directory> Function() _carpeta;
  final http.Client _cliente;
  String? _base;
  final _azar = Random.secure();

  /// Resuelve la carpeta para poder mostrar fotos sin esperas.
  ///
  /// Returns:
  ///   El propio almacén, listo.
  Future<AlmacenFotosLocal> preparar() async {
    await _raiz();
    return this;
  }

  Future<String> _raiz() async => _base ??= (await _carpeta()).path;

  Future<File> _fichero(String foto) async => File('${await _raiz()}/$foto');

  String _nombre(String extension) {
    final aleatorio = [
      for (var i = 0; i < 8; i++) _azar.nextInt(256).toRadixString(16),
    ].join();
    return 'fotos/${DateTime.now().microsecondsSinceEpoch}-$aleatorio.$extension';
  }

  @override
  Future<String?> importar(String fuente) async {
    try {
      final Uint8List bytes;
      if (fuente.startsWith('http://') || fuente.startsWith('https://')) {
        final respuesta = await _cliente
            .get(Uri.parse(fuente))
            .timeout(const Duration(seconds: 15));
        if (respuesta.statusCode != 200) return null;
        bytes = respuesta.bodyBytes;
      } else {
        final fichero = File(fuente);
        if (!fichero.existsSync()) return null;
        bytes = await fichero.readAsBytes();
      }
      final extension = extensionDeImagen(bytes);
      if (extension == null || bytes.length > bytesMaximosFoto) return null;
      return await guardar(bytes, extension);
    } on Exception {
      // Sin red, URL rota o fichero ilegible: la receta se queda sin foto.
      return null;
    }
  }

  @override
  Future<String> guardar(Uint8List bytes, String extension) async {
    final foto = _nombre(extension);
    final fichero = await _fichero(foto);
    await fichero.parent.create(recursive: true);
    await fichero.writeAsBytes(bytes, flush: true);
    return foto;
  }

  @override
  Future<int> limpiar(Set<String> usadas) async {
    final carpeta = Directory('${await _raiz()}/fotos');
    if (!carpeta.existsSync()) return 0;
    var borradas = 0;
    for (final f in carpeta.listSync().whereType<File>()) {
      if (!usadas.contains('fotos/${f.uri.pathSegments.last}')) {
        await f.delete();
        borradas++;
      }
    }
    return borradas;
  }

  @override
  ImageProvider imagen(String foto) {
    if (foto.startsWith(prefijoAsset)) {
      return AssetImage(foto.substring(prefijoAsset.length));
    }
    return FileImage(File('${_base ?? ''}/$foto'));
  }

  @override
  Future<Map<String, String>> exportar() async {
    final carpeta = Directory('${await _raiz()}/fotos');
    if (!carpeta.existsSync()) return {};
    return {
      for (final f in carpeta.listSync().whereType<File>())
        'fotos/${f.uri.pathSegments.last}': base64Encode(f.readAsBytesSync()),
    };
  }

  @override
  Future<void> restaurar(Map<String, String> fotos) async {
    for (final MapEntry(:key, :value) in fotos.entries) {
      // Solo nombres planos dentro de fotos/: nada de rutas que escapen.
      if (!RegExp(r'^fotos/[\w.-]+$').hasMatch(key) || key.contains('..')) {
        continue;
      }
      final fichero = await _fichero(key);
      await fichero.parent.create(recursive: true);
      await fichero.writeAsBytes(base64Decode(value), flush: true);
    }
  }
}

/// Autor y licencia de una foto del recetario inicial.
class CreditoFoto {
  /// Crea el crédito.
  ///
  /// Args:
  ///   autor: autor de la foto.
  ///   licencia: licencia abreviada («CC BY-SA 4.0»).
  ///   fuente: página de la foto en Wikimedia Commons.
  const CreditoFoto({
    required this.autor,
    required this.licencia,
    required this.fuente,
  });

  /// Autor.
  final String autor;

  /// Licencia.
  final String licencia;

  /// Página de origen.
  final String fuente;
}

/// Créditos de las fotos de serie, por referencia `asset:` de la foto.
///
/// La misma foto puede venir en JPG o recomprimida a WebP: el crédito es
/// el mismo y se conserva en los dos casos.
final creditosFotosProvider = FutureProvider<Map<String, CreditoFoto>>((
  ref,
) async {
  final datos = jsonDecode(
    await rootBundle.loadString('assets/recetas/creditos.json'),
  ) as Map<String, Object?>;
  CreditoFoto? creditoDe(Object? value) => switch (value) {
    {
      'autor': final String autor,
      'licencia': final String licencia,
      'fuente': final String fuente,
    } =>
      CreditoFoto(autor: autor, licencia: licencia, fuente: fuente),
    _ => null,
  };
  return {
    for (final MapEntry(:key, :value) in datos.entries)
      if (creditoDe(value) case final credito?) ...{
        '${prefijoAsset}assets/recetas/$key.jpg': credito,
        '${prefijoAsset}assets/recetas/$key.webp': credito,
      },
  };
});

/// Opacidad del velo oscuro bajo el texto sobre foto, en su punto más
/// claro (donde va el texto). Con foto blanca detrás, el blanco del texto
/// queda por encima de 7:1; el mínimo exigido es 4,5:1.
const opacidadVeloFoto = 0.82;

/// Foto a todo el ancho con degradado inferior para texto blanco encima.
///
/// Sin foto (o si el fichero no está) enseña un fondo sobrio con icono:
/// nunca una foto de otro plato haciendo de esta.
class FotoFondo extends ConsumerWidget {
  /// Crea el fondo.
  ///
  /// Args:
  ///   foto: referencia guardada en la receta, o null.
  ///   alto: alto del fondo.
  const FotoFondo(this.foto, {this.alto = 240, this.velo = true, super.key});

  /// Referencia de la foto.
  final String? foto;

  /// Alto.
  final double alto;

  /// Degradado inferior para texto blanco encima.
  final bool velo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colores = Theme.of(context).colorScheme;
    Widget sinFoto() => Container(
      height: alto,
      width: double.infinity,
      color: colores.surfaceContainerHighest,
      // Icono centrado en horizontal y en el tercio superior, para
      // que el título de abajo no lo tape.
      alignment: const Alignment(0, -0.45),
      child: Icon(
        Icons.restaurant_menu,
        size: 56,
        color: colores.onSurfaceVariant,
      ),
    );
    final foto = this.foto;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        if (foto == null)
          sinFoto()
        else
          Image(
            image: ref.watch(almacenFotosProvider).imagen(foto),
            height: alto,
            width: double.infinity,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => sinFoto(),
          ),
        if (velo)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.35, 0.72, 1],
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.45),
                    Colors.black.withValues(alpha: opacidadVeloFoto),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Almacén de fotos de la app; se resuelve la carpeta al arrancar.
final almacenFotosProvider = Provider<AlmacenFotos>(
  (ref) =>
      throw UnimplementedError('El almacén de fotos se inyecta al arrancar.'),
);

/// Foto de una receta, o nada si no tiene.
class FotoReceta extends ConsumerWidget {
  /// Crea la foto.
  ///
  /// Args:
  ///   foto: referencia guardada en la receta.
  ///   alto: alto de la imagen.
  ///   radio: radio de las esquinas.
  ///   credito: muestra el autor y la licencia de las fotos de serie.
  const FotoReceta(
    this.foto, {
    this.alto = 200,
    this.radio = 16,
    this.credito = false,
    super.key,
  });

  /// Muestra el crédito de la foto.
  final bool credito;

  /// Referencia de la foto.
  final String? foto;

  /// Alto.
  final double alto;

  /// Radio de las esquinas.
  final double radio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foto = this.foto;
    if (foto == null) return const SizedBox.shrink();
    final creditos = credito ? ref.watch(creditosFotosProvider).value : null;
    final autoria = creditos == null ? null : creditos[foto];
    final origen = ref.watch(almacenFotosProvider).imagen(foto);
    final densidad = MediaQuery.devicePixelRatioOf(context);
    final imagen = ClipRRect(
      borderRadius: BorderRadius.circular(radio),
      child: LayoutBuilder(
        builder: (context, limites) {
          // Decodifica a la medida del hueco (con margen para BoxFit.cover)
          // en vez de a la resolución original: las miniaturas del recetario
          // ocupan una fracción de la memoria.
          final ancho = limites.maxWidth.isFinite ? limites.maxWidth : alto;
          final lado = (2 * max(alto, ancho) * densidad).round();
          return Image(
            image: ResizeImage(
              origen,
              width: lado,
              height: lado,
              policy: ResizeImagePolicy.fit,
            ),
            height: alto,
            width: double.infinity,
            fit: BoxFit.cover,
            // Decorativa: el nombre de la receta ya la describe.
            excludeFromSemantics: true,
            // Si el fichero ya no está, la receta se ve igual que sin foto.
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          );
        },
      ),
    );
    if (autoria == null) return imagen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        imagen,
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            Textos.of(context).fotoCredito(autoria.autor, autoria.licencia),
            style: Theme.of(context).textTheme.labelSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
