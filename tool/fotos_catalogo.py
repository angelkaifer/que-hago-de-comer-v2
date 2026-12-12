#!/usr/bin/env python3
"""Descarga fotos con licencia libre para el recetario inicial.

Busca cada receta de la semilla en Wikimedia Commons, se queda con la
primera foto apaisada con licencia CC0, dominio público, CC BY o CC BY-SA, y
guarda:

- ``app/assets/recetas/<clave>.jpg`` (800 px de ancho),
- ``app/assets/recetas/creditos.json`` (autor, licencia y fuente de cada foto),
- ``tool/fotos_revision.html`` (hoja de contactos para revisar a ojo; no
  entra en la app),
- el conjunto ``clavesConFoto`` de ``packages/datos/lib/src/semilla/fotos.dart``.

Las búsquedas que no dan una buena foto se corrigen en
``tool/fotos_busquedas.json`` (título → término de búsqueda, «File:<nombre>» para
fijar una foto revisada a mano, o null para no poner foto). Solo usa la biblioteca estándar.

Uso:
    python3 tool/fotos_catalogo.py [--solo-faltan] [--limite N]

Variables de entorno:
    FOTOS_USER_AGENT: identificación para la API de Wikimedia (su política
        pide un contacto; ponlo aquí, no en el código).
"""

from __future__ import annotations

import argparse
import html
import json
import os
import re
import sys
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
SEMILLA = RAIZ / "packages/datos/lib/src/semilla"
DESTINO = RAIZ / "app/assets/recetas"
FOTOS_DART = SEMILLA / "fotos.dart"
BUSQUEDAS = RAIZ / "tool/fotos_busquedas.json"
API = "https://commons.wikimedia.org/w/api.php"
ANCHO = 800
LICENCIAS = re.compile(r"^(cc0|public domain|pd|cc by(-sa)? [0-9.]+)", re.I)
# Una variable de repositorio sin definir llega como cadena vacía: se usa
# entonces una identificación con la URL pública del proyecto, que es lo
# mínimo que pide la política de Wikimedia (sin ella responde 429).
AGENTE = os.environ.get("FOTOS_USER_AGENT") or (
    "que-hago-de-comer-catalogo/1.0 "
    "(https://github.com/angelkaifer/que-hago-de-comer-) python-urllib"
)
INTENTOS = 5
PAUSA = 1.5


def clave_foto(titulo: str) -> str:
    """Clave de la foto, igual que ``claveFoto`` en Dart.

    Args:
        titulo: título de la receta.

    Returns:
        Título sin tildes, en minúsculas y con guiones.
    """
    sin_tildes = "".join(
        c
        for c in unicodedata.normalize("NFD", titulo.lower())
        if unicodedata.category(c) != "Mn"
    )
    return re.sub(r"[^a-z0-9]+", "-", sin_tildes).strip("-")


def titulos_semilla() -> list[str]:
    """Títulos de todas las recetas de la semilla, en orden.

    Returns:
        Los títulos leídos de los ficheros Dart de la semilla.
    """
    titulos: list[str] = []
    for fichero in ("recetas.dart", "recetas_mas.dart"):
        texto = (SEMILLA / fichero).read_text(encoding="utf-8")
        titulos += re.findall(r"SemillaReceta\(\s*'([^']+)'", texto)
    return titulos


def abrir(url: str, timeout: int) -> bytes:
    """Descarga una URL respetando los límites de la API.

    Ante 429 o 503 espera lo que indique ``Retry-After`` (o un tiempo que
    crece en cada intento) y lo vuelve a intentar.

    Args:
        url: dirección a pedir.
        timeout: segundos máximos de espera por intento.

    Returns:
        El cuerpo de la respuesta.

    Raises:
        urllib.error.HTTPError: si falla con otro código o se agotan los
            intentos.
    """
    peticion = urllib.request.Request(url, headers={"User-Agent": AGENTE})
    for intento in range(INTENTOS):
        try:
            with urllib.request.urlopen(peticion, timeout=timeout) as respuesta:
                return respuesta.read()
        except urllib.error.HTTPError as error:
            if error.code not in (429, 503) or intento == INTENTOS - 1:
                raise
            espera = error.headers.get("Retry-After", "")
            time.sleep(int(espera) if espera.isdigit() else 5 * 2**intento)
    raise AssertionError("inalcanzable")


