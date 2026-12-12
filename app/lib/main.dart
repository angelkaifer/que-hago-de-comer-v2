import 'package:datos/datos.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'arranque.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = BaseDatos(driftDatabase(name: 'que_hago_de_comer'));
  final dependencias = await prepararArranque(db);
  runApp(ProviderScope(overrides: dependencias, child: const App()));
}
