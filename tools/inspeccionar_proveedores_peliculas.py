#!/usr/bin/env python3
# Inspeccion estatica de proveedores/fuentes de peliculas.
# No imprime literales, URLs, dominios, streams, tokens, credenciales ni cuerpos.
import re
from pathlib import Path

ROOT = Path.home() / "FilmPlus_Analisis" / "decodificada"
if not ROOT.is_dir():
    raise SystemExit(f"No existe la carpeta decodificada: {ROOT}")

NETWORK = re.compile(
    r"L(?:okhttp3|okio|retrofit2|retrofit|com/android/volley|"
    r"com/androidnetworking|org/jsoup|java/net|javax/net|android/webkit|"
    r"org/json|com/google/gson|com/squareup/moshi|kotlinx/coroutines|"
    r"io/reactivex|rx)/"
)
APP = re.compile(r"^Lcom/dpsteam/filmplus/")
INVOKE = re.compile(r"^\s*invoke-[^ ]+\s+.*?,\s*(L[^;]+;->[^ (]+\([^)]*\).+)$")
CLASS = re.compile(r"^\.class .*?\s+(L[^;]+;)")
METHOD = re.compile(r"^\s*\.method\b.*$")
ENDMETHOD = re.compile(r"^\s*\.end method")
MOVIE_ACTIVITY = re.compile(r"(InfoActivity|Movie|Detail|Search)", re.I)
NAME_HINT = re.compile(r"(provider|source|extract|resolver|parser|movie|film|detail|search)", re.I)

files = sorted(ROOT.glob("smali*/**/*.smali"))
if not files:
    files = sorted(ROOT.glob("**/*.smali"))

records = []
name_hits = set()
for file in files:
    rel = file.relative_to(ROOT).as_posix()
    if NAME_HINT.search(file.stem):
        name_hits.add(rel)
    try:
        lines = file.read_text(encoding="utf-8", errors="ignore").splitlines()
    except OSError:
        continue

    cls = ""
    method = ""
    method_invokes = []
    in_method = False

    def save():
        if not method:
            return
        net = [x for x in method_invokes if NETWORK.search(x)]
        if net:
            app_calls = [x for x in method_invokes if x.startswith("Lcom/dpsteam/filmplus/")]
            records.append((rel, cls, method, net, sorted(set(app_calls))))

    for line in lines:
        m = CLASS.match(line)
        if m:
            cls = m.group(1)
        if METHOD.match(line):
            save()
            method = line.strip()
            method_invokes = []
            in_method = True
            continue
        if in_method and ENDMETHOD.match(line):
            save()
            method = ""
            method_invokes = []
            in_method = False
            continue
        if in_method:
            m = INVOKE.match(line)
            if m:
                method_invokes.append(m.group(1))

# Tambien recoge llamadas entre clases de la app desde actividades/pantallas de pelicula.
activity_calls = []
for file in files:
    rel = file.relative_to(ROOT).as_posix()
    if not MOVIE_ACTIVITY.search(file.stem):
        continue
    try:
        lines = file.read_text(encoding="utf-8", errors="ignore").splitlines()
    except OSError:
        continue
    cls = ""
    method = ""
    for line in lines:
        m = CLASS.match(line)
        if m:
            cls = m.group(1)
        if METHOD.match(line):
            method = line.strip()
        elif ENDMETHOD.match(line):
            method = ""
        elif method:
            m = INVOKE.match(line)
            if m and m.group(1).startswith("Lcom/dpsteam/filmplus/"):
                activity_calls.append((rel, method, m.group(1)))

print("=== CLASES CON NOMBRES RELACIONADOS (SOLO RUTAS) ===")
for x in sorted(name_hits):
    print(x)

print("\n=== METODOS QUE LLAMAN A LIBRERIAS DE RED / PARSEO ===")
for rel, cls, method, net, app_calls in records:
    print(f"ARCHIVO: {rel}")
    print(f"CLASE: {cls}")
    print(f"METODO: {method}")
    for target in net:
        print(f"  LIBRERIA: {target}")
    for target in app_calls:
        print(f"  LLAMADA_APP: {target}")

print("\n=== LLAMADAS ENTRE CLASES DESDE PANTALLAS DE PELICULAS ===")
for rel, method, target in sorted(set(activity_calls)):
    print(f"{rel} | {method} | {target}")

print("\n=== RESUMEN ===")
print(f"Archivos smali revisados: {len(files)}")
print(f"Metodos con llamadas de red/parseo: {len(records)}")
print(f"Llamadas app-a-app desde pantallas candidatas: {len(set(activity_calls))}")
print("No se imprimieron literales ni valores de red.");