def pedir(params: dict[str, str]) -> dict:
    """Llama a la API de Commons.

    Args:
        params: parámetros de la consulta.

    Returns:
        La respuesta JSON.
    """
    url = API + "?" + urllib.parse.urlencode({**params, "format": "json"})
    return json.loads(abrir(url, timeout=30))


def limpiar_html(texto: str) -> str:
    """Quita etiquetas y entidades de un campo de metadatos."""
    return html.unescape(re.sub(r"<[^>]+>", "", texto or "")).strip()


VACIAS = {
    "con", "de", "del", "la", "las", "los", "el", "al", "a", "en", "y",
    "with", "and", "the", "of", "in",
}


def raices(texto: str) -> list[str]:
    """Palabras significativas de un texto, sin tildes y recortadas.

    Se recortan a cinco letras para que singular y plural coincidan
    («garbanzo»/«garbanzos», «sandwich»/«sándwiches»).

    Args:
        texto: término de búsqueda o descripción de la foto.

    Returns:
        Las raíces en orden de aparición.
    """
    plano = unicodedata.normalize("NFKD", texto.lower())
    plano = "".join(c for c in plano if not unicodedata.combining(c))
    palabras = re.findall(r"[a-z]+", plano)
    return [w[:5] for w in palabras if w not in VACIAS and len(w) > 2]


def es_pertinente(termino: str, descripcion: str) -> bool:
    """Indica si una foto describe de verdad el plato buscado.

    La búsqueda de Commons devuelve a veces fotos que solo comparten una
    palabra suelta (una dorada que resulta ser un mono «golden»). Se exige
    que aparezca la primera palabra del término y al menos la mitad de
    todas.

    Args:
        termino: búsqueda en Commons.
        descripcion: nombre del fichero y descripción de la foto.

    Returns:
        True si la foto es del plato.
    """
    buscadas = raices(termino)
    if not buscadas:
        return True
    presentes = set(raices(descripcion))
    aciertos = sum(1 for r in buscadas if r in presentes)
    return buscadas[0] in presentes and aciertos * 2 >= len(buscadas)


def buscar_foto(termino: str) -> dict | None:
    """Primera foto apaisada con licencia admitida para un término.

    Args:
        termino: búsqueda en Commons, o «File:<nombre>» para fijar una foto
            concreta revisada a mano.

    Returns:
        URL de la miniatura y créditos, o None si no hay ninguna válida.
    """
    fijada = termino.startswith("File:")
    consulta = (
        {"titles": termino}
        if fijada
        else {
            "generator": "search",
            "gsrsearch": f"{termino} filetype:bitmap",
            "gsrnamespace": "6",
            "gsrlimit": "15",
        }
    )
    datos = pedir(
        {
            "action": "query",
            **consulta,
            "prop": "imageinfo",
            "iiprop": "url|size|mime|extmetadata",
            "iiurlwidth": str(ANCHO),
        }
    )
    paginas = sorted(
        (datos.get("query") or {}).get("pages", {}).values(),
        key=lambda p: p.get("index", 99),
    )
    for pagina in paginas:
        info = (pagina.get("imageinfo") or [{}])[0]
        meta = info.get("extmetadata") or {}
        licencia = limpiar_html((meta.get("LicenseShortName") or {}).get("value"))
        descripcion = " ".join(
            [
                pagina.get("title", "").replace("_", " "),
                limpiar_html((meta.get("ObjectName") or {}).get("value")),
            ]
        )
        ancho, alto = info.get("width", 0), info.get("height", 1)
        if (
            info.get("mime") != "image/jpeg"
            or not LICENCIAS.match(licencia)
            or ancho < ANCHO
            or not 1.1 <= ancho / alto <= 2.0
            or not (fijada or es_pertinente(termino, descripcion))
        ):
            continue
        return {
            "url": info["thumburl"],
            "autor": limpiar_html((meta.get("Artist") or {}).get("value"))
            or "Desconocido",
            "licencia": licencia,
            "urlLicencia": limpiar_html((meta.get("LicenseUrl") or {}).get("value")),
            "fuente": info.get("descriptionurl", ""),
        }
    return None


