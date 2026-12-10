#!/data/data/com.termux/files/usr/bin/bash
set -eu
ROOT="$HOME/FilmPlus_Analisis/decodificada"
OUT="$HOME/FilmPlus_Analisis/informe_detallado_roku.txt"
[ -d "$ROOT" ] || { echo "No existe $ROOT" >&2; exit 1; }

{
  echo "INFORME DETALLADO DE ESTRUCTURA PARA ADAPTACION ROKU"
  echo "Generado: $(date)"
  echo
  echo "=== ACTIVIDADES DE LA APP ==="
  grep -E '<activity([[:space:]>])|<activity-alias' "$ROOT/AndroidManifest.xml" 2>/dev/null \
    | sed -E 's#(android:name=")([^"]+)(")#\1\2\3#g' | head -80
  echo
  echo "=== LAYOUTS PROPIOS DE LA APP ==="
  find "$ROOT/res" -type f -path '*/layout*/*.xml' \
    | grep -E '/(activity_|fragment_|view_details|media_raw|horizontal_raw|bottom_raw|download_item|search_raw)' \
    | sed "s#^$ROOT/##" | sort
  echo
  echo "=== IDS Y TIPOS DE VISTA DE LAS PANTALLAS PRINCIPALES ==="
  for f in activity_main_t_v.xml activity_list_m.xml activity_list_s.xml activity_info_tv.xml activity_info.xml activity_media.xml fragment_grid_media.xml fragment_m_tv.xml; do
    find "$ROOT/res" -type f -name "$f" -print 2>/dev/null | while IFS= read -r p; do
      echo "-- ${p#"$ROOT/"}"
      grep -Eo '(@\+?id/[A-Za-z0-9_]+|<([A-Za-z0-9_.]+))' "$p" | sort -u | head -100
    done
  done
  echo
  echo "=== INDICIOS DE INTEGRACION DEL REPRODUCTOR (NOMBRES DE CLASE, SIN DIRECCIONES) ==="
  grep -RIlE 'com/google/android/exoplayer2|androidx/media3|ExoPlayer|PlayerView|SimpleExoPlayer' "$ROOT/smali"* 2>/dev/null \
    | sed "s#^$ROOT/##" | sort | head -160
  echo
  echo "=== RECURSOS EXO DEL REPRODUCTOR ==="
  find "$ROOT/res" -type f | grep -Ei '/(exo_|media_controller|activity_media)' \
    | sed "s#^$ROOT/##" | sort | head -160
  echo
  echo "=== RECURSOS DE IMAGEN PROPIOS (NOMBRES, NO CONTENIDO) ==="
  find "$ROOT/res" -type f \( -iname '*.png' -o -iname '*.webp' -o -iname '*.jpg' -o -iname '*.jpeg' \) \
    | grep -Ev '/(abc_|m3_|material_|notification_|exo_)' \
    | sed "s#^$ROOT/##" | sort | head -200
  echo
  echo "Se excluyeron deliberadamente cadenas, URLs, dominios, endpoints, streams, listas y credenciales."
} > "$OUT"
echo "Informe creado: $OUT"
echo "Tamaño: $(wc -c < "$OUT") bytes"
