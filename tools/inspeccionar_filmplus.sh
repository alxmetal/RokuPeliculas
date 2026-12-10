#!/data/data/com.termux/files/usr/bin/bash
set -eu

ROOT="$HOME/FilmPlus_Analisis/decodificada"
OUT="$HOME/FilmPlus_Analisis/informe_estructura_roku.txt"

if [ ! -d "$ROOT" ]; then
  echo "No se encontró la carpeta decodificada: $ROOT" >&2
  exit 1
fi

{
  echo "INFORME LOCAL PARA PORTABILIDAD A ROKU"
  echo "Generado: $(date)"
  echo
  echo "=== MANIFEST: IDENTIFICACION Y ACTIVIDADES ==="
  if [ -f "$ROOT/AndroidManifest.xml" ]; then
    grep -E 'package=|versionCode=|versionName=|<activity([[:space:]>])|<activity-alias' "$ROOT/AndroidManifest.xml" \
      | sed -E 's/(android:name=")[^"]+(")/\1[CLASE]\2/g' | head -100
  else
    echo "AndroidManifest.xml no encontrado"
  fi
  echo
  echo "=== LAYOUTS Y PANTALLAS ==="
  find "$ROOT/res" -type f -path '*/layout*/*.xml' -printf '%P\n' 2>/dev/null | sort | head -250
  echo
  echo "=== RECURSOS VISUALES (NOMBRES) ==="
  find "$ROOT/res" -type f \( -iname '*.png' -o -iname '*.webp' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.xml' \) \
    | sed "s#^$ROOT/##" | grep -E 'drawable|mipmap|menu|color|font' | sort | head -350
  echo
  echo "=== CLASES RELACIONADAS CON CATALOGO Y REPRODUCCION (SOLO RUTAS) ==="
  find "$ROOT/smali"* -type f -name '*.smali' 2>/dev/null \
    | grep -Ei 'film|movie|media|player|video|detail|info|list|catalog|category|search|tv' \
    | sed "s#^$ROOT/##" | sort | head -350
  echo
  echo "=== RECURSOS DE VIDEO / PLAYER (NOMBRES DE ARCHIVO) ==="
  find "$ROOT/res" "$ROOT/assets" -type f 2>/dev/null \
    | grep -Ei 'player|video|exo|media|poster|movie|film|category' \
    | sed "s#^$ROOT/##" | sort | head -250
  echo
  echo "=== FIN DEL INFORME ==="
  echo "Se omitieron deliberadamente cadenas de texto, URLs, endpoints, streams, listas y credenciales."
} > "$OUT"

echo "Informe creado: $OUT"
echo "Tamaño: $(wc -c < "$OUT") bytes"
