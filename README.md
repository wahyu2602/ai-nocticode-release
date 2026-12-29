# 🤖 AI Nocticode — Release

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

> **Biner rilis resmi AI Nocticode** — *Semi-Autonomous AI Developer Agent* dalam satu executable, tanpa perlu meng-clone source atau menginstal Node.js.
>
> Unduh sesuai sistem operasi kamu dari halaman **[Releases](../../releases)**.

---

## 🧠 Apa itu AI Nocticode?

**AI Nocticode** adalah **AI Software Engineer Agent** yang tidak hanya memberi saran — ia **berpikir, merencanakan, dan langsung mengeksekusi** perubahan di dalam workspace pengembangan kamu.

Dibangun dengan **filosofi dua peran** agar produktif tanpa kehilangan kendali:

| Peran | Pihak | Tanggung Jawab |
|---|---|---|
| 🏗️ **Architect** | **Kamu** | Mengarahkan arah proyek, meninjau logika, mengelola Git, deployment |
| 🔨 **Builder** | **AI Nocticode** | Eksekusi "pekerjaan berat" — implementasi fitur, berburu bug, riset API, manipulasi filesystem |

---

## ✨ Fitur Unggulan

- **Reasoning & Acting (ReAct)** — Tidak menebak; berpikir → menjalankan tool → mengamati hasil → menyempurnakan pendekatan hingga tujuan tercapai.
- **3 Mode Operasional** — `Chat` (riset & tanya jawab), `Planner` (roadmap & task), `Code` (development & debugging), masing-masing dengan toolset khusus.
- **Self-Evolution (AI Evolution)** — Belajar dari kesalahan sendiri & mengingat preferensi kamu lintas sesi.
- **Memory Tahan Lama** — Long-term memory untuk pengetahuan khusus proyek & profil pengguna.
- **Web Research** — Cari & baca dokumentasi/API secara real-time dari dalam terminal.
- **Project Mapping** — Scan otomatis struktur file & dependensi proyek menjadi peta yang bisa di-query.
- **Structured Testing** — Menjalankan test suite dan mengembalikan verdict pass/fail terstruktur untuk alur **TDD**.
- **Dual-Model Architecture** — Model utama untuk reasoning + model summarizer terpisah untuk kompresi riwayat (hemat token & biaya).
- **Session RAG** — Ingatan antar-session lewat pencarian semantik atas riwayat percakapan.
- **Figma Integration** — Baca file/layout Figma dengan auto-save & cache (refresh + `.memory/figma`), hemat panggilan berulang sambil tetap up-to-date.
- **Cost & Token Tracking** — Memantau penggunaan token dan biaya aktual (USD) per task.
- **Terminal Sandbox** — Eksekusi perintah shell di dalam workspace dengan pelindung perintah berbahaya.
- **Strategis Planning** — Mengorganisir pekerjaan menjadi milestone & fitur, lalu mempromosikannya menjadi task yang bisa dieksekusi.

---

## 🛠️ Toolset (Tangan Si Agent)

| Tool | Fungsi |
|---|---|
| `planner_manager` | Mengelola roadmap strategis — milestone, fitur, promote-to-task |
| `file_manager` | CRUD penuh pada file & folder (Baca, Tulis, Update, Hapus, Cari); error "old data does not match" menyertakan `last_updated` |
| `run_terminal_command` | Menjalankan perintah shell di dalam workspace (sandbox) |
| `figma_file` | Membaca file/layout Figma — hasil di-cache di `.memory/figma` & bisa di-refresh |
| `long_term_memory` | Mengelola pengetahuan tahan lama via pencarian semantik |
| `ai_evolution` | Self-learning — menyimpan pelajaran dari kegagalan tool/koreksi user |
| `task_state` | Pelacakan task kompleks multi-langkah agar tujuan tidak terlupakan |
| `get_date_time_now` | Kesadaran waktu untuk log & operasi sensitif waktu |
| `search_web` | Pencarian web (Bing) — judul, URL, cuplikan |
| `goto_page` | Membuka URL & mengekstrak judul + teks penuh halaman |
| `extract_content` | Mengekstrak konten spesifik dari halaman aktif (opsional CSS selector) |
| `project_mapper` | Scan proyek → peta struktur file & dependensi yang bisa di-query |
| `test_runner` | Menjalankan test & mengembalikan verdict {passed, failed, total, failures, framework, durationMs} |

