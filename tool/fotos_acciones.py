#!/usr/bin/env python3
"""Descarga el banco de fotos de acciones de cocina desde Wikimedia Commons.

Cada acción es una foto concreta y reutilizable (pochar cebolla, cocer
pasta, batir huevos…), elegida en el modo cocina por acción + ingrediente
del paso. Si no hay foto acorde, la app no enseña foto en ese paso.

Solo acepta licencias CC0, dominio público, CC BY y CC BY-SA (nunca NC ni
ND) y guarda:

- ``app/assets/acciones/<clave>.webp`` (640 px, calidad 70),
- ``app/assets/acciones/creditos.json`` (autor, licencia, fuente y URL de
  la licencia de cada foto),
- ``tool/acciones_revision.html`` (hoja de contactos para revisar a ojo;
  la foto debe enseñar la acción y el ingrediente de su clave).

La recompresión a WebP necesita Pillow; sin él se guarda el JPG tal cual
con extensión ``.jpg`` y hay que convertirlo antes de publicar.

Uso:
    python3 tool/fotos_acciones.py [--solo-faltan] [--claves a,b]

Variables de entorno:
    FOTOS_USER_AGENT: identificación para la API de Wikimedia.
"""

from __future__ import annotations

import argparse
import html
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
DESTINO = RAIZ / "app/assets/acciones"
FIJADAS = RAIZ / "tool/acciones_fijadas.json"
API = "https://commons.wikimedia.org/w/api.php"
ANCHO = 640
LICENCIAS = re.compile(r"^(cc0|public domain|pd|cc by(-sa)? [0-9.]+)", re.I)
AGENTE = os.environ.get("FOTOS_USER_AGENT") or (
    "que-hago-de-comer/0.1 (https://github.com/angelkaifer/que-hago-de-comer-v2)"
)

# clave -> búsqueda en Commons. La clave nombra acción + ingrediente: es lo
# que la foto tiene que enseñar, ni más ni menos.
ACCIONES: dict[str, str] = {
    "pochar-cebolla": "sauteing onions frying pan",
    "sofreir-pollo": "frying chicken pieces pan",
    "dorar-carne": "browning beef cubes pan",
    "cocer-pasta": "boiling pasta pot",
    "cocer-arroz": "cooking rice pot",
    "cocer-huevos": "boiling eggs pot water",
    "batir-huevos": "whisking eggs bowl",
    "freir-patatas": "frying potatoes pan oil",
    "hornear-pollo": "roast chicken oven tray",
    "hornear-pescado": "baked fish oven tray",
    "hornear-verduras": "roasting vegetables baking tray",
    "gratinar-queso": "cheese gratin oven dish",
    "cortar-cebolla": "chopping onion cutting board knife",
    "cortar-tomate": "slicing tomato cutting board",
    "pelar-patatas": "peeling potatoes hands",
    "rallar-queso": "grating cheese grater",
    "amasar-pan": "kneading dough hands flour",
    "triturar-sopa": "immersion blender soup pot",
    "hervir-sopa": "simmering soup pot steam",
    "guisar-carne": "beef stew pot cooking",
    "saltear-verduras": "stir frying vegetables wok",
    "saltear-gambas": "frying shrimp garlic pan",
    "plancha-pescado": "grilling fish fillet pan",
    "plancha-carne": "grilling steak pan",
    "tortilla-sarten": "spanish omelette tortilla pan cooking",
    "revolver-huevos": "scrambled eggs frying pan",
    "escurrir-pasta": "draining pasta colander",
    "lavar-verduras": "washing vegetables sink",
    "cortar-pollo": "cutting raw chicken cutting board",
    "tostar-pan": "toasting bread slices",
    "sofreir-tomate": "tomato sauce cooking pan",
    "cocer-legumbres": "cooking lentils pot",
    "cocer-patatas": "boiling potatoes pot",
    "vapor-verduras": "steaming vegetables steamer",
    "mezclar-ensalada": "tossing salad bowl",
    "rebozar-pollo": "breading chicken flour egg",
    "enharinar-pescado": "coating fish flour",
    "reducir-salsa": "sauce reducing pan simmer",
    "paella-sarten": "paella cooking large pan",
    "freir-huevo": "frying egg pan",
    "picar-ajo": "chopping garlic knife board",
    "exprimir-limon": "squeezing lemon juice",
    "rallar-zanahoria": "grating carrot",
    "pelar-gambas": "peeling shrimp hands",
    "extender-masa": "rolling dough rolling pin",
    "formar-albondigas": "making meatballs hands",
    "cortar-pan": "slicing bread loaf knife",
    "marinar-carne": "marinating meat bowl",
    "cocer-verduras": "boiling vegetables pot",
    "desmenuzar-pollo": "shredding cooked chicken hands",
    "montar-nata": "whipping cream whisk bowl",
    "calentar-leche": "heating milk saucepan",
    "freir-cebolla": "frying onions oil pan golden",
    "hornear-patatas": "roasted potatoes oven tray",
    "plancha-verduras": "grilled vegetables griddle",
    "sellar-pescado": "searing fish skin pan",
    "remover-guiso": "stirring stew wooden spoon pot",
}


