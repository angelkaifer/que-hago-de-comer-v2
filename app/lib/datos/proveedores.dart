import 'package:datos/datos.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/variedad.dart';
import '../comun/reloj.dart';
import '../importar/cliente_web_http.dart';
import '../importar/traductor_mlkit.dart';

/// Base de datos abierta; se inyecta en `main` (y en las pruebas).
final baseDatosProvider = Provider<BaseDatos>(
  (ref) => throw UnimplementedError('La base de datos se inyecta al arrancar.'),
);

/// Comensales.
final repositorioComensalesProvider = Provider<RepositorioComensalesSql>(
  (ref) => RepositorioComensalesSql(ref.watch(baseDatosProvider)),
);

/// Recetas e ingredientes base.
final repositorioRecetasProvider = Provider<RepositorioRecetasSql>(
  (ref) => RepositorioRecetasSql(ref.watch(baseDatosProvider)),
);

/// Gustos.
final repositorioGustosProvider = Provider<RepositorioGustosSql>(
  (ref) => RepositorioGustosSql(ref.watch(baseDatosProvider)),
);

/// Historial y días especiales.
final repositorioComidasProvider = Provider<RepositorioComidasSql>(
  (ref) => RepositorioComidasSql(ref.watch(baseDatosProvider)),
);

/// Ajustes clave-valor.
final repositorioAjustesProvider = Provider<RepositorioAjustesSql>(
  (ref) => RepositorioAjustesSql(ref.watch(baseDatosProvider)),
);

/// Restos y respuestas a «¿ha sobrado?».
final repositorioRestosProvider = Provider<RepositorioRestosSql>(
  (ref) => RepositorioRestosSql(ref.watch(baseDatosProvider)),
);

/// Gasto, tickets y lista de la compra.
final repositorioComprasProvider = Provider<RepositorioComprasSql>(
  (ref) => RepositorioComprasSql(ref.watch(baseDatosProvider)),
);

/// Señales de gusto y propuestas enseñadas.
final repositorioSenalesProvider = Provider<RepositorioSenalesSql>(
  (ref) => RepositorioSenalesSql(ref.watch(baseDatosProvider)),
);

/// Caso de uso: anotar gestos sueltos («Hoy no», cocinada).
final anotarGestoProvider = Provider<AnotarGesto>(
  (ref) => AnotarGesto(ref.watch(repositorioSenalesProvider)),
);

/// Caso de uso: pedir propuestas.
final pedirPropuestasProvider = Provider<PedirPropuestas>(
  (ref) => PedirPropuestas(
    reloj: ref.watch(relojProvider),
    comensales: ref.watch(repositorioComensalesProvider),
    recetas: ref.watch(repositorioRecetasProvider),
    gustos: ref.watch(repositorioGustosProvider),
    comidas: ref.watch(repositorioComidasProvider),
    senales: ref.watch(repositorioSenalesProvider),
    despensa: ref.watch(repositorioDespensaProvider),
    restos: ref.watch(repositorioRestosProvider),
    pesos: ref.watch(pesosProvider),
  ),
);

/// Caso de uso: apuntar la comida elegida.
final registrarComidaProvider = Provider<RegistrarComida>(
  (ref) => RegistrarComida(
    comensales: ref.watch(repositorioComensalesProvider),
    recetas: ref.watch(repositorioRecetasProvider),
    comidas: ref.watch(repositorioComidasProvider),
    senales: ref.watch(repositorioSenalesProvider),
  ),
);

/// Caso de uso: guardar una receta enlazando sus ingredientes.
final guardarRecetaProvider = Provider<GuardarReceta>(
  (ref) => GuardarReceta(ref.watch(repositorioRecetasProvider)),
);

/// Caso de uso: guardar un comensal.
final guardarComensalProvider = Provider<GuardarComensal>(
  (ref) => GuardarComensal(ref.watch(repositorioComensalesProvider)),
);

/// Caso de uso: valorar recetas e ingredientes.
final valorarProvider = Provider<Valorar>(
  (ref) => Valorar(ref.watch(repositorioGustosProvider)),
);

/// Caso de uso: deshacer el último apunte de un hueco.
final deshacerComidaProvider = Provider<DeshacerComida>(
  (ref) => DeshacerComida(ref.watch(repositorioComidasProvider)),
);

/// Descarga de páginas web para importar recetas.
final clienteWebProvider = Provider<ClienteWeb>((ref) => ClienteWebHttp());

/// Caso de uso: importar una receta desde un enlace.
final importarRecetaProvider = Provider<ImportarReceta>(
  (ref) => ImportarReceta(
    web: ref.watch(clienteWebProvider),
    recetas: ref.watch(repositorioRecetasProvider),
  ),
);

/// Lector de recetas en documentos (PDF, fotos, texto, webs sin schema.org).
final leerDocumentoProvider = Provider<LeerDocumento>(
  (ref) => LeerDocumento(
    ref.watch(repositorioRecetasProvider),
    traductor: ref.watch(traductorProvider),
  ),
);

/// Traductor de frases del móvil (ML Kit), o null si no hay.
final traductorProvider = Provider<Traductor?>(
  (ref) => traductorDePlataforma(),
);

/// Copia, restauración y borrado de todos los datos.
final copiaDatosProvider = Provider<CopiaDatos>(
  (ref) => CopiaDatos(ref.watch(baseDatosProvider)),
);

/// Despensa: lo que probablemente hay en casa.
final repositorioDespensaProvider = Provider<RepositorioDespensaSql>(
  (ref) => RepositorioDespensaSql(ref.watch(baseDatosProvider)),
);

/// Caso de uso: saber qué hay en casa sin escanearla.
final gestionarDespensaProvider = Provider<GestionarDespensa>(
  (ref) => GestionarDespensa(
    despensa: ref.watch(repositorioDespensaProvider),
    recetas: ref.watch(repositorioRecetasProvider),
  ),
);