---

## 🚧 Roadmap

Fitur yang sedang dalam pengembangan (akan datang di rilis berikutnya):

- **Structured Git Tool** — operasi git terstruktur (diff, log, stage, commit, branch) tanpa parsing output mentah.
- **Semantic Code Analysis (LSP-like)** — go-to-definition, find-references, analisis call-graph.
- **Multi-Modal Input** — dukungan gambar/screenshot untuk debugging visual.

---

## 📦 Cara Mendapatkan

### Opsi A — Instalasi otomatis (macOS & Linux)

Unduh & jalankan installer untuk memasang versi **terbaru** (latest) ke `~/.local/bin`:

```bash
curl -fsSL https://github.com/wahyu2602/ai-nocticode-release/releases/latest/download/install.sh | bash
```

Atau unduh installer-nya lalu jalankan secara manual:

```bash
curl -fsSL -o install.sh https://github.com/wahyu2602/ai-nocticode-release/releases/latest/download/install.sh
./install.sh            # versi terbaru (latest)
./install.sh -y         # tanpa konfirmasi
./install.sh --version=0.4.0   # versi spesifik
./install.sh --prefix=/usr/local/bin
./install.sh --uninstall
```

> Installer mendeteksi OS & arsitektur secara otomatis, memasang binary, lalu menyiapkan PATH (`.zshrc`/`.bashrc`) bila perlu. Windows: gunakan **Opsi B**.

### Opsi B — Unduh manual

Unduh biner sesuai sistem operasi kamu dari halaman **[Releases](../../releases)**

| Platform | Biner |
|---|---|
| macOS (Intel) | `nocticode-darwin-x64` |
| macOS (Apple Silicon) | `nocticode-darwin-arm64` |
| Windows (x64) | `nocticode-windows-x64.exe` |
| Linux (x64) | `nocticode-linux-x64` |

## ✅ Verifikasi Checksum

Setiap rilis menyertakan file **`SHA256SUMS`** berisi sidik jari (hash) dari setiap biner, sehingga kamu bisa memastikan file yang kamu unduh **asli, utuh, dan tidak diutak-atik**.

1. Unduh biner kamu **dan** file `SHA256SUMS` dari halaman **[Releases](../../releases)**.
2. Hitung hash file yang kamu unduh:
   ```bash
   shasum -a 256 nocticode-darwin-x64    # macOS/Linux
   sha256sum nocticode-linux-x64         # Linux (alternatif)
   certutil -hashfile nocticode-windows-x64.exe SHA256   # Windows
   ```
3. Bandingkan hasilnya dengan hash yang tercantum di `SHA256SUMS`. **Jika sama persis**, file kamu asli dan aman digunakan.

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

## ⌨️ Opsi CLI

Jalankan biner tanpa argumen untuk masuk ke **interactive mode** (menu setup interaktif).

| Opsi | Deskripsi |
|---|---|
| `--add-project <path>` | Mendaftarkan folder project dengan membuat symlink ke dalam workspace. Path di dalam workspace & nama project yang sudah ada akan ditolak. |
| `--add-project=<path>` | Sama seperti di atas, menggunakan sintaks `=`. |
| `--version`, `-v` | Menampilkan versi saat ini lalu keluar. |
| `--help`, `-h` | Menampilkan pesan bantuan (usage & semua opsi) lalu keluar. |

Contoh:
```bash
./nocticode --version
# nocticode 0.3.0

./nocticode --help
./nocticode --add-project /path/ke/project
```

## ⚙️ Konfigurasi & Data

Saat pertama kali dijalankan, AI Nocticode akan otomatis membuat folder runtime di:

```
~/.nocticode/   (config, memory, workspace)
```

Semua data pengguna (konfigurasi, memory, workspace) disimpan **lokal** di folder tersebut — tidak ikut menyebar ke mana pun. Kamu akan dipandu untuk mengonfigurasi provider AI (API key, base URL, model, token) pada first-run.

---

## 📖 Panduan Penggunaan — Alur Kerja ala Developer

> Disusun berdasarkan pengalaman langsung developer AI Nocticode. Panduan ini menjelaskan alur kerja nyata sehari-hari: model AI yang digunakan, siklus 3 mode, cara menambahkan knowledge, dan lapisan memory.

### 🧠 Model AI

