#!/usr/bin/env python3
"""Descarga las fotos fijadas de las 402 recetas de la semilla.

Cada receta tiene su foto concreta en ``tool/recetas_fijadas.json``:
elegida a ojo (el plato que se ve es el de la receta, acorde a sus
ingredientes), con licencia libre revisada (CC0, dominio público,
CC BY o CC BY-SA; nunca NC ni ND) y crédito. Nada generado y ninguna
foto que no corresponda: si una descarga falla, el script para y lo
dice, no pone otra en su lugar.

Guarda:

- ``app/assets/recetas/<clave>.webp`` (800 px, calidad 75),
- ``app/assets/recetas/creditos.json`` (autor, licencia, fuente y URL
  de la licencia de cada foto; la ficha enseña el crédito),
- ``packages/datos/lib/src/semilla/fotos.dart`` con las 402 claves en
  ``clavesConFoto`` y la extensión ``.webp``.

Los JPG antiguos se borran al final, cuando las 402 WebP están en su
sitio, para que la app nunca apunte a un fichero que no existe. La
recompresión a WebP necesita Pillow; sin él el script para sin tocar
nada.

Uso:
    python3 tool/fotos_recetas.py [--destino DIR] [--solo-verificar]

Con ``--destino`` descarga a otro sitio y no toca el código (para
probar y medir el tamaño sin cambiar el repo).

Variables de entorno:
    FOTOS_USER_AGENT: identificación para las descargas.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
DESTINO = RAIZ / "app/assets/recetas"
FIJADAS = RAIZ / "tool/recetas_fijadas.json"
FOTOS_DART = RAIZ / "packages/datos/lib/src/semilla/fotos.dart"
ANCHO = 800
TOTAL = 402
LICENCIAS = re.compile(r"^(cc0|public domain|pd|cc by(-sa)? [0-9.]+)", re.I)
AGENTE = os.environ.get("FOTOS_USER_AGENT") or (
    "que-hago-de-comer/0.1 (https://github.com/angelkaifer/que-hago-de-comer-v2)"
)


def bajar(clave: str, datos: dict, destino: Path) -> tuple[str, int]:
    """Descarga una foto y la guarda como WebP de 800 px.

    Args:
        clave: clave de la receta.
        datos: entrada de ``recetas_fijadas.json``.
        destino: carpeta de las fotos.

    Returns:
        La clave y los bytes guardados.

    Raises:
        RuntimeError: si la descarga o la conversión fallan.
    """
    from PIL import Image
    import io

    salida = destino / f"{clave}.webp"
    if salida.exists() and salida.stat().st_size > 0:
        return clave, salida.stat().st_size
    # Una sola petición por foto: ante un 429 se para todo (regla de
    # Angel), no se reintenta en bucle contra la fuente.
    req = urllib.request.Request(datos["url"], headers={"User-Agent": AGENTE})
    try:
        crudo = urllib.request.urlopen(req, timeout=60).read()
    except urllib.error.HTTPError as error:
        if error.code == 429:
            raise
        raise RuntimeError(f"{clave}: HTTP {error.code}") from error
    except Exception as error:
        raise RuntimeError(f"{clave}: {error}") from error
    imagen = Image.open(io.BytesIO(crudo)).convert("RGB")
    if imagen.width > ANCHO:
        alto = round(imagen.height * ANCHO / imagen.width)
        imagen = imagen.resize((ANCHO, alto), Image.LANCZOS)
    temporal = destino / f".{clave}.tmp.webp"
    imagen.save(temporal, "WEBP", quality=75)
    temporal.replace(salida)
    return clave, salida.stat().st_size


def escribir_creditos(fijadas: dict, destino: Path) -> None:
    """Escribe ``creditos.json`` con las 402 fotos.

    Args:
        fijadas: entradas de ``recetas_fijadas.json``.
        destino: carpeta de las fotos.
    """
    creditos = {
        clave: {
            "autor": datos["autor"],
            "fuente": datos["fuente"],
            "licencia": datos["licencia"],
            "titulo": datos["titulo"],
            "urlLicencia": datos["urlLicencia"],
        }
        for clave, datos in sorted(fijadas.items())
    }
    (destino / "creditos.json").write_text(
        json.dumps(creditos, ensure_ascii=False, indent=1, sort_keys=True)
        + "\n",
        encoding="utf-8",
    )


def escribir_fotos_dart(fijadas: dict) -> None:
    """Regenera ``clavesConFoto`` con las 402 claves y extensión WebP.

    Args:
        fijadas: entradas de ``recetas_fijadas.json``.
    """
    claves = "\n".join(f"  '{clave}'," for clave in sorted(fijadas))
    texto = FOTOS_DART.read_text(encoding="utf-8")
    texto = re.sub(
        r"const clavesConFoto = <String>\{.*?\};",
        "const clavesConFoto = <String>{\n" + claves + "\n};",
        texto,
        flags=re.S,
    )
    texto = texto.replace(
        "`asset:assets/recetas/<clave>.jpg` o null.",
        "`asset:assets/recetas/<clave>.webp` o null.",
    ).replace(
        "'asset:assets/recetas/$clave.jpg'", "'asset:assets/recetas/$clave.webp'"
    ).replace(
        "(`app/assets/recetas/<clave>.jpg`)",
        "(`app/assets/recetas/<clave>.webp`)",
    ).replace(
        "lo genera `tool/fotos_catalogo.py` junto con las\n// imágenes",
        "lo genera `tool/fotos_recetas.py` junto con las\n// imágenes",
    )
    FOTOS_DART.write_text(texto, encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--destino", type=Path, default=DESTINO)
    parser.add_argument("--solo-verificar", action="store_true")
    args = parser.parse_args()

    fijadas = json.loads(FIJADAS.read_text(encoding="utf-8"))
    if len(fijadas) != TOTAL:
        print(f"recetas_fijadas.json tiene {len(fijadas)}, no {TOTAL}")
        return 1
    malas = [
        clave
        for clave, datos in fijadas.items()
        if not LICENCIAS.match(datos.get("licencia", ""))
        or not datos.get("url")
        or not datos.get("autor")
    ]
    if malas:
        print("licencia o datos no válidos:", ", ".join(sorted(malas)))
        return 1
    if args.solo_verificar:
        print(f"{TOTAL} fotos fijadas con licencia libre y crédito")
        return 0
    try:
        import PIL  # noqa: F401
    except ImportError:
        print("Falta Pillow para recomprimir a WebP: pip install Pillow")
        return 1

    destino = args.destino
    destino.mkdir(parents=True, exist_ok=True)
    # Tandas razonables con espera entre peticiones para no saturar la
    # fuente ni provocar un 429 (regla de Angel): una foto cada vez,
    # pausa entre tandas y parada inmediata si la fuente dice 429.
    fallos: list[str] = []
    total_bytes = 0
    claves = sorted(fijadas)
    for indice, clave in enumerate(claves):
        if indice and indice % 50 == 0:
            print(f"tanda {indice // 50} hecha; pausa de 15 s")
            time.sleep(15)
        try:
            _, n = bajar(clave, fijadas[clave], destino)
            total_bytes += n
        except urllib.error.HTTPError:
            print(
                f"429 de la fuente en {clave} tras {indice} fotos: "
                "se para y se espera; relanzar el trabajo más tarde "
                "reanudará por las que faltan si ya están en el repo"
            )
            return 2
        except RuntimeError as error:
            fallos.append(str(error))
        time.sleep(0.8)
    if fallos:
        print(f"{len(fallos)} fotos no bajaron; no se toca el código:")
        for fallo in sorted(fallos):
            print(" ", fallo)
        return 1

    escribir_creditos(fijadas, destino)
    if destino == DESTINO:
        escribir_fotos_dart(fijadas)
        for jpg in destino.glob("*.jpg"):
            jpg.unlink()
    print(
        f"{TOTAL}/{TOTAL} fotos WebP en {destino} "
        f"({total_bytes / 1024 / 1024:.1f} MB, "
        f"{total_bytes // TOTAL // 1024} KB de media)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
