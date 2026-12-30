#!/usr/bin/env bash
# Logging, validation, and helper utilities for imgdl

# Color codes (disabled when not outputting to a terminal)
if [[ -t 1 ]]; then
    COLOR_RESET="\033[0m"
    COLOR_INFO="\033[1;34m"
    COLOR_OK="\033[1;32m"
    COLOR_WARN="\033[1;33m"
    COLOR_ERR="\033[1;31m"
else
    COLOR_RESET=""
    COLOR_INFO=""
    COLOR_OK=""
    COLOR_WARN=""
    COLOR_ERR=""
fi

log_info() {
    printf "${COLOR_INFO}[INFO]${COLOR_RESET} %s\n" "$*"
}

log_ok() {
    printf "${COLOR_OK}[OK]${COLOR_RESET} %s\n" "$*"
}

log_warn() {
    printf "${COLOR_WARN}[WARN]${COLOR_RESET} %s\n" "$*" >&2
}

log_err() {
    printf "${COLOR_ERR}[ERROR]${COLOR_RESET} %s\n" "$*" >&2
}

# Check whether a command exists in PATH
has_cmd() {
    command -v "$1" >/dev/null 2>&1
}

# Detect available download tool based on user preference
# Sets DOWNLOAD_TOOL to "curl" or "wget"
detect_downloader() {
    local preferred="${1:-auto}"

    case "$preferred" in
        curl)
            if has_cmd curl; then
                DOWNLOAD_TOOL="curl"
            else
                log_err "curl tidak ditemukan."
                return 1
            fi
            ;;
        wget)
            if has_cmd wget; then
                DOWNLOAD_TOOL="wget"
            else
                log_err "wget tidak ditemukan."
                return 1
            fi
            ;;
        auto)
            if has_cmd curl; then
                DOWNLOAD_TOOL="curl"
            elif has_cmd wget; then
                DOWNLOAD_TOOL="wget"
            else
                log_err "Tidak ditemukan downloader. Install curl atau wget terlebih dahulu."
                return 1
            fi
            ;;
        *)
            log_err "Tool download tidak valid: '$preferred' (gunakan: auto, curl, atau wget)"
            return 1
            ;;
    esac

    return 0
}

# Detect available WebP converter
# Priority: cwebp -> magick -> convert -> ffmpeg
# Sets CONVERTER_TOOL
detect_converter() {
    if has_cmd cwebp; then
        CONVERTER_TOOL="cwebp"
    elif has_cmd magick; then
        CONVERTER_TOOL="magick"
    elif has_cmd convert; then
        CONVERTER_TOOL="convert"
    elif has_cmd ffmpeg; then
        CONVERTER_TOOL="ffmpeg"
    else
        CONVERTER_TOOL=""
        log_err "Tidak ditemukan konverter WebP (cwebp, magick, convert, atau ffmpeg)."
        log_info "Install di Termux : pkg install libwebp"
        log_info "Install di Debian : sudo apt install webp"
        log_info "Install di macOS  : brew install webp"
        return 1
    fi
    return 0
}

# Extract a safe filename from a URL (stripping query string & fragment)
filename_from_url() {
    local url="$1"
    local clean="${url%%#*}"
    clean="${clean%%\?*}"
    local base
    base="$(basename "$clean")"

    # Fallback if URL ends with '/' or filename is empty
    if [[ -z "$base" || "$base" == "/" || "$base" == "." || "$base" == ".." ]]; then
        base="image_$(date +%s%N)"
    fi

    # Replace unsafe filesystem characters with underscore
    base="$(printf '%s' "$base" | tr -cd 'A-Za-z0-9._-')"
    if [[ -z "$base" ]]; then
        base="image_$(date +%s%N)"
    fi

    printf '%s' "$base"
}

# Verify that a downloaded file is actually an image
is_image_file() {
    local filepath="$1"

    [[ -s "$filepath" ]] || return 1

    if has_cmd file; then
        local mime
        mime="$(file --brief --mime-type "$filepath" 2>/dev/null)"
        [[ "$mime" == image/* ]] && return 0
        return 1
    fi

    # Fallback extension check if `file` command is unavailable
    local lower
    lower="$(printf '%s' "$filepath" | tr '[:upper:]' '[:lower:]')"
    case "$lower" in
        *.jpg|*.jpeg|*.png|*.gif|*.bmp|*.tiff|*.tif|*.webp|*.avif|*.ico)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

# Check if a file is already in WebP format
is_webp_file() {
    local filepath="$1"

    if has_cmd file; then
        local mime
        mime="$(file --brief --mime-type "$filepath" 2>/dev/null)"
        [[ "$mime" == "image/webp" ]] && return 0
        return 1
    fi

    local lower
    lower="$(printf '%s' "$filepath" | tr '[:upper:]' '[:lower:]')"
    [[ "$lower" == *.webp ]]
}

# Generate a non-colliding file path by appending _1, _2, etc.
unique_path() {
    local path="$1"
    if [[ ! -e "$path" ]]; then
        printf '%s' "$path"
        return 0
    fi

    local dir base ext stem counter
    dir="$(dirname "$path")"
    base="$(basename "$path")"
    if [[ "$base" == *.* ]]; then
        stem="${base%.*}"
        ext=".${base##*.}"
    else
        stem="$base"
        ext=""
    fi

    counter=1
    while [[ -e "${dir}/${stem}_${counter}${ext}" ]]; do
        counter=$((counter + 1))
    done

    printf '%s' "${dir}/${stem}_${counter}${ext}"
}

# Validate URL starts with http:// or https://
is_valid_url() {
    [[ "$1" =~ ^https?://.+ ]]
}