AI Nocticode berjalan di atas **3 model dengan peran berbeda**. Contoh stack di bawah ini memakai provider OpenRouter — hanyalah **contoh**, bukan persyaratan wajib. Kamu bebas memilih provider/model apa pun, dikonfigurasi saat first-run setup.

| Peran | Model | Fungsi |
|---|---|---|
| Model Inti | `deepseek/deepseek-v4-flash-0731` | Otak utama untuk reasoning & eksekusi task |
| Model Summarize | `deepseek/deepseek-v4.1-flash` | Merangkum/mengompresi riwayat percakapan (hemat token & biaya) |
| Model Embedded | `openai/text-embedding-3-small` | Mengubah teks menjadi vektor untuk pencarian semantik (RAG & memory) |

### 🔄 Alur Kerja 3 Mode

Terdapat 3 mode yang saling berhubungan dalam satu siklus kerja:

1. **Chat** — Diskusi di tahap awal atau sekadar tanya jawab (tools: RAG, Long-Term-Memory, Web Search).
2. **Planner** — Menyusun rencana project. Planner yang dibuat AI dan sudah kamu sepakati di-promote satu per satu — satu Feature per Milestone — menjadi task Active. Ketika sudah ada 1 task Active, kamu bisa switch ke Mode Code untuk eksekusi.
3. **Code** — Mengeksekusi task Active. Setelah selesai dan AI melapor, switch kembali ke Mode Planner agar AI menandai task tersebut **Completed**, lalu AI akan promote 1 task berikutnya — begitu seterusnya sampai seluruh Feature di dalam Milestone selesai.

> **Catatan penting:** mode switching dilakukan oleh **kamu** (user) — AI tidak bisa pindah mode sendiri. Kendali penuh ada di tanganmu (Human-in-the-loop).

### 📚 Menambah Knowledge

Tiga cara menambahkan knowledge ke AI Nocticode:

1. **Pakai file PRD.md (paling hemat)** — Jika projectmu sudah punya PRD.md, minta AI membacanya, merangkum isinya, lalu menyimpannya ke long-term-memory. Jika belum punya, minta AI membuatkannya terlebih dahulu.
2. **Scan project (tanpa PRD.md)** — Cukup minta AI scan project lalu simpan pengetahuan tersebut ke long-term-memory. Catatan: scan project membutuhkan token AI yang lumayan besar (biaya API, tergantung kompleksitas project) — bukan beban pada performa komputer.
3. **Folder knowledge sendiri** — Buat folder knowledge berisi file-file pengetahuan, daftarkan dengan `--add-project <folder>`, minta AI membacanya, lalu minta simpan ke long-term-memory.

> **Tips hemat token:** minta AI menyimpan pengetahuan struktur project secara berkala setiap kali mengerjakan project-mu, lalu perbarui berkala — daripada scan penuh setiap saat.

### 🗃️ Lapisan Memory

AI Nocticode memiliki **3 lapisan memory** yang bisa dipakai di room session mana pun:

| Lapisan | Fungsi |
|---|---|
| **Long-term-memory** | Pengetahuan yang bisa di-search AI atau auto-inject sesuai keyword di prompt |
| **AI Evolution** | Catatan kesalahan AI agar tidak terulang — prioritas HIGH selalu dibawa ke message history |
| **Session RAG** | History chat yang di-embed untuk pencarian semantik percakapan (di Mode Chat) |

---

## 🗑️ Uninstall

Untuk **menghapus AI Nocticode secara bersih** dari sistem kamu:

> Jika kamu memasang via **install.sh**, cukup jalankan:
> ```bash
> ./install.sh --uninstall
> ```
> Ini akan menghapus biner dan menanyakan apakah data `~/.nocticode/` ikut dihapus.

**Cara manual:**

1. **Hapus biner** yang kamu unduh/pindahkan:
   ```bash
   rm /path/ke/nocticode
   ```
   > Jika dipasang global: `rm $(which nocticode)`

2. **Hapus semua data runtime** (konfigurasi, memory, workspace, backup):
   ```bash
   rm -rf ~/.nocticode/
   ```
   > ⚠️ Ini menghapus **semua** konfigurasi, memory, dan project workspace yang terdaftar. Jika kamu hanya ingin berhenti memakai tapi tetap menyimpan datanya, cukup hapus **biner saja** dan biarkan `~/.nocticode/` tetap ada.

---

## 📄 Changelog

Lihat [CHANGELOG.md](CHANGELOG.md) untuk catatan tiap versi.