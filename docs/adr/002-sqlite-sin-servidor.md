# 002. SQLite local con drift y sin servidor

**Estado:** aceptada (2026-12-09)

## Contexto
La app guarda alergias, dietas y datos de menores. Solo la usa quien cocina, en un móvil.

## Decisión
Base SQLite en el móvil con drift. Sin cuentas, servidor ni analítica. Copia de seguridad en JSON que el usuario guarda o envía, y copia automática del sistema activada.

## Consecuencias
Coste cero y privacidad máxima. Compartir la familia entre móviles exigirá un servidor (FastAPI) y sincronización; el núcleo no cambiará.
