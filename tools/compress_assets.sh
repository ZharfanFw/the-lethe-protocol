#!/usr/bin/env bash
# ==============================================================================
# Asset Compression Tool - The Lethe Protocol
# ==============================================================================
# Script untuk mengompresi aset audio (BGM/SFX -> Ogg Vorbis) dan gambar
# cutscene (PNG/JPG -> JPEG terkompresi) sesuai pipeline Pemrosesan Data Digital.
#
# Prasyarat:
#   - ffmpeg (dengan libvorbis)
#   - imagemagick (magick / convert)
#
# Penggunaan:
#   ./tools/compress_assets.sh --dry-run    # Simulasi tanpa mengubah file
#   ./tools/compress_assets.sh --audio      # Kompresi audio saja
#   ./tools/compress_assets.sh --images     # Kompresi gambar cutscene saja
#   ./tools/compress_assets.sh --all        # Kompresi semua aset
# ==============================================================================

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AUDIO_DIR="$ROOT_DIR/godot/assets/audio"
CUTSCENE_DIR="$ROOT_DIR/godot/assets/cutscenes"

DRY_RUN=false
DO_AUDIO=false
DO_IMAGES=false

# Parameter kompresi
OGG_QUALITY=4       # libvorbis VBR quality (0-10, 4 ≈ ~128 kbps, lossy)
JPG_QUALITY=82      # JPEG quality (1-100, lossy, strip metadata)

usage() {
    grep '^#' "$0" | sed 's/^# \{0,1\}//'
    exit 0
}

log() {
    echo "[compress_assets] $*"
}

check_deps() {
    if $DO_AUDIO && ! command -v ffmpeg >/dev/null 2>&1; then
        echo "Error: ffmpeg tidak ditemukan. Install terlebih dahulu." >&2
        exit 1
    fi
    if $DO_IMAGES && ! command -v magick >/dev/null 2>&1 && ! command -v convert >/dev/null 2>&1; then
        echo "Error: ImageMagick (magick/convert) tidak ditemukan." >&2
        exit 1
    fi
}

compress_audio() {
    log "Memulai kompresi audio di $AUDIO_DIR (Ogg Vorbis, q=$OGG_QUALITY)..."
    local count=0
    while IFS= read -r -d '' file; do
        local out="${file%.*}.ogg"
        if $DRY_RUN; then
            log "[DRY-RUN] ffmpeg -y -i \"$file\" -c:a libvorbis -q:a $OGG_QUALITY \"$out\""
        else
            ffmpeg -y -loglevel error -i "$file" -c:a libvorbis -q:a "$OGG_QUALITY" "$out"
            log "OK: $(basename "$file") -> $(basename "$out")"
        fi
        ((count++)) || true
    done < <(find "$AUDIO_DIR" -type f \( -iname "*.wav" -o -iname "*.mp3" \) -print0)

    if [[ $count -eq 0 ]]; then
        log "Tidak ada file .wav/.mp3 mentah yang perlu dikonversi (semua sudah .ogg)."
    fi
}

compress_images() {
    local im_cmd="magick"
    if ! command -v magick >/dev/null 2>&1; then
        im_cmd="convert"
    fi

    log "Memulai kompresi gambar cutscene di $CUTSCENE_DIR (JPEG, quality=$JPG_QUALITY%, strip metadata)..."
    local count=0
    while IFS= read -r -d '' file; do
        local out="${file%.*}.jpg"
        local tmp="${file%.*}.tmp.jpg"
        if $DRY_RUN; then
            log "[DRY-RUN] $im_cmd \"$file\" -strip -quality $JPG_QUALITY \"$out\""
        else
            $im_cmd "$file" -strip -quality "$JPG_QUALITY" "$tmp"
            mv "$tmp" "$out"
            log "OK: $(basename "$file") -> $(basename "$out")"
        fi
        ((count++)) || true
    done < <(find "$CUTSCENE_DIR" -type f \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" \) -print0)

    log "Selesai memproses $count gambar cutscene."
}

if [[ $# -eq 0 ]]; then
    usage
fi

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --audio)   DO_AUDIO=true ;;
        --images)  DO_IMAGES=true ;;
        --all)     DO_AUDIO=true; DO_IMAGES=true ;;
        -h|--help) usage ;;
        *)
            echo "Argumen tidak dikenal: $arg" >&2
            usage
            ;;
    esac
done

check_deps
$DO_AUDIO && compress_audio
$DO_IMAGES && compress_images
log "Selesai."
