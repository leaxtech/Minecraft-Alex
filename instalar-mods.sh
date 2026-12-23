#!/usr/bin/env bash
set -euo pipefail

MODS_URL="https://github.com/leaxtech/Minecraft-Alex/releases/download/Fun/mods-cliente.zip"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_ZIP="$SCRIPT_DIR/mods-cliente.zip"
MC_DIR="$HOME/.minecraft"

echo "=== Instalador de Mods (mc.alxtech.space) ==="
read -rp "ENTER para usar [$MC_DIR] (o pega otra ruta): " CUSTOM
if [ -n "$CUSTOM" ]; then
    MC_DIR="${CUSTOM/#\~/$HOME}"
fi

MC_DIR="${MC_DIR%/}"
if [ "$(basename "$MC_DIR")" = "mods" ]; then
    MODS_DIR="$MC_DIR"
    MC_DIR="$(dirname "$MC_DIR")"
else
    MODS_DIR="$MC_DIR/mods"
fi

CLEANUP=0

if [ -f "$LOCAL_ZIP" ]; then
    ZIP_FILE="$LOCAL_ZIP"
else
    if [ "$MODS_URL" = "PEGA_AQUI_EL_LINK_DIRECTO" ]; then
        echo "[ERROR] Falta mods-cliente.zip junto al script o configurar MODS_URL."
        exit 1
    fi
    ZIP_FILE="$(mktemp /tmp/mods-cliente.XXXXXX.zip)"
    CLEANUP=1
    echo "Descargando mods..."
    curl -fL --progress-bar "$MODS_URL" -o "$ZIP_FILE"
fi

if [ -d "$MODS_DIR" ]; then
    TS="$(date +%Y%m%d_%H%M%S)"
    echo "Respaldando mods viejos en mods_backup_$TS..."
    mv "$MODS_DIR" "$MC_DIR/mods_backup_$TS"
fi

mkdir -p "$MODS_DIR"
echo "Instalando mods en $MODS_DIR..."
if command -v unzip >/dev/null 2>&1; then
    unzip -j -o -q "$ZIP_FILE" '*.jar' -d "$MODS_DIR"
else
    python3 -c 'import zipfile, sys, os
with zipfile.ZipFile(sys.argv[1]) as z:
    for m in z.namelist():
        if m.endswith(".jar"):
            with z.open(m) as src, open(os.path.join(sys.argv[2], os.path.basename(m)), "wb") as dst:
                dst.write(src.read())' "$ZIP_FILE" "$MODS_DIR"
fi

[ "$CLEANUP" -eq 1 ] && rm -f "$ZIP_FILE"
echo "Listo. Abre Forge 1.12.2 y entra a mc.alxtech.space"
