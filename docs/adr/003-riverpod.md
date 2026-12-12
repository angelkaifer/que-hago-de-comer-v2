# 003. Riverpod para estado e inyección

**Estado:** aceptada (2026-12-09)

## Decisión
Riverpod 3 provee los casos de uso, los repositorios y el reloj. Las pruebas sustituyen cualquier proveedor con `overrides`.

## Consecuencias
Sin contenedor de inyección aparte. Los widgets no crean dependencias por su cuenta.
