import 'package:meta/meta.dart';

import 'alergeno.dart';
import 'dieta.dart';
import 'error_dominio.dart';
import 'guion.dart';

/// Persona para la que se cocina.
@immutable
class Comensal {
  /// Crea un comensal validando sus datos.
  ///
  /// Args:
  ///   id: identificador (0 si aún no se ha guardado).
  ///   nombre: nombre visible, no vacío.
  ///   alergenos: alergias; filtran siempre.
  ///   dietas: dietas que sigue, como mucho una de cada tipo.
  ///   activo: false si ya no come en casa.
  ///   nivelCocina: cuánto detalle quiere cuando cocina, o null si no
  ///     cocina.
  ///
  /// Throws:
  ///   ErrorDominio: si el nombre está vacío o hay dietas repetidas.
  Comensal({
    required this.id,
    required String nombre,
    Set<Alergeno> alergenos = const {},
    List<Dieta> dietas = const [],
    this.activo = true,
    this.nivelCocina,
  }) : nombre = textoObligatorio(nombre, 'El nombre'),
       alergenos = Set.unmodifiable(alergenos),
       dietas = List.unmodifiable(dietas) {
    exigir(
      dietas.map((d) => d.tipo).toSet().length == dietas.length,
      'Cada dieta solo puede aparecer una vez por comensal.',
    );
  }

  /// Identificador.
  final int id;

  /// Nombre visible.
  final String nombre;

  /// Alergias.
  final Set<Alergeno> alergenos;

  /// Dietas que sigue.
  final List<Dieta> dietas;

  /// Si sigue comiendo en casa.
  final bool activo;

  /// Detalle de las recetas cuando cocina; null si no cocina.
  final NivelCocina? nivelCocina;

  /// Tiene al menos una alergia.
  bool get tieneAlergias => alergenos.isNotEmpty;

  /// Copia con cambios.
  Comensal copiar({
    int? id,
    String? nombre,
    Set<Alergeno>? alergenos,
    List<Dieta>? dietas,
    bool? activo,
    NivelCocina? nivelCocina,
    bool noCocina = false,
  }) => Comensal(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    alergenos: alergenos ?? this.alergenos,
    dietas: dietas ?? this.dietas,
    activo: activo ?? this.activo,
    nivelCocina: noCocina ? null : nivelCocina ?? this.nivelCocina,
  );
}
