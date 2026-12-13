#!/usr/bin/env python3
"""Recomprime las fotos de plato a WebP 800 px calidad 75.

Las fotos actuales son JPG de ~159 KB de media (109 fotos, 17,36 MB).
En WebP 800 q75 quedan en ~38 KB: el recetario puede crecer a ~400
recetas con foto en ~15 MB, menos que hoy con 109.

Uso:
    python3 tool/recomprimir_fotos.py [--destino CARPETA]

Por defecto escribe ``<clave>.webp`` junto a cada ``<clave>.jpg`` de
``app/assets/recetas`` y no borra los JPG: cambiar la referencia de la
semilla a ``.webp`` se hace cuando los binarios nuevos ya están en el
repositorio. Los créditos (``creditos.json``) no cambian: autor,
licencia y fuente son los de la misma foto.

Necesita Pillow con soporte WebP.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
ORIGEN = RAIZ / "app/assets/recetas"
ANCHO = 800
CALIDAD = 75


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--destino", type=Path, default=ORIGEN)
    args = parser.parse_args()
    try:
        from PIL import Image
    except ImportError:
        print("Falta Pillow: pip install Pillow", file=sys.stderr)
        return 1
    args.destino.mkdir(parents=True, exist_ok=True)
    total_antes = total_despues = cuenta = 0
    for jpg in sorted(ORIGEN.glob("*.jpg")):
        imagen = Image.open(jpg).convert("RGB")
        if imagen.width > ANCHO:
            alto = round(imagen.height * ANCHO / imagen.width)
            imagen = imagen.resize((ANCHO, alto), Image.LANCZOS)
        destino = args.destino / f"{jpg.stem}.webp"
        imagen.save(destino, "WEBP", quality=CALIDAD, method=6)
        total_antes += jpg.stat().st_size
        total_despues += destino.stat().st_size
        cuenta += 1
    if cuenta:
        print(
            f"{cuenta} fotos: {total_antes / 1e6:.2f} MB -> "
            f"{total_despues / 1e6:.2f} MB "
            f"({total_despues / cuenta / 1024:.0f} KB de media)"
        )
    return 0


if __name__ == "__main__":
    sys.exit(main())
