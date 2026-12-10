#!/usr/bin/env python3
# Segunda pasada: mapa de llamadas del flujo de fuentes de peliculas.
# Solo imprime rutas, firmas y descriptores; nunca literales ni valores.
import re
from pathlib import Path

ROOT = Path.home() / "FilmPlus_Analisis" / "decodificada"
if not ROOT.is_dir():
    raise SystemExit(f"No existe: {ROOT}")

TARGETS = (
    "Lcom/dpsteam/filmplus/objects/WebResult;",
    "Lcom/dpsteam/filmplus/objects/Quality;",
    "Lcom/dpsteam/filmplus/activities/ActivityListM;",
    "Lcom/dpsteam/filmplus/activities/InfoActivity;",
    "Lcom/dpsteam/filmplus/activities/InfoActivity2;",
    "Lcom/dpsteam/filmplus/activities/SelectActionActivity;",
    "Lcom/dpsteam/filmplus/tools/u1;",
    "Lcom/dpsteam/filmplus/tools/d1;",
    "Lcom/dpsteam/filmplus/tools/d2;",
    "Lcom/dpsteam/filmplus/tools/h1;",
    "Lcom/dpsteam/filmplus/tools/w;",
    "Lcom/dpsteam/filmplus/tools/k1;",
    "Lcom/dpsteam/filmplus/tools/o1;",
    "Lcom/dpsteam/filmplus/tools/i2;",
    "Lcom/dpsteam/filmplus/tools/g1;",
    "Lcom/dpsteam/filmplus/tools/c1;",
)
ACTIVITY = re.compile(r"InfoActivity(2)?\.smali$|ActivityListM\.smali$|SelectActionActivity\.smali$")
CLASS_RE = re.compile(r"^\.class .*?\s+(L[^;]+;)")
METHOD_RE = re.compile(r"^\s*\.method\b.*")
END_RE = re.compile(r"^\s*\.end method")
INVOKE_RE = re.compile(r"^\s*invoke-[^ ]+\s+.*?,\s*(L[^;]+;->[^ (]+\([^)]*\).+)$")
files = sorted(ROOT.glob("smali*/**/*.smali"))
if not files:
    files = sorted(ROOT.glob("**/*.smali"))

rows = []
for f in files:
    rel = f.relative_to(ROOT).as_posix()
    try:
        lines = f.read_text(encoding="utf-8", errors="ignore").splitlines()
    except OSError:
        continue
    cls, method, invokes = "", "", []
    start = 0
    def flush():
        if not method:
            return
        relevant = [x for x in invokes if any(t in x for t in TARGETS)]
        if relevant:
            rows.append((rel, cls, method, start, sorted(set(relevant))))
    for n, line in enumerate(lines, 1):
        m = CLASS_RE.match(line)
        if m:
            cls = m.group(1)
        if METHOD_RE.match(line):
            flush()
            method, start, invokes = line.strip(), n, []
        elif END_RE.match(line):
            flush()
            method, invokes = "", []
        elif method:
            m = INVOKE_RE.match(line)
            if m:
                invokes.append(m.group(1))

print("=== LLAMADAS A OBJETOS / CLASES CLAVE ===")
for rel, cls, method, line, calls in rows:
    print(f"ARCHIVO: {rel}:{line}")
    print(f"CLASE: {cls}")
    print(f"METODO: {method}")
    for call in calls:
        print(f"  DESTINO: {call}")

print("\n=== METODOS DE PANTALLAS DE PELICULAS ===")
for rel, cls, method, line, calls in rows:
    if ACTIVITY.search(rel):
        print(f"{rel}:{line} | {method}")
        for call in calls:
            print(f"  {call}")

print("\n=== RESUMEN ===")
print(f"Archivos revisados: {len(files)}")
print(f"Metodos que llaman a clases objetivo: {len(rows)}")
print("Salida limitada a firmas y descriptores; sin literales, URLs ni datos de red.")