def descargar(url: str, destino: Path) -> None:
    """Guarda una imagen."""
    destino.write_bytes(abrir(url, timeout=60))


def escribir_dart(claves: list[str]) -> None:
    """Actualiza el conjunto ``clavesConFoto`` de la semilla."""
    texto = FOTOS_DART.read_text(encoding="utf-8")
    cuerpo = "".join(f"  '{c}',\n" for c in sorted(claves))
    nuevo = re.sub(
        r"const clavesConFoto = <String>\{[^}]*\};",
        "const clavesConFoto = <String>{\n" + cuerpo + "};"
        if claves
        else "const clavesConFoto = <String>{};",
        texto,
    )
    FOTOS_DART.write_text(nuevo, encoding="utf-8")


def escribir_revision(creditos: dict[str, dict]) -> None:
    """Hoja de contactos para revisar las fotos de un vistazo."""
    filas = "\n".join(
        f'<figure><img src="../app/assets/recetas/{c}.jpg" alt=""><figcaption><b>{html.escape(d["titulo"])}</b>'
        f'<br>{html.escape(d["autor"])} · {html.escape(d["licencia"])}</figcaption></figure>'
        for c, d in sorted(creditos.items())
    )
    (RAIZ / "tool/fotos_revision.html").write_text(
        "<!DOCTYPE html><meta charset=utf-8><title>Fotos del recetario</title>"
        "<style>body{font:14px system-ui;display:grid;"
        "grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px}"
        "img{width:100%;aspect-ratio:4/3;object-fit:cover}</style>\n"
        + filas,
        encoding="utf-8",
    )


def main() -> int:
    """Punto de entrada."""
    argumentos = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    argumentos.add_argument("--solo-faltan", action="store_true")
    argumentos.add_argument("--limite", type=int, default=0)
    opciones = argumentos.parse_args()

    DESTINO.mkdir(parents=True, exist_ok=True)
    busquedas = (
        json.loads(BUSQUEDAS.read_text(encoding="utf-8")) if BUSQUEDAS.exists() else {}
    )
    fichero_creditos = DESTINO / "creditos.json"
    creditos: dict[str, dict] = (
        json.loads(fichero_creditos.read_text(encoding="utf-8"))
        if fichero_creditos.exists()
        else {}
    )
    hechas = 0
    for titulo in titulos_semilla():
        clave = clave_foto(titulo)
        foto = DESTINO / f"{clave}.jpg"
        if opciones.solo_faltan and foto.exists():
            continue
        termino = busquedas.get(titulo, titulo)
        time.sleep(PAUSA)  # Sin prisas: es una API pública.
        if termino is None:
            creditos.pop(clave, None)
            foto.unlink(missing_ok=True)
            continue
        try:
            encontrada = buscar_foto(termino)
            if encontrada is None:
                print(f"sin foto: {titulo} ({termino})", file=sys.stderr)
                continue
            descargar(encontrada.pop("url"), foto)
        except OSError as error:
            print(f"error: {titulo}: {error}", file=sys.stderr)
            continue
        creditos[clave] = {"titulo": titulo, **encontrada}
        print(f"ok: {titulo} → {encontrada['licencia']}")
        hechas += 1
        if opciones.limite and hechas >= opciones.limite:
            break
    existentes = sorted(c for c in creditos if (DESTINO / f"{c}.jpg").exists())
    creditos = {c: creditos[c] for c in existentes}
    fichero_creditos.write_text(
        json.dumps(creditos, ensure_ascii=False, indent=1, sort_keys=True) + "\n",
        encoding="utf-8",
    )
    escribir_dart(existentes)
    escribir_revision(creditos)
    print(f"{len(existentes)} recetas con foto")
    return 0


if __name__ == "__main__":
    sys.exit(main())
