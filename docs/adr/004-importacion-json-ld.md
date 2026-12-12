# 004. Importación de recetas solo por JSON-LD

**Estado:** aceptada (2026-12-09)

## Decisión
Al importar un enlace se lee el bloque `application/ld+json` de tipo `schema.org/Recipe`. No se interpreta el HTML libre.

## Se revisa si…
Muchas webs que usan los usuarios no publican JSON-LD: entonces se valorará un extractor con IA.
