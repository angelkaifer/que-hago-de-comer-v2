# Fotos versionadas en el repositorio

Las fotos del producto viven versionadas con el código, como cualquier
otra fuente: la CI no descarga fotos de la red y el APK las lleva
dentro sin depender de ninguna fuente externa.

- Recetas: 402 fotos WebP en `app/assets/recetas/`, una por receta,
  con su crédito en `app/assets/recetas/creditos.json` (autor, fuente,
  licencia y URL de la licencia; dominio público sin URL de licencia).
  El manifiesto fijado es `tool/recetas_fijadas.json`.
- Pasos: banco de acciones WebP en `app/assets/acciones/` con su
  `creditos.json`; manifiesto en `tool/acciones_fijadas.json`.
- Licencias libres revisadas: CC0, dominio público, CC BY y CC BY-SA.
  Nunca NC ni ND, nada generado y ninguna foto que no corresponda al
  plato o a la acción del paso.
- Los trabajos `fotos-recetas` y `fotos-acciones` solo rellenan lo que
  falte si cambia su manifiesto; con los assets completos no hacen
  nada. La descarga va en tandas razonables con espera entre
  peticiones y parada inmediata ante un 429 de la fuente.
