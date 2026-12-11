# Panduan Rilis — AI Nocticode

Panduan ini untuk **maintainer** yang akan membangun & mempublikasikan rilis AI Nocticode.
Biner diunggah lewat **GitHub Releases** (bukan commit ke git) agar repo ringan dan pengguna mudah mengunduh per versi.

---

## Prasyarat

- Repo source: `ai-nocticode` (dengan Bun terinstall).
- Rekening GitHub dengan akses ke repo `ai-nocticode-release`.

## Alur Rilis

### 1. Build biner dari source

Dari folder repo source `ai-nocticode`:

```bash
bun scripts/build-bundle.ts
```

Script menghasilkan 4 executable native di folder `dist/`:
- `dist/nocticode-darwin-x64`
- `dist/nocticode-darwin-arm64`
- `dist/nocticode-windows-x64.exe`
- `dist/nocticode-linux-x64`

> Catatan: `bun build --compile` menghasilkan biner untuk **platform tempat build dijalankan**.
> Untuk menghasilkan semua 4 target sekaligus, jalankan build di mesin/CI yang mendukung cross-compile
> (atau build per-platform pada masing-masing OS). Detail lihat `scripts/build-bundle.ts` di repo source.

### 2. Salin biner ke folder `bin/`

```bash
# contoh (sesuaikan path)
cp dist/nocticode-darwin-x64        ../ai-nocticode-release/bin/
cp dist/nocticode-darwin-arm64      ../ai-nocticode-release/bin/
cp dist/nocticode-windows-x64.exe   ../ai-nocticode-release/bin/
cp dist/nocticode-linux-x64         ../ai-nocticode-release/bin/
```

### 3. Tandai versi dengan Git tag

```bash
cd ../ai-nocticode-release
git tag v0.1.0
git push origin v0.1.0
```

> Pastikan ikut update `CHANGELOG.md` (pindahkan entri `Unreleased` -> versi) dan `git commit` dahulu.

### 4. Buat GitHub Release + unggah biner

**Lewat CLI `gh` (recommended):**

```bash
cd ../ai-nocticode-release
gh release create v0.1.0 \
  bin/nocticode-darwin-x64 \
  bin/nocticode-darwin-arm64 \
  bin/nocticode-windows-x64.exe \
  bin/nocticode-linux-x64 \
  --title "v0.1.0" \
  --notes "Catatan rilis..." 
```

**Lewat Web UI:**
1. GitHub → repo `ai-nocticode-release` → **Releases** → **Draft a new release**.
2. Pilih tag `v0.1.0`, isi judul & catatan.
3. Upload keempat biner dari folder `bin/`.
4. **Publish release**.

---

## Versi

Ikuti [Semantic Versioning](https://semver.org/lang/id/):

- **MAJOR** — perubahan tidak kompatibel.
- **MINOR** — penambahan fitur mundur-kompatibel.
- **PATCH** — perbaikan bug mundur-kompatibel.