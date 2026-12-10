#!/data/data/com.termux/files/usr/bin/bash
set -eu

ROOT="$HOME/FilmPlus_Analisis/decodificada"
OUT="$HOME/FilmPlus_Analisis/informe_flujo_peliculas_roku.txt"

if [ ! -d "$ROOT/smali/com/dpsteam/filmplus" ]; then
  echo "ERROR: No se encontró la carpeta decodificada de FilmPlus."
  exit 1
fi

: > "$OUT"
{
  echo "INFORME DE FLUJO DE PELICULAS PARA ADAPTACION ROKU"
  date
  echo
  echo "NOTA: Se omiten valores de cadenas, URLs, dominios, endpoints, streams, listas y credenciales."
  echo "Solo se muestran firmas de métodos y referencias estructurales."
  echo

  echo "=== 1. REFERENCIAS A LA PANTALLA DE REPRODUCCION DESDE CLASES PROPIAS ==="
  grep -R -n -B 8 -A 2 --include='*.smali' 'MediaActivity;' "$ROOT/smali/com/dpsteam/filmplus" 2>/dev/null |
    grep -E '^.*\.smali-[0-9]+-|^.*\.smali:[0-9]+:|^[^:]+:$' |
    grep -v 'const-string' || true
  echo

  echo "=== 2. METODOS Y LLAMADAS DE LAS CLASES DEL REPRODUCTOR ==="
  for f in \
    "$ROOT/smali/com/dpsteam/filmplus/activities/MediaActivity.smali" \
    "$ROOT/smali/com/dpsteam/filmplus/activities/a0.smali" \
    "$ROOT/smali/com/dpsteam/filmplus/activities/b0.smali" \
    "$ROOT/smali/com/dpsteam/filmplus/activities/d0.smali"; do
    if [ -f "$f" ]; then
      echo "-- ${f#"$ROOT/"}"
      awk '
        /^\.method/ { method=$0; print "METODO " method }
        /invoke-[^ ]+/ {
          line=$0
          if (line ~ /Lcom\/dpsteam\/filmplus\// ||
              line ~ /Lcom\/google\/android\/exoplayer2\// ||
              line ~ /Landroid\/content\/Intent;/ ||
              line ~ /Landroid\/net\/Uri;/ ||
              line ~ /Landroid\/os\/Bundle;/ ||
              line ~ /Landroid\/app\/Activity;/) print "  " line
        }
        /^\.end method/ { print "" }
      ' "$f"
    else
      echo "NO ENCONTRADA: ${f#"$ROOT/"}"
    fi
  done
  echo

  echo "=== 3. METODOS QUE REFERENCIAN LAS CLASES DE DETALLE Y LISTADO ==="
  for name in ActivityListM ActivityListS InfoActivity InfoActivityTV InfoActivity2 InfoActivity2TV; do
    f="$ROOT/smali/com/dpsteam/filmplus/activities/$name.smali"
    if [ -f "$f" ]; then
      echo "-- $name"
      awk '
        /^\.method/ { method=$0 }
        /invoke-[^ ]+/ && ($0 ~ /Lcom\/dpsteam\/filmplus\// ||
                           $0 ~ /Landroid\/content\/Intent;/ ||
                           $0 ~ /Landroid\/net\/Uri;/ ||
                           $0 ~ /Landroid\/os\/Bundle;/) {
          print "METODO " method
          print "  " $0
        }
      ' "$f"
    fi
  done
  echo

  echo "=== 4. CLASES PROPIAS QUE CREAN O ABREN ACTIVIDADES ==="
  grep -R -n -E --include='*.smali' 'startActivity|startActivityForResult|<init>\(Landroid/content/Context;|Landroid/content/Intent;-><init>' "$ROOT/smali/com/dpsteam/filmplus" 2>/dev/null |
    grep -v 'const-string' |
    head -n 250 || true
  echo

  echo "=== 5. RESULTADO DE REFERENCIAS DE FORMATOS EN EL REPRODUCTOR ==="
  for f in "$ROOT/smali/com/dpsteam/filmplus/activities/MediaActivity.smali" "$ROOT/smali/com/dpsteam/filmplus/activities/a0.smali" "$ROOT/smali/com/dpsteam/filmplus/activities/b0.smali" "$ROOT/smali/com/dpsteam/filmplus/activities/d0.smali"; do
    if [ -f "$f" ]; then
      echo "-- ${f#"$ROOT/"}"
      grep -n -E 'DashMediaSource|HlsMediaSource|SsMediaSource|MediaItem|MediaSource|ExoPlayer|DefaultDataSource|DefaultHttpDataSource|setMediaItem|setMediaSource|prepare\(|\.play\(' "$f" |
        sed -E 's/^[[:space:]]*//' || true
    fi
  done
} >> "$OUT"

echo "Informe creado: $OUT"
echo "Tamaño: $(wc -c < "$OUT") bytes"
