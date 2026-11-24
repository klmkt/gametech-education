# Kontrak Kolaborasi Tim: Wonderland: Blok Ajaib

Dokumen ini adalah kesepakatan kerja tim untuk membuat game utama sesuai GDD, dari Minggu 15 November sampai rilis Selasa 1 Desember 2026.
Isinya: siapa memegang apa, cara memakai Git, dan aturan supaya 6 orang bisa bekerja bersamaan tanpa saling menimpa pekerjaan.

Setiap anggota membaca dokumen ini sebelum commit pertama. Perubahan pada kontrak ini dibahas bersama dan masuk lewat Pull Request.

## 1. Tujuan bersama

Game selesai jika semua butir ini terpenuhi (dari GDD, bagian "Selesai berarti"):

- Berjalan di HP RAM 2 GB lewat peramban (build Web di itch.io), landscape.
- 6 level (18 soal) bisa dimainkan sampai layar tamat.
- Kunci setiap soal sudah dicek, termasuk semua kemungkinan angka acak.
- Halaman itch.io memuat keterangan bahwa game tidak berafiliasi dengan Kemendikdasmen atau Pusmendik dan bukan soal TKA resmi.
- Offline setelah dimuat; tanpa login, iklan, analitik, atau data pribadi anak.

## 2. Peran dan tanggung jawab

| Peran | Tanggung jawab utama | Yang dipegang di repo |
|-------|----------------------|------------------------|
| **Programmer 1** (logika inti) | SoalData, SoalDB, angka acak, Interpreter, cek jawaban dengan `Expression`, hint dan bintang, uji semua soal | `core/`, `autoload/soal_db.gd`, `tests/` |
| **Programmer 2** (UI dan input) | Palet, ruang susun, seret blok dan tombol +/-, panel soal dan sorotan kalimat, Menu, Peta, Hasil, Tamat, Putar HP-mu, tutorial Mimo level 1 | `scenes/layar_soal/`, `scenes/layar/` |
| **Programmer 3** (panggung dan sistem) | Panggung dan Tween, mode kartu, simpan progres, SFX, ekspor Web, uji di HP, unggah itch.io | `scenes/panggung/`, `scenes/mode_kartu/`, `autoload/game_state.gd`, `project.godot`, `export_presets.cfg` |
| **UI/UX designer** | Wireframe, Godot Theme, tata letak semua layar, logo, memilih SFX, mengisi SoalData, teks Mimo dan petunjuk, halaman itch.io | `ui/theme/`, `data/soal/`, `assets/audio/`, `assets/fonts/`, `docs/ux/` |
| **2D artist** | Latar, objek soal, wadah, Mimo, Jam Teh Raksasa, efek, sampul itch.io | `assets/art/` |
| **Koordinator** | Menulis 12 soal Matematika dan 2 teks bacaan (6 butir), mencocokkan kompetensi dengan PDF resmi, playtest, daftar kredit, meninjau dan menggabungkan PR | `docs/soal/`, `CREDITS.md`, pengelola `main` |

**Pemilik** sebuah folder adalah orang yang meninjau setiap perubahan di folder itu. Orang lain boleh mengusulkan perubahan, tetapi lewat PR yang disetujui pemiliknya.

## 3. Struktur folder

```
autoload/          GameState (P3), SoalDB (P1)
core/              soal_data.gd, interpreter.gd, pengecek jawaban (P1)
scenes/
  layar_soal/      LayarSoal.tscn: panel soal, palet, ruang susun (P2)
  panggung/        Panggung.tscn dan wadah (P3)
  mode_kartu/      ModeKartu.tscn: teks gulir, kartu, slot (P3)
  layar/           Menu, Peta, Hasil, Tamat, Putar HP-mu (P2)
ui/theme/          Godot Theme dan komponen (UI/UX)
data/soal/         Satu file SoalData .tres per soal, mis. M-04-01.tres (UI/UX)
assets/
  art/             PNG hasil ekspor (Artist)
  audio/sfx/       6 SFX CC0 (UI/UX memilih, P3 memasang)
  fonts/           Font sans-serif berlisensi terbuka (UI/UX)
tests/             Scene tes atau GUT (P1)
docs/
  soal/            Naskah soal dan teks bacaan dari Koordinator
  ux/              Wireframe dan catatan UX
contoh/prototipe/  Prototipe referensi; JANGAN dipakai oleh game utama
```

Aturan nama: file dan folder memakai `snake_case` (`ruang_susun.gd`), scene utama dan `class_name` memakai `PascalCase` (`LayarSoal.tscn`, `class_name Interpreter`). Bahasa nama boleh Indonesia, tetapi konsisten dalam satu file.

## 4. Alur Git

### 4.1 Branch

| Branch | Fungsi | Siapa yang menulis |
|--------|--------|--------------------|
| `main` | Selalu bisa dibuka dan dimainkan di Godot 4.7.2. Sumber build Web. | Hanya lewat PR yang sudah disetujui |
| `<nama>/<topik>` | Pekerjaan harian, mis. `rona/data-soal-level1`, `fattah/interpreter-ulangi` | Pemilik branch |

