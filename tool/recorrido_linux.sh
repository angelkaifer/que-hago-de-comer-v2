#!/usr/bin/env bash
# Ejecuta el recorrido de integración en escritorio Linux sin pantalla y
# deja las capturas en una carpeta.
#
# Necesita: Flutter, Xvfb, xdg-user-dirs y libgtk-3-dev.
# El proyecto no incluye la plataforma Linux: se genera en una copia
# temporal, así el repositorio no cambia.
#
# Uso: tool/recorrido_linux.sh [carpeta_capturas]
set -euo pipefail

raiz="$(cd "$(dirname "$0")/.." && pwd)"
capturas="$(realpath -m "${1:-$raiz/build/capturas}")"
copia="$(mktemp -d)"
casa="$(mktemp -d)"
trap 'rm -rf "$copia" "$casa"; kill "${xvfb:-0}" 2>/dev/null || true' EXIT

git -C "$raiz" ls-files -z --cached --others --exclude-standard | (cd "$raiz" && xargs -0 cp --parents -t "$copia")
cd "$copia/app"
flutter create --platforms=linux --project-name que_hago_de_comer . >/dev/null

# Carpeta de documentos para path_provider.
mkdir -p "$casa/Documents" "$casa/.config"
echo 'XDG_DOCUMENTS_DIR="$HOME/Documents"' >"$casa/.config/user-dirs.dirs"

# HOME cambia solo para la app; Flutter sigue usando la configuración real.
export GIT_CONFIG_GLOBAL="${GIT_CONFIG_GLOBAL:-$HOME/.gitconfig}"
export PUB_CACHE="${PUB_CACHE:-$HOME/.pub-cache}"

Xvfb :99 -screen 0 1280x1024x24 >/dev/null 2>&1 &
xvfb=$!
mkdir -p "$capturas"
DISPLAY=:99 HOME="$casa" XDG_CONFIG_HOME="$casa/.config" \
  flutter test integration_test -d linux \
  --dart-define=CAPTURAS="$capturas"
echo "Capturas en $capturas"
