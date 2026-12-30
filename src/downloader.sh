#!/usr/bin/env bash
# Download module supporting curl (primary) and wget (fallback)

# Download a URL to an output file using curl
_download_with_curl() {
    local url="$1"
    local dest="$2"
    local timeout="${3:-30}"

    curl --fail --location --silent --show-error \
        --connect-timeout "$timeout" \
        --max-time "$((timeout * 3))" \
        --retry 2 --retry-delay 1 \
        --user-agent "imgdl/1.0" \
        --output "$dest" \
        "$url"
}

# Download a URL to an output file using wget
_download_with_wget() {
    local url="$1"
    local dest="$2"
    local timeout="${3:-30}"

    wget --quiet \
        --timeout="$timeout" \
        --tries=2 \
        --user-agent="imgdl/1.0" \
        --output-document="$dest" \
        "$url"
}

# Download image from URL to destination path.
# Arguments:
#   $1 - URL
#   $2 - Destination file path
#   $3 - Preferred tool: "auto" | "curl" | "wget"
#   $4 - Allow fallback to alternate tool when mode is "auto" (true/false)
#   $5 - Timeout in seconds (default: 30)
download_image() {
    local url="$1"
    local dest="$2"
    local tool="${3:-auto}"
    local allow_fallback="${4:-true}"
    local timeout="${5:-30}"

    local primary secondary
    case "$tool" in
        curl)
            primary="curl"
            secondary=""
            ;;
        wget)
            primary="wget"
            secondary=""
            ;;
        auto)
            if has_cmd curl; then
                primary="curl"
                has_cmd wget && secondary="wget" || secondary=""
            elif has_cmd wget; then
                primary="wget"
                secondary=""
            else
                log_err "Tidak ada downloader yang tersedia (curl/wget)."
                return 1
            fi
            ;;
        *)
            log_err "Tool tidak dikenal: $tool"
            return 1
            ;;
    esac

    log_info "Mengunduh dengan $primary: $url"
    if "_download_with_${primary}" "$url" "$dest" "$timeout"; then
        if [[ -s "$dest" ]]; then
            return 0
        fi
    fi

    rm -f "$dest"

    if [[ "$allow_fallback" == "true" && -n "$secondary" ]]; then
        log_warn "$primary gagal, mencoba alternatif dengan $secondary..."
        if "_download_with_${secondary}" "$url" "$dest" "$timeout"; then
            if [[ -s "$dest" ]]; then
                return 0
            fi
        fi
        rm -f "$dest"
    fi

    log_err "Gagal mengunduh: $url"
    return 1
}
