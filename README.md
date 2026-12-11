# AI Nocticode — Release

> **Biner rilis resmi AI Nocticode** — build self-contained per platform, tanpa perlu meng-clone source.
> Dibagikan untuk siapa saja yang ingin menjalankan AI Nocticode tanpa instalasi Node / tanpa build dari source.

## 📦 Cara Mendapatkan

Unduh biner sesuai sistem operasi kamu dari halaman **[Releases](../../releases)**

| Platform | Biner |
|---|---|
| macOS (Intel) | `nocticode-darwin-x64` |
| macOS (Apple Silicon) | `nocticode-darwin-arm64` |
| Windows (x64) | `nocticode-windows-x64.exe` |
| Linux (x64) | `nocticode-linux-x64` |

## 🖥️ Cara Menjalankan

1. Unduh biner yang sesuai OS kamu dari Release.
2. Beri izin eksekusi (macOS/Linux):
   ```bash
   chmod +x nocticode-darwin-x64   # atau nama biner kamu
   ```
   > Windows: cukup jalankan `nocticode-windows-x64.exe` (abaikan SmartScreen jika muncul).
3. Jalankan:
   ```bash
   ./nocticode-darwin-x64
   ```
   > Windows: double-click `nocticode-windows-x64.exe` atau dari terminal `nocticode-windows-x64.exe`.

## ⚙️ Konfigurasi & Data

Saat pertama kali dijalankan, AI Nocticode akan otomatis membuat folder runtime di:

```
~/.nocticode/   (config, memory, workspace)
```

Semua data pengguna (konfigurasi, memory, workspace) disimpan **lokal** di folder tersebut — tidak ikut menyebar ke mana pun.

## 📄 Changelog

Lihat [CHANGELOG.md](CHANGELOG.md) untuk catatan tiap versi.

---

## 🛠️ Untuk Maintainer (bukan pengguna akhir)

Proses build & rilis dijelaskan di [release-guide.md](release-guide.md).