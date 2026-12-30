#!/usr/bin/env bash
# Installer & dependency checker for image-downloader (imgdl)

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMGDL_BIN="${SCRIPT_DIR}/bin/imgdl"

CHECK_ONLY=false
DO_LINK=false
ASSUME_YES=false

usage() {
    cat <<EOF
install.sh - Pemeriksa & installer dependensi untuk imgdl

Penggunaan:
  ./install.sh [OPSI]

Opsi:
  --check      Hanya cek status dependensi tanpa memasang apa pun
  --link       Buat symlink 'imgdl' ke direktori bin agar bisa dijalankan global
               (Termux: \$PREFIX/bin, Linux/macOS: ~/.local/bin)
  -y, --yes    Lanjutkan instalasi tanpa konfirmasi
  -h, --help   Tampilkan bantuan ini

Contoh:
  ./install.sh
  ./install.sh --check
  ./install.sh -y --link
EOF
}

log_info() { printf "[INFO] %s\n" "$*"; }
log_ok()   { printf "[OK]   %s\n" "$*"; }
log_warn() { printf "[WARN] %s\n" "$*" >&2; }
log_err()  { printf "[ERR]  %s\n" "$*" >&2; }

has_cmd() { command -v "$1" >/dev/null 2>&1; }

while [[ $# -gt 0 ]]; do
    case "$1" in
        --check)    CHECK_ONLY=true; shift ;;
        --link)     DO_LINK=true; shift ;;
        -y|--yes)   ASSUME_YES=true; shift ;;
        -h|--help)  usage; exit 0 ;;
        *)
            log_err "Opsi tidak dikenal: $1"
            usage >&2
            exit 1
            ;;
    esac
done

detect_pkg_manager() {
    if has_cmd pkg && [[ -n "${PREFIX:-}" && "$PREFIX" == *com.termux* ]]; then
        PKG_MGR="termux"
    elif has_cmd apt-get; then
        PKG_MGR="apt"
    elif has_cmd dnf; then
        PKG_MGR="dnf"
    elif has_cmd pacman; then
        PKG_MGR="pacman"
    elif has_cmd apk; then
        PKG_MGR="apk"
    elif has_cmd brew; then
        PKG_MGR="brew"
    else
        PKG_MGR="unknown"
    fi
}

# Map logical package names to distro-specific package names
map_pkg_name() {
    local logical="$1"
    case "$logical" in
        webp)
            case "$PKG_MGR" in
                termux|pacman|brew) printf 'libwebp' ;;
                dnf)                printf 'libwebp-tools' ;;
                apk)                printf 'libwebp-tools' ;;
                *)                  printf 'webp' ;;
            esac
            ;;
        *)
            printf '%s' "$logical"
            ;;
    esac
}

run_install() {
    local pkgs=("$@")
    local sudo_cmd=""

    if [[ "$PKG_MGR" != "termux" && "$PKG_MGR" != "brew" && "$(id -u)" -ne 0 ]]; then
        if has_cmd sudo; then
            sudo_cmd="sudo"
        else
            log_err "Memerlukan hak akses root atau 'sudo' untuk memasang paket."
            return 1
        fi
    fi

    case "$PKG_MGR" in
        termux)
            pkg install -y "${pkgs[@]}"
            ;;
        apt)
            $sudo_cmd apt-get update && $sudo_cmd apt-get install -y "${pkgs[@]}"
            ;;
        dnf)
            $sudo_cmd dnf install -y "${pkgs[@]}"
            ;;
        pacman)
            $sudo_cmd pacman -Sy --noconfirm "${pkgs[@]}"
            ;;
        apk)
            $sudo_cmd apk add "${pkgs[@]}"
            ;;
        brew)
            brew install "${pkgs[@]}"
            ;;
        *)
            log_err "Package manager tidak dikenali. Silakan install manual: ${pkgs[*]}"
            return 1
            ;;
    esac
}

