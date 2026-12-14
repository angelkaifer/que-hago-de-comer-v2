import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart' show Receta, RecetaEncontrada;

import 'hoy/apunte.dart';
import 'menu/menu_vistas.dart';
import 'pantallas/ajustes_pantalla.dart';
import 'pantallas/aprendido_pantalla.dart';
import 'pantallas/bienvenida_pantalla.dart';
import 'pantallas/cocina_casa_pantallas.dart';
import 'pantallas/comensal_formulario_pantalla.dart';
import 'pantallas/comensales_pantalla.dart';
import 'pantallas/despensa_pantalla.dart';
import 'pantallas/gasto_pantalla.dart';
import 'pantallas/historial_pantalla.dart';
import 'pantallas/hoy_pantalla.dart';
import 'pantallas/importar_pantalla.dart';
import 'pantallas/importar_revisar_pantalla.dart';
import 'pantallas/lista_compra_pantalla.dart';
import 'pantallas/marco_principal.dart';
import 'pantallas/modo_cocina_pantalla.dart';
import 'pantallas/propuestas_pantalla.dart';
import 'pantallas/receta_formulario_pantalla.dart';
import 'pantallas/receta_pantalla.dart';
import 'pantallas/recetario_pantalla.dart';
import 'pantallas/ticket_pantalla.dart';
import 'recetas/glosario_vista.dart';
import 'restos/restos_vistas.dart';

/// Crea el enrutador de la app.
///
/// Las cinco pestañas (Recetario, Dietas, Ideas de hoy en el centro,
/// Despensa y Casa) conservan su propia
/// pila de navegación; despensa, comensales, historial, ajustes, la
/// bienvenida y las recetas se abren encima.
///
/// Returns:
///   Enrutador listo para `MaterialApp.router`.
GoRouter crearRutas() => GoRouter(
  initialLocation: '/hoy',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navegacion) =>
          MarcoPrincipal(navegacion: navegacion),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/recetario',
              builder: (context, state) => const RecetarioPantalla(),
              routes: [
                GoRoute(
                  path: 'nueva',
                  builder: (context, state) => RecetaFormularioPantalla(
                    borrador: state.extra is Receta
                        ? state.extra! as Receta
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dietas',
              builder: (context, state) => const DietasPantalla(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/hoy',
              builder: (context, state) => HoyPantalla(
                anadirAlAbrir: state.uri.queryParameters['anadir'] == '1',
              ),
              routes: [
                GoRoute(
                  path: 'propuestas',
                  builder: (context, state) => const PropuestasPantalla(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/cocina',
              builder: (context, state) => const DespensaPantalla(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/casa',
              builder: (context, state) => const CasaPantalla(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/despensa',
      builder: (context, state) => const DespensaPantalla(),
      routes: [
        GoRoute(
          path: 'siempre',
          builder: (context, state) => const DespensaSiemprePantalla(),
        ),
        GoRoute(
          path: 'no-tengo',
          builder: (context, state) => const DespensaNoTengoPantalla(),
        ),
        GoRoute(
          path: 'ticket',
          builder: (context, state) => switch (state.extra) {
            (final String texto, final String? foto) => TicketPantalla(
              texto: texto,
              foto: foto,
            ),
            final String texto => TicketPantalla(texto: texto),
            _ => const TicketPantalla(texto: ''),
          },
        ),
        GoRoute(
          path: 'lista',
          builder: (context, state) => const ListaCompraPantalla(),
        ),
        GoRoute(
          path: 'gasto',
          builder: (context, state) => const GastoPantalla(),
        ),
      ],
    ),
    GoRoute(
      path: '/comensales',
      builder: (context, state) => const ComensalesPantalla(),
      routes: [
        GoRoute(
          path: 'nuevo',
          builder: (context, state) => const ComensalFormularioPantalla(),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) => ComensalFormularioPantalla(
            id: int.parse(state.pathParameters['id']!),
          ),
        ),
      ],
    ),
    GoRoute(path: '/menu', builder: (context, state) => const MenuPantalla()),
    GoRoute(
      path: '/historial',
      builder: (context, state) => const HistorialPantalla(),
    ),
    GoRoute(
      path: '/ajustes',
      builder: (context, state) => const AjustesPantalla(),
    ),
    GoRoute(
      path: '/aprendido',
      builder: (context, state) => const AprendidoPantalla(),
    ),
    GoRoute(
      path: '/avisos',
      builder: (context, state) => const AvisosPantalla(),
    ),
    GoRoute(
      path: '/glosario',
      builder: (context, state) => const GlosarioPantalla(),
    ),
    GoRoute(
      path: '/importar',
      builder: (context, state) => ImportarPantalla(
        texto: state.extra is String ? state.extra! as String : null,
      ),
      routes: [
        GoRoute(
          path: 'revisar',
          builder: (context, state) => ImportarRevisarPantalla(
            encontradas: state.extra! as List<RecetaEncontrada>,
          ),
        ),
        GoRoute(
          path: 'editar',
          builder: (context, state) => RecetaFormularioPantalla(
            borrador: state.extra! as Receta,
            devolver: true,
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/bienvenida',
      builder: (context, state) => const BienvenidaPantalla(),
    ),
    GoRoute(
      path: '/receta/:id',
      builder: (context, state) => RecetaPantalla(
        id: int.parse(state.pathParameters['id']!),
        apunte: state.extra is Apunte ? state.extra! as Apunte : null,
      ),
      routes: [
        GoRoute(
          path: 'editar',
          builder: (context, state) => RecetaFormularioPantalla(
            id: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: 'version',
          builder: (context, state) =>
              RecetaFormularioPantalla(borrador: state.extra! as Receta),
        ),
        GoRoute(
          path: 'cocinar',
          builder: (context, state) => ModoCocinaPantalla(
            id: int.parse(state.pathParameters['id']!),
            datos: state.extra is DatosCocina
                ? state.extra! as DatosCocina
                : const DatosCocina(raciones: 1),
          ),
        ),
      ],
    ),
  ],
);
