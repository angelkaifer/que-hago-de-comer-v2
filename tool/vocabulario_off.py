#!/usr/bin/env python3
"""Genera el vocabulario de alimentos por idiomas a partir de la taxonomía
de ingredientes de Open Food Facts (ODbL 1.0).

Uso: python3 tool/vocabulario_off.py ingredients.txt > salida.dart

Solo idiomas de escritura latina (lo que lee el OCR del móvil) y nombres de
hasta tres palabras; cada nombre extranjero apunta al primer nombre en
español de la misma entrada.
"""
import sys
import unicodedata

LATINOS = [
    'en', 'fr', 'de', 'it', 'pt', 'ca', 'gl', 'eu', 'nl', 'da', 'sv', 'nb',
    'no', 'fi', 'pl', 'cs', 'sk', 'sl', 'hr', 'bs', 'sr', 'ro', 'hu', 'et',
    'lv', 'lt', 'tr', 'az', 'id', 'ms', 'vi', 'tl', 'sq', 'mt', 'ga', 'cy',
    'is', 'lb', 'af', 'sw', 'eo', 'la', 'oc', 'co', 'br', 'fy', 'ast', 'an',
]


def normalizar(texto):
    t = unicodedata.normalize('NFD', texto.lower())
    t = ''.join(c for c in t if unicodedata.category(c) != 'Mn')
    t = t.replace('ß', 'ss').replace('ø', 'o').replace('æ', 'ae')
    t = t.replace('œ', 'oe').replace('ł', 'l').replace('đ', 'd')
    t = t.replace('ı', 'i')
    return ' '.join(''.join(c if c.isalnum() else ' ' for c in t).split())


def entradas(ruta):
    actual = {}
    with open(ruta, encoding='utf-8') as f:
        for linea in f:
            linea = linea.strip()
            if not linea:
                if actual:
                    yield actual
                actual = {}
                continue
            if linea.startswith('#') or linea.startswith('<'):
                continue
            idioma, _, resto = linea.partition(':')
            if not resto or ':' in idioma or len(idioma) > 3:
                continue
            nombres = [n.strip() for n in resto.split(',') if n.strip()]
            actual.setdefault(idioma.strip(), []).extend(nombres)
    if actual:
        yield actual


def main():
    mapa = {}
    for e in entradas(sys.argv[1]):
        es = e.get('es')
        if not es:
            continue
        destino = ' '.join(es[0].lower().split())
        if not normalizar(destino) or len(destino.split()) > 3:
            continue
        for idioma in LATINOS:
            for nombre in e.get(idioma, []):
                n = normalizar(nombre)
                if not n or len(n) < 3 or len(n.split()) > 3 or n == normalizar(destino):
                    continue
                if any(c.isdigit() for c in n):
                    continue
                # El primero gana: las entradas generales van antes.
                mapa.setdefault(n, destino)
    print('// GENERADO por tool/vocabulario_off.py: no editar a mano.')
    print('//')
    print('// Vocabulario de alimentos por idiomas derivado de la taxonomía de')
    print('// ingredientes de Open Food Facts (https://world.openfoodfacts.org),')
    print('// bajo la Open Database License (ODbL) 1.0:')
    print('// https://opendatacommons.org/licenses/odbl/1-0/. Esta tabla derivada')
    print('// se publica bajo la misma licencia.')
    print()
    print('/// Nombre de alimento normalizado en otro idioma → nombre en español.')
    print('const vocabularioAlimentos = <String, String>{')
    for k in sorted(mapa):
        v = mapa[k].replace('\\', '').replace("'", "\\'")
        print(f"  '{k}': '{v}',")
    print('};')


main()
