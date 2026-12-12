# ¿Qué hago de comer?

[![CI](https://github.com/angelkaifer/que-hago-de-comer-v2/actions/workflows/ci.yml/badge.svg)](https://github.com/angelkaifer/que-hago-de-comer-v2/actions/workflows/ci.yml)
[![Licencia: EUPL-1.2](https://img.shields.io/badge/licencia-EUPL--1.2-blue)](LICENSE)
![Flutter 3.50](https://img.shields.io/badge/Flutter-3.50-02569B)
![Android e iOS](https://img.shields.io/badge/plataformas-Android%20%C2%B7%20iOS-555)

**Qué cocino hoy para que les guste a todos y nadie coma lo que no puede.**

Esa es la promesa, y la pantalla Hoy es la app: tres ideas al día, cada
una con su motivo en lenguaje de familia. Todo lo demás —despensa, restos,
gasto, tickets— acompaña solo si quieres: tiene su interruptor en Ajustes
y sin ello la app sigue completa.

Funciona entera en el móvil: sin cuentas, sin servidor y sin enviar datos a
nadie.

<p align="center">
  <img src="docs/capturas/hoy.png" width="200" alt="Pantalla Hoy con las ideas para la cena">
  <img src="docs/capturas/recetario.png" width="200" alt="Recetario con fotos, tiempos y avisos de alérgenos">
  <img src="docs/capturas/receta.png" width="200" alt="Ficha de receta con gustos por comensal">
  <img src="docs/capturas/hoy-oscuro.png" width="200" alt="Pantalla Hoy en modo oscuro">
</p>
<p align="center">
  <img src="docs/capturas/antes-de-empezar.png" width="200" alt="Asistente de cocina: plan de tiempos y aviso de alergia">
  <img src="docs/capturas/modo-cocina.png" width="200" alt="Asistente de cocina: temporizador del paso">
  <img src="docs/capturas/restos.png" width="200" alt="Restos en la nevera con aptitud por comensal">
  <img src="docs/capturas/ticket-ingles.png" width="200" alt="Ticket en inglés traducido al revisar la compra">
</p>

## Qué hace

- **Tres ideas al día, con su motivo.** Para la comida o la cena, según quién
  come ese día, el tiempo disponible y lo que se comió los días anteriores.
- **Comensales con perfil propio.** Alergias (los 14 alérgenos de declaración
  obligatoria en la UE), dietas estrictas o flexibles con fechas y gustos por
  plato e ingrediente.
- **Recetario.** 124 recetas iniciales con foto, tres niveles de detalle según
  la experiencia de quien cocina y un glosario de técnicas ilustrado. Admite
  recetas propias y un importador universal: enlace, texto, foto (OCR en el
  dispositivo) o PDF con varias recetas.
- **Asistente de cocina.** Plan de tiempos que dice a qué hora empezar para
  servir a la hora elegida, pasos con temporizador, órdenes por voz y avisos de
  seguridad (alérgenos, contaminación cruzada, conservación).
- **Despensa, compras y restos (opcionales, tras interruptor).** Lista de la compra, lectura de
  tickets con precio y gasto mensual, y control de lo que sobra: cuándo caduca,
  quién puede comerlo y cuánto se ha aprovechado.
- **Cualquier idioma de entrada.** Un ticket o una receta en inglés, francés,
  alemán… se registra en el idioma de la app, con un vocabulario de más de
  30 000 alimentos y traducción en el propio móvil.
- **Avisos** de comida y cena, del último día de un resto y del «¿qué tal?»
  una hora después de comer.

## El diferencial: aprende qué le gusta a cada familia

El motor de propuestas no usa IA generativa ni sale del dispositivo. Combina
reglas explicables con un aprendizaje de esfuerzo cero:

| Pieza | Qué hace |
|---|---|
| **Filtros duros** | Un plato con un alérgeno de alguien presente nunca se propone; las dietas estrictas también filtran. |
| **Señales con olvido** | Elegir, cocinar, «Le encanta», «Hoy no» o pasar de largo dejan señales que pierden peso con el tiempo. |
| **Afinidad bayesiana** | Cada comensal parte de una previa y la afina por plato, ingrediente y tipo de plato; un plato nuevo hereda lo que se sabe de sus ingredientes. |
| **Armonía del grupo** | Media de gustos con veto suave y justicia rotativa: quien cedió ayer pesa más hoy. |
| **Variedad** | Penaliza repetir plato, base o tipo en los últimos días y recupera lo que hace tiempo que no se come. |
| **Termómetro de cansancio** | Solo cuando detecta saturación abre un hueco «Para probar» (UCB) con algo nuevo. |
| **Contexto** | Restos que conviene gastar, temporada, lo que hay en la despensa y el nivel de quien cocina. |

Cada propuesta muestra por qué aparece («A Lucía le encanta», «Hace tres
semanas que no la hacéis», «Te quedan garbanzos»). Al empezar, doce tarjetas
rápidas («esto en casa sí / no / ni probarlo») siembran los gustos en un
minuto, y la pantalla «Lo que ha aprendido de tu familia» enseña lo
aprendido para poder corregirlo: el aprendizaje es visible, no magia.

Sobre alérgenos y restos, el lenguaje es siempre condicionado —«según lo
que has apuntado», «con los datos de esta receta»— con la fuente oficial
(AESAN) enlazada en cada aviso. La app informa; decide la persona.

Los datos viven en un solo móvil, así que la copia es completa y de un
toque: un fichero con la familia, las recetas, el historial y los gustos,
con recordatorio amable si pasa un mes sin exportar.

Los módulos están congelados hasta validar con familias reales: nada nuevo
sin retirar o simplificar otra cosa (ver
[`docs/modulos-congelados.md`](docs/modulos-congelados.md)).

## Arquitectura

Monorepo con [workspace de Dart](https://dart.dev/tools/pub/workspaces) y
dependencias en un solo sentido:

```
app  ──►  datos  ──►  nucleo
 └───────────────────►┘
```

| Paquete | Contiene | Depende de |
|---|---|---|
| [`packages/nucleo`](packages/nucleo) | Dominio, motor de propuestas, aprendizaje, plan de cocina, lector de documentos y tickets, casos de uso y puertos. Dart puro. | Nada externo |
| [`packages/datos`](packages/datos) | Persistencia SQLite con [drift](https://drift.simonbinder.eu), migraciones versionadas y semilla del recetario. | `nucleo` |
| [`app`](app) | Interfaz Flutter (Material 3 con detalles de iOS), rutas con go_router, estado con Riverpod, textos localizados y adaptadores de plataforma (notificaciones, voz, OCR y traducción con ML Kit). | `nucleo`, `datos` |

- El núcleo no conoce Flutter, la base de datos, la red ni el reloj del
  sistema: todo entra por puertos (`Traductor`, `Voz`, repositorios…) y una
  prueba vigila que siga así.
- Las decisiones de diseño están documentadas como ADR en [`docs/adr`](docs/adr).
- Sin servidor: copia de seguridad del sistema (Android/iOS) y exportación
  manual de datos.

### Calidad

- Análisis estático estricto (`--fatal-infos`) y formato verificado en la CI.
- Pruebas unitarias del núcleo con cobertura mínima del 90 %, pruebas de
  widgets de la app y de migraciones de la base de datos.
- Recorridos de integración sobre la app real (escritorio Linux con Xvfb) que
  generan las capturas de este README.
- La CI compila Android (APK de prueba como artefacto) e iOS sin firmar en un
  runner macOS.

## Instalación

### Android (APK de prueba)

1. Abre la última ejecución verde de la [CI](https://github.com/angelkaifer/que-hago-de-comer-v2/actions/workflows/ci.yml)
   y descarga el artefacto `que-hago-de-comer-apk` (requiere sesión en GitHub).
2. Descomprime el `.zip` y abre el `.apk` en el móvil. Android pedirá permitir
   la instalación desde esa fuente.

### Desde el código

Requisitos: Flutter 3.50.2 (Dart 3.14) y, para Android, Android Studio o el SDK
de Android.

```bash
flutter pub get                                  # dependencias del workspace
(cd app && flutter run)                          # emulador o móvil conectado
(cd app && flutter build apk --release)          # APK firmado (ver abajo)
```

La release se firma con la clave de `app/android/key.properties` (no se sube
al repositorio) o, en la CI, con los secretos `ANDROID_KEYSTORE_BASE64`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` y `ANDROID_KEY_PASSWORD`. Sin
ellos se usa la clave de depuración.

## Desarrollo

```bash
dart format .                                    # formato
flutter analyze --fatal-infos                    # análisis estricto
(cd packages/nucleo && dart test)                # núcleo
(cd packages/datos && dart test)                 # persistencia
(cd app && flutter test)                         # app
tool/recorrido_linux.sh /tmp/capturas            # recorridos con capturas
```

## Licencia

[EUPL-1.2](LICENSE).

### Datos de terceros

- El vocabulario de alimentos en otros idiomas
  (`packages/nucleo/lib/src/importacion/vocabulario_alimentos.dart`) deriva de
  la taxonomía de ingredientes de [Open Food Facts](https://world.openfoodfacts.org)
  y se publica bajo la [Open Database License (ODbL) 1.0](https://opendatacommons.org/licenses/odbl/1-0/).
  Se regenera con `python3 tool/vocabulario_off.py ingredients.txt`.
- Las fotos del recetario proceden de [Wikimedia Commons](https://commons.wikimedia.org);
  cada receta muestra su autor y licencia.
