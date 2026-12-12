#!/usr/bin/env bash
# Comprueba que la cobertura de líneas de un lcov.info alcanza el mínimo.
# Uso: tool/cobertura.sh <ruta/lcov.info> <mínimo en %> [regex de ficheros a excluir]
# Ejemplo: tool/cobertura.sh coverage/lcov.info 90 '\.g\.dart$|tablas\.dart$'
set -euo pipefail
fichero="$1"
minimo="$2"
excluir="${3:-^$}"
porcentaje=$(awk -F: -v ex="$excluir" '
  /^SF:/ { incluir = ($0 !~ ex) }
  /^LF:/ && incluir { lf += $2 }
  /^LH:/ && incluir { lh += $2 }
  END { if (lf == 0) print 0; else printf "%.1f", lh * 100 / lf }' "$fichero")
echo "Cobertura de ${fichero}: ${porcentaje} % (mínimo ${minimo} %)"
awk -v p="$porcentaje" -v m="$minimo" 'BEGIN{exit !(p >= m)}'
