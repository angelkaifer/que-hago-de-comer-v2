# 005. Sin cifrado propio de la base de datos

**Estado:** aceptada (2026-12-09)

## Decisión
Se confía en el espacio privado de cada app y en el cifrado del dispositivo. No se usa SQLCipher.

## Se revisa si…
Se guardan datos más sensibles o la app pasa a sincronizar con un servidor.
