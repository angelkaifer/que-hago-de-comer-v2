/// Persistencia SQLite de ¿Qué hago de comer?.
///
/// Implementa los puertos del núcleo con drift. El ejecutor (fichero o memoria)
/// llega desde fuera, así el paquete no depende de Flutter.
library;

export 'src/base_datos.dart' show BaseDatos;
export 'src/copia.dart';
export 'src/repositorios.dart';
export 'src/semilla/semilla.dart' show sembrar, versionSemilla;