def pedir(url: str) -> bytes:
    peticion = urllib.request.Request(url, headers={"User-Agent": AGENTE})
    with urllib.request.urlopen(peticion, timeout=30) as respuesta:
        return respuesta.read()


def api(parametros: dict[str, str]) -> dict:
    parametros = {**parametros, "format": "json", "formatversion": "2"}
    url = API + "?" + urllib.parse.urlencode(parametros)
    return json.loads(pedir(url))


def limpiar(texto: str) -> str:
    return html.unescape(re.sub(r"<[^>]+>", "", texto or "")).strip()


def buscar(termino: str) -> list[dict]:
    datos = api(
        {
            "action": "query",
            "generator": "search",
            "gsrsearch": f"filetype:bitmap {termino}",
            "gsrnamespace": "6",
            "gsrlimit": "20",
            "prop": "imageinfo",
            "iiprop": "url|size|extmetadata",
            "iiurlwidth": str(ANCHO),
        }
    )
    paginas = datos.get("query", {}).get("pages", [])
    # La búsqueda ordena por relevancia en «index».
    return sorted(paginas, key=lambda p: p.get("index", 99))


def candidata(pagina: dict) -> dict | None:
    info = (pagina.get("imageinfo") or [{}])[0]
    meta = info.get("extmetadata", {})
    licencia = limpiar(meta.get("LicenseShortName", {}).get("value", ""))
    if not LICENCIAS.match(licencia):
        return None
    if info.get("width", 0) < ANCHO or info.get("height", 0) < 300:
        return None
    # Apaisada o casi: la foto va a todo el ancho del paso.
    if info["width"] < info["height"] * 1.1:
        return None
    return {
        "autor": limpiar(meta.get("Artist", {}).get("value", "")) or "Wikimedia Commons",
        "licencia": licencia,
        "fuente": info.get("descriptionurl", ""),
        "urlLicencia": limpiar(meta.get("LicenseUrl", {}).get("value", "")),
        "titulo": pagina.get("title", ""),
        "thumb": info.get("thumburl", ""),
    }


def guardar_webp(datos: bytes, destino: Path) -> bool:
    try:
        from PIL import Image
    except ImportError:
        return False
    import io

    imagen = Image.open(io.BytesIO(datos)).convert("RGB")
    if imagen.width > ANCHO:
        alto = round(imagen.height * ANCHO / imagen.width)
        imagen = imagen.resize((ANCHO, alto), Image.LANCZOS)
    imagen.save(destino, "WEBP", quality=70, method=6)
    return True


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--solo-faltan", action="store_true")
    parser.add_argument("--claves", default="")
    args = parser.parse_args()
    claves = [c for c in args.claves.split(",") if c] or list(ACCIONES)
    DESTINO.mkdir(parents=True, exist_ok=True)
    creditos_path = DESTINO / "creditos.json"
    creditos = (
        json.loads(creditos_path.read_text()) if creditos_path.exists() else {}
    )
    fijadas = json.loads(FIJADAS.read_text()) if FIJADAS.exists() else {}
    fallos = []
    for clave in claves:
        destino = DESTINO / f"{clave}.webp"
        if args.solo_faltan and destino.exists() and clave in creditos:
            continue
        # Foto revisada a ojo (enseña la acción y el ingrediente): manda
        # sobre la primera que devuelva la búsqueda.
        elegida = fijadas.get(clave)
        if elegida is None:
            for pagina in buscar(ACCIONES[clave]):
                elegida = candidata(pagina)
                if elegida:
                    break
        if not elegida:
            fallos.append(clave)
            print(f"SIN FOTO {clave}")
            continue
        datos = pedir(elegida.get("url") or elegida["thumb"])
        if not guardar_webp(datos, destino):
            destino = DESTINO / f"{clave}.jpg"
            destino.write_bytes(datos)
        creditos[clave] = {
            k: elegida[k]
            for k in ("autor", "licencia", "fuente", "urlLicencia", "titulo")
        }
        print(f"OK {clave} {destino.stat().st_size // 1024} KB {elegida['licencia']}")
        time.sleep(0.3)
    creditos_path.write_text(
        json.dumps(creditos, ensure_ascii=False, indent=1, sort_keys=True) + "\n"
    )
    filas = "\n".join(
        f'<figure><img src="../app/assets/acciones/{c}.webp">'
        f"<figcaption>{c}<br>{html.escape(v.get('titulo', ''))}<br>"
        f"{html.escape(v['autor'])} · {html.escape(v['licencia'])}</figcaption></figure>"
        for c, v in sorted(creditos.items())
    )
    (RAIZ / "tool/acciones_revision.html").write_text(
        "<meta charset=utf-8><style>body{font-family:sans-serif}"
        "figure{display:inline-block;width:300px;vertical-align:top}"
        "img{width:300px}</style>" + filas
    )
    print(f"total {len(creditos)} sin foto: {', '.join(fallos) or 'ninguna'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
