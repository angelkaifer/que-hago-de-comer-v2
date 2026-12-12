# 001. Núcleo en Dart puro con puertos

**Estado:** aceptada (2026-12-09)

## Contexto
Las reglas de propuesta son el valor de la app y deben probarse a fondo. En el futuro puede haber un servidor para compartir la familia entre móviles.

## Decisión
Las entidades, las reglas y los casos de uso viven en `packages/nucleo`, sin Flutter, base de datos, red ni reloj del sistema. Lo externo se pide a través de interfaces (puertos) que implementan otros paquetes.

## Consecuencias
Las reglas se prueban con datos en memoria y en milisegundos. Hay que traducir entre las filas de la base de datos y las entidades.