create_symlink() {
    local target_dir
    if [[ -n "${PREFIX:-}" && "$PREFIX" == *com.termux* ]]; then
        target_dir="${PREFIX}/bin"
    else
        target_dir="${HOME}/.local/bin"
    fi

    mkdir -p "$target_dir" || {
        log_err "Gagal membuat direktori: $target_dir"
        return 1
    }

    ln -sf "$IMGDL_BIN" "${target_dir}/imgdl" || {
        log_err "Gagal membuat symlink di ${target_dir}/imgdl"
        return 1
    }

    log_ok "Symlink dibuat: ${target_dir}/imgdl -> ${IMGDL_BIN}"

    if [[ ":${PATH}:" != *":${target_dir}:"* ]]; then
        log_warn "${target_dir} belum ada di PATH. Tambahkan ke ~/.bashrc atau ~/.zshrc:"
        printf '  export PATH="%s:$PATH"\n' "$target_dir"
    fi
}

main() {
    chmod +x "$IMGDL_BIN" "${SCRIPT_DIR}/tests/test_imgdl.sh" 2>/dev/null || true

    detect_pkg_manager
    log_info "Package manager terdeteksi: $PKG_MGR"
    echo ""

    local missing_pkgs=()

    # Downloaders
    if has_cmd curl; then
        log_ok "curl      : terpasang ($(command -v curl))"
    else
        log_warn "curl      : belum terpasang (downloader utama)"
        missing_pkgs+=("$(map_pkg_name curl)")
    fi

    if has_cmd wget; then
        log_ok "wget      : terpasang ($(command -v wget))"
    else
        log_warn "wget      : belum terpasang (downloader alternatif)"
        missing_pkgs+=("$(map_pkg_name wget)")
    fi

    # WebP converter
    if has_cmd cwebp; then
        log_ok "cwebp     : terpasang ($(command -v cwebp))"
    elif has_cmd magick; then
        log_ok "magick    : terpasang ($(command -v magick)) [cwebp disarankan]"
    elif has_cmd convert; then
        log_ok "convert   : terpasang ($(command -v convert)) [cwebp disarankan]"
    elif has_cmd ffmpeg; then
        log_ok "ffmpeg    : terpasang ($(command -v ffmpeg)) [cwebp disarankan]"
    else
        log_warn "cwebp     : belum terpasang (konverter WebP wajib)"
        missing_pkgs+=("$(map_pkg_name webp)")
    fi

    # Optional MIME checker
    if has_cmd file; then
        log_ok "file      : terpasang ($(command -v file))"
    else
        log_warn "file      : belum terpasang (opsional, untuk validasi tipe gambar)"
        missing_pkgs+=("$(map_pkg_name file)")
    fi

    echo ""

    if [[ ${#missing_pkgs[@]} -eq 0 ]]; then
        log_ok "Semua dependensi sudah lengkap!"
    elif [[ "$CHECK_ONLY" == "true" ]]; then
        log_warn "Paket yang perlu dipasang: ${missing_pkgs[*]}"
        log_info "Jalankan './install.sh' untuk memasangnya secara otomatis."
        exit 1
    else
        log_info "Paket yang akan dipasang: ${missing_pkgs[*]}"
        local proceed="y"
        if [[ "$ASSUME_YES" != "true" ]]; then
            read -r -p "Lanjutkan instalasi? [Y/n] " answer
            case "${answer:-y}" in
                [Yy]|[Yy][Ee][Ss]) proceed="y" ;;
                *) proceed="n" ;;
            esac
        fi

        if [[ "$proceed" == "y" ]]; then
            run_install "${missing_pkgs[@]}" || exit 1
            echo ""
            log_ok "Instalasi dependensi selesai!"
        else
            log_info "Instalasi dibatalkan oleh pengguna."
            exit 0
        fi
    fi

    if [[ "$DO_LINK" == "true" ]]; then
        echo ""
        create_symlink
    elif [[ "$CHECK_ONLY" != "true" ]]; then
        echo ""
        log_info "Tip: Jalankan './install.sh --link' agar perintah 'imgdl' bisa dipanggil dari mana saja."
    fi

    echo ""
    log_info "Cek bantuan CLI: ./bin/imgdl --help"
}

main "$@"