- Satu branch untuk satu topik kecil yang selesai dalam 1-2 hari. Branch yang hidup lebih dari 3 hari cenderung konflik.
- Mulai dari `main` terbaru: `git switch main`, `git pull`, lalu `git switch -c nama/topik`.
- Tarik `main` ke branch sendiri minimal sekali sehari (`git merge main`), terutama sebelum membuka PR.
- Dilarang `git push --force` ke `main`. Force-push di branch sendiri hanya bila tidak ada orang lain yang memakainya.

### 4.2 Commit

Format pesan: `jenis(area): ringkasan singkat`, huruf kecil, maksimal sekitar 70 karakter.

| Jenis | Dipakai untuk |
|-------|---------------|
| `feat` | Fitur baru (`feat(interpreter): dukung blok ulangi`) |
| `fix` | Perbaikan bug (`fix(panggung): kue tidak hilang setelah ambil`) |
| `soal` | Menambah atau mengubah data soal (`soal(level2): isi M-02-01 sampai M-02-03`) |
| `art` | Aset gambar (`art(hutan): latar hutan angka versi final`) |
| `ui` | Theme, tata letak, teks UI |
| `audio` | SFX |
| `docs` | Dokumen, termasuk kontrak ini |
| `chore` | Pengaturan proyek, ekspor, `.gitignore` |

- Commit kecil dan sering; satu commit, satu perubahan yang bisa dijelaskan dalam satu kalimat.
- Jangan commit pekerjaan yang membuat proyek gagal dibuka atau error saat scene dijalankan.

### 4.3 Pull Request

1. Push branch, lalu buka PR ke `main` di GitHub.
2. Judul PR mengikuti format commit. Deskripsi berisi: apa yang berubah, cara mencobanya, dan tangkapan layar bila mengubah tampilan.
3. **Minimal 1 persetujuan**, dari pemilik folder yang diubah. Jika mengubah folder milik orang lain, pemilik itu wajib ikut menyetujui.
4. Penulis PR sendiri yang menekan tombol merge setelah disetujui, memakai **Squash and merge**.
5. Hapus branch setelah merge.

Peninjau wajib membalas PR dalam 12 jam. PR yang sudah disetujui digabung pada hari yang sama.

### 4.4 Checklist sebelum minta review

- [ ] Proyek terbuka tanpa error di Godot **4.7.2-stable** (bukan versi lain).
- [ ] Scene yang diubah bisa dijalankan dengan F6 tanpa error di panel Output.
- [ ] Untuk logika soal: tes di `tests/` lulus.
- [ ] Tidak ada file dari folder milik orang lain yang ikut berubah tanpa sengaja (cek tab Files changed).
- [ ] Tidak ada file rahasia atau besar yang tidak perlu (lihat bagian 6).

## 5. Aturan khusus Godot

Konflik pada file `.tscn` dan `project.godot` sulit diperbaiki, jadi aturan ini wajib.

- **Satu scene, satu pemilik.** Hanya pemilik yang menyimpan file `.tscn`-nya. Jika perlu mengubah scene orang lain, minta pemiliknya, atau buat sub-scene sendiri dan minta pemilik memasangnya.
- **Jangan membuka lalu menyimpan scene orang lain.** Godot bisa menulis ulang file walau tidak ada yang diubah. Jika ternyata ada perubahan yang tidak disengaja, batalkan dengan `git restore <file>` sebelum commit.
- **`project.godot` dan `export_presets.cfg` hanya diubah Programmer 3.** Anggota lain yang butuh pengaturan baru (autoload, input map, layer) mengajukannya ke Programmer 3. Autoload `SoalDB` didaftarkan Programmer 3 atas permintaan Programmer 1.
- **Versi editor sama persis: 4.7.2-stable**, juga untuk export template. Jangan membuka proyek dengan versi lain, karena format file bisa ikut berubah.
- **Selalu commit** file `.import` dan `.uid` beserta aset atau skrip pasangannya. Jangan commit folder `.godot/`.
- **Pindah atau ganti nama file hanya dari panel FileSystem Godot**, bukan dari Explorer, supaya referensi di scene ikut diperbarui. Commit pemindahan itu tersendiri.
- **Akhir baris LF** sudah diatur oleh `.gitattributes`; jangan ubah pengaturan itu.
- **GDScript saja**, tanpa C# (ekspor Web untuk C# belum didukung).
- **Renderer Compatibility** dan ekspor Web dengan Thread Support mati, sesuai GDD.

## 6. Aset dan file besar

