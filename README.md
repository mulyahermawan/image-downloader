<div align="center">

# 🖼️ image-downloader (`imgdl`)

**CLI berbasis Bash untuk mengunduh gambar menggunakan `curl` / `wget` dan otomatis mengonversinya ke format `.webp`.**

<p>
  <img src="https://img.shields.io/badge/version-1.0.0-blue?style=for-the-badge" alt="Version 1.0.0" />
  <img src="https://img.shields.io/badge/shell-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white" alt="Bash" />
  <img src="https://img.shields.io/badge/output-.webp-FF6F00?style=for-the-badge" alt="WebP Output" />
  <img src="https://img.shields.io/badge/license-MIT-yellow?style=for-the-badge" alt="MIT License" />
</p>

<p>
  <img src="https://img.shields.io/badge/curl-073551?style=flat-square&logo=curl&logoColor=white" alt="curl" />
  <img src="https://img.shields.io/badge/wget-2C3E50?style=flat-square" alt="wget" />
  <img src="https://img.shields.io/badge/cwebp-libwebp-00ADD8?style=flat-square" alt="cwebp" />
  <img src="https://img.shields.io/badge/ImageMagick-magick%20%7C%20convert-6A5ACD?style=flat-square" alt="ImageMagick" />
  <img src="https://img.shields.io/badge/FFmpeg-007808?style=flat-square&logo=ffmpeg&logoColor=white" alt="FFmpeg" />
</p>

<p>
  <img src="https://img.shields.io/badge/Termux-Android-000000?style=flat-square&logo=android&logoColor=3DDC84" alt="Termux" />
  <img src="https://img.shields.io/badge/Linux-FCC624?style=flat-square&logo=linux&logoColor=black" alt="Linux" />
  <img src="https://img.shields.io/badge/macOS-000000?style=flat-square&logo=apple&logoColor=white" alt="macOS" />
</p>

</div>

---

## ✨ Fitur

- 🚀 **Smart Downloader** — Menggunakan `curl` sebagai downloader utama dengan fallback otomatis ke `wget` jika gagal (bisa dipilih manual lewat `-t curl` / `-t wget`).
- 🔄 **Auto WebP Conversion** — Mengonversi gambar hasil unduhan ke `.webp` secara otomatis.
- 🧰 **Multi-Konverter** — Mendeteksi konverter WebP terbaik yang tersedia: `cwebp` (prioritas utama), `magick`, `convert`, atau `ffmpeg`.
- 📦 **Batch Mode** — Mendukung single URL, multiple URL, atau daftar URL dari file `.txt`.
- 🛡️ **Validasi Gambar** — Memastikan file yang diunduh benar-benar gambar (bukan halaman HTML/error).
- 🎚️ **Kontrol Kualitas & Backup** — Atur kualitas kompresi WebP (`-q`) dan simpan file asli (`-k` / `--keep-original`).
- 🚫 **Anti-Overwrite** — Penamaan otomatis menghindari file bentrok (`nama_1.webp`, `nama_2.webp`, dst.).

---

## 📋 Dependensi

Minimal satu **downloader** dan satu **konverter WebP**:

| Kategori | Paket | Status |
|---|---|---|
| **Downloader** | `curl` atau `wget` | ![Required](https://img.shields.io/badge/status-Wajib-red?style=flat-square) |
| **Konverter WebP** | `cwebp` (`libwebp`) / `imagemagick` / `ffmpeg` | ![Required](https://img.shields.io/badge/status-Wajib-red?style=flat-square) |
| **Validasi MIME** | `file` | ![Optional](https://img.shields.io/badge/status-Opsional-blue?style=flat-square) |

---

## ⚡ Instalasi

### 1. Instalasi Otomatis (Disarankan)

Gunakan script [install.sh](install.sh) untuk mengecek dan memasang dependensi secara otomatis. Mendukung **Termux (`pkg`)**, **`apt`**, **`dnf`**, **`pacman`**, **`apk`**, dan **`brew`**:

```bash
chmod +x install.sh
./install.sh --check       # hanya cek status dependensi
./install.sh               # pasang dependensi yang kurang
./install.sh -y --link     # pasang otomatis & buat symlink global 'imgdl'
```

> [!TIP]
> Gunakan opsi `--link` agar perintah `imgdl` bisa dijalankan langsung dari direktori mana saja.

### 2. Instalasi Manual

<p>
  <img src="https://img.shields.io/badge/Termux-000000?style=flat-square&logo=android&logoColor=3DDC84" alt="Termux" />
</p>

```bash
pkg install curl wget libwebp file
```

<p>
  <img src="https://img.shields.io/badge/Ubuntu%20%2F%20Debian-E95420?style=flat-square&logo=ubuntu&logoColor=white" alt="Ubuntu/Debian" />
</p>

```bash
sudo apt install curl wget webp file
```

<p>
  <img src="https://img.shields.io/badge/macOS-Homebrew-FBB040?style=flat-square&logo=homebrew&logoColor=black" alt="macOS Homebrew" />
</p>

```bash
brew install curl wget webp
```

---

## 🚀 Penggunaan

```bash
# Beri izin eksekusi (sekali saja)
chmod +x bin/imgdl tests/test_imgdl.sh

# Download satu gambar
./bin/imgdl https://example.com/photo.jpg

# Download beberapa gambar ke folder tertentu
./bin/imgdl -u https://example.com/a.png -u https://example.com/b.jpg -o ./images

# Batch download dari file (lihat contoh di examples/urls.txt.example)
./bin/imgdl -f examples/urls.txt.example -q 85

# Paksa menggunakan wget
./bin/imgdl -t wget https://example.com/banner.png

# Simpan file asli sekaligus hasil .webp
./bin/imgdl -k https://example.com/photo.jpg
```

> [!NOTE]
> Jika kamu sudah menjalankan `./install.sh -y --link`, ganti `./bin/imgdl` dengan `imgdl`.

---

## 🛠️ Opsi CLI

| Opsi | Deskripsi | Default |
|---|---|---|
| `-u, --url <URL>` | URL gambar yang akan diunduh (bisa diulang) | `-` |
| `-f, --file <FILE>` | File teks berisi daftar URL | `-` |
| `-o, --output <DIR>` | Direktori output | `./downloads` |
| `-t, --tool <TOOL>` | Tool download: `auto`, `curl`, atau `wget` | `auto` |
| `-q, --quality <1-100>` | Kualitas kompresi WebP | `80` |
| `-k, --keep-original` | Simpan file asli setelah konversi | `false` |
| `--timeout <DETIK>` | Batas waktu koneksi | `30` |
| `-v, --version` | Tampilkan versi | `-` |
| `-h, --help` | Tampilkan bantuan | `-` |

---

## 📂 Struktur Project

```text
image-downloader/
├── bin/
│   └── imgdl                 # Entrypoint CLI utama
├── examples/
│   └── urls.txt.example      # Contoh file batch URL untuk opsi -f
├── src/
│   ├── converter.sh          # Modul konversi ke .webp
│   ├── downloader.sh         # Modul download (curl & wget)
│   └── utils.sh              # Helper logging & validasi
├── tests/
│   └── test_imgdl.sh         # Tes dasar CLI & fungsi utility
├── downloads/                # Folder hasil download (diabaikan git)
├── install.sh                # Script cek & install dependensi otomatis
├── .gitignore
├── LICENSE
└── README.md
```

---

## 🧪 Menjalankan Tes

```bash
./tests/test_imgdl.sh
```

---

## 📄 Lisensi

<p>
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge" alt="MIT License" />
  </a>
</p>

Dirilis di bawah lisensi [MIT](LICENSE).
