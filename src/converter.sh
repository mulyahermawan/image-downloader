#!/usr/bin/env bash
# Image-to-WebP conversion module
# Supports: cwebp (preferred), magick, convert, ffmpeg

# Convert an image file to WebP format.
# Arguments:
#   $1 - Input image file path
#   $2 - Output .webp file path
#   $3 - Quality (1-100, default: 80)
#   $4 - Converter tool ("cwebp" | "magick" | "convert" | "ffmpeg")
convert_to_webp() {
    local input="$1"
    local output="$2"
    local quality="${3:-80}"
    local converter="${4:-$CONVERTER_TOOL}"

    if [[ ! -f "$input" ]]; then
        log_err "File input tidak ditemukan: $input"
        return 1
    fi

    if [[ -z "$converter" ]]; then
        log_err "Konverter WebP belum terdeteksi."
        return 1
    fi

    local status=1
    case "$converter" in
        cwebp)
            cwebp -quiet -q "$quality" "$input" -o "$output"
            status=$?
            ;;
        magick)
            magick "$input" -quality "$quality" "$output"
            status=$?
            ;;
        convert)
            convert "$input" -quality "$quality" "$output"
            status=$?
            ;;
        ffmpeg)
            ffmpeg -loglevel error -y -i "$input" -quality "$quality" "$output"
            status=$?
            ;;
        *)
            log_err "Konverter tidak didukung: $converter"
            return 1
            ;;
    esac

    if [[ $status -eq 0 && -s "$output" ]]; then
        return 0
    fi

    rm -f "$output"
    log_err "Gagal mengonversi ke WebP dengan $converter: $input"
    return 1
}