- **Artist** hanya meng-commit PNG hasil ekspor ke `assets/art/<kategori>/`, mis. `assets/art/objek/kue.png`. File sumber (`.kra`, `.psd`, `.aseprite`) disimpan di drive tim, bukan di repo.
- Ukuran mengikuti GDD: latar 1600 x 720, objek sekitar 128 px, wadah sekitar 256 px. Mimo berupa potret setengah badan dengan 3 ekspresi (`mimo_netral.png`, `mimo_senang.png`, `mimo_berpikir.png`). Jam Teh Raksasa dibuat terpisah antara badan dan jarumnya.
- Mengganti aset cukup dengan menimpa file bernama sama, supaya scene yang memakainya tidak perlu diubah.
- **SFX** wajib CC0. Setiap aset luar dicatat di `CREDITS.md` (nama, pembuat, sumber, lisensi) **dalam PR yang sama** dengan asetnya.
- Satu file di atas 5 MB perlu disetujui Programmer 3 dulu, karena ukuran build Web berpengaruh ke waktu muat di HP 2 GB.
- **Tidak boleh masuk repo:** folder `.godot/`, hasil build (`build/`, `*.zip`, `*.apk`, `*.aab`), keystore Android (`*.keystore`, `*.jks`), sandi, dan `.mcp.json`. Programmer 3 memastikan semuanya tercantum di `.gitignore` pada hari 1.

## 7. Alur konten soal

Konten tidak menunggu programmer. Alurnya:

1. **Koordinator** menulis naskah soal di `docs/soal/` (satu file per level), termasuk kode kompetensi dari PDF resmi, rentang angka acak, dan kunci jawaban. Satu PR per level.
2. **Programmer 1** mengunci format SoalData pada hari 1-2. Setelah itu, perubahan field harus diumumkan di grup dan didokumentasikan di `core/soal_data.gd`.
3. **UI/UX designer** memasukkan naskah ke file `.tres` di `data/soal/` lewat Inspector, satu file per soal dengan nama ID-nya (mis. `M-04-01.tres`).
4. **Programmer 1** menjalankan tes yang memeriksa setiap soal dan semua kemungkinan angka acaknya. Soal yang gagal tes dikembalikan ke UI/UX dan Koordinator.

Teks bacaan Bahasa Indonesia dan fakta teks informasi ditinjau Koordinator bersama guru kelas 6 sebelum masuk `main`.

## 8. Jadwal dan gerbang

| Tanggal | Gerbang | Penanggung jawab |
|---------|---------|------------------|
| Minggu 15 Nov | Struktur folder dibuat, `.gitignore` lengkap, semua anggota bisa clone dan membuka proyek | Programmer 3 |
| Senin 16 Nov | Build Web kosong jalan di HP 2 GB (jika tidak, pindah ke APK); 6 naskah soal level 1-2 masuk | Programmer 3, Koordinator |
| Jumat 20 Nov | Satu soal Matematika jalan end-to-end di HP | Programmer 1-3 |
| Minggu 22 Nov | Sisa naskah soal dan 2 teks bacaan masuk | Koordinator |
| Selasa 24 Nov | **Konten dikunci.** Level 1-3 dan level 5 bisa dimainkan dan diuji 5 anak | Semua |
| Jumat 27 Nov | **Fitur dibekukan.** Setelah ini hanya `fix`, `soal` perbaikan kunci, dan aset final | Semua |
| Senin 30 Nov | Build final diunggah privat ke itch.io; tag `v1.0.0-rc1` | Programmer 3 |
| Selasa 1 Des | Rilis publik; tag `v1.0.0` di `main` | Programmer 3, Koordinator |

Jika pada 24 November level 1-3 belum bisa dimainkan, Koordinator memutuskan pemotongan fitur sesuai cut list GDD, berurutan dari atas. Keputusan itu dicatat di issue GitHub.

Setelah fitur dibekukan, setiap PR ke `main` butuh 2 persetujuan: pemilik folder dan Koordinator.

## 9. Komunikasi

- **Issue GitHub** untuk bug dan tugas. Label: `bug`, `soal`, `art`, `ui`, `blokir`. Satu issue, satu masalah, dengan langkah untuk mengulanginya.
- **Grup chat tim** untuk koordinasi harian. Keputusan penting (format SoalData, pemotongan fitur, perubahan jadwal) dicatat juga di issue supaya tidak hilang.
- **Laporan harian singkat** di grup sebelum pukul 21.00: kemarin selesai apa, hari ini mengerjakan apa, apa yang menghambat.
- Jika terhambat lebih dari 2 jam, segera tandai `blokir` dan sebut orang yang bisa membantu.

## 10. Folder `contoh/`

`contoh/prototipe/` berisi prototipe cepat yang dibuat sebelum proyek dimulai. Folder ini hanya referensi:

- Boleh dibaca dan kodenya disalin ke game utama.
- Game utama **tidak boleh** memakai scene atau kelas `Proto*` dari folder itu.
- Folder ini akan dihapus sebelum build rilis, supaya tidak ikut ke build Web.

## 11. Persetujuan

Dengan menuliskan nama di bawah lewat PR, setiap anggota menyetujui cara kerja di atas.

| Peran | Nama | GitHub | Tanggal |
|-------|------|--------|---------|
| Programmer 1 |  |  |  |
| Programmer 2 |  |  |  |
| Programmer 3 |  |  |  |
| UI/UX designer |  |  |  |
| 2D artist |  |  |  |
| Koordinator |  |  |  |
