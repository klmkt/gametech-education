# Analisis GDD vs CONTRACT.md vs repo

Dibuat 24 November 2026 (hari gerbang "Konten dikunci").
Sumber: `GDD_Gametech_Education.md` dan `.docx` (isinya sama; 14 Nov 2026, @rona), diagram core loop, `CONTRACT.md` (belum di-commit), dan isi repo di branch `fattah` (commit `1ce6dc5`).
Autotest prototipe di Godot 4.7.2: 10/10 soal lulus.

## 1. Ringkasan

- **GDD dan CONTRACT konsisten.** Peran, jadwal, gerbang, versi Godot, renderer, aturan teknis, dan definisi "selesai" cocok. CONTRACT menambah aturan Git, kepemilikan folder, dan struktur folder yang tidak ada di GDD; tidak ada yang bertentangan.
- **Prototipe di `contoh/` sudah membuktikan inti GDD:** kedua mode, 6 blok, angka acak, cek dengan `Expression`, 3 percobaan, kartu terkunci/bergoyang, sorot kalimat bukti. Semua isi soal Bahasa Indonesia (6 butir) sudah persis sama dengan GDD.
- **Yang belum ada sama sekali di repo:** semua folder game utama (`autoload/`, `core/`, `scenes/`, `data/soal/`, `tests/`, `ui/`, `assets/`, `docs/soal/`), `export_presets.cfg`, `CREDITS.md`, serta fitur hint, bintang, level/peta, jam teh, simpan, SFX, dan layar pendukung.
- **Risiko terbesar:** gerbang 24 Nov (level 1-3 dan 5 bisa dimainkan, diuji 5 anak) tidak bisa dibuktikan dari repo. Kemungkinan pekerjaan tim belum di-push; jika memang belum ada, cut list GDD perlu diputuskan Koordinator hari ini (CONTRACT §8).

## 2. GDD vs CONTRACT

| Aspek | GDD | CONTRACT | Status |
|---|---|---|---|
| Tim | 3 programmer, UI/UX, artist, Koordinator | 6 peran yang sama | Cocok |
| Tanggung jawab per peran | Tabel peran | Tabel sama + folder yang dipegang | Cocok, CONTRACT lebih rinci |
| Pemilik scene | GameState/Panggung/ModeKartu P3, SoalDB/Interpreter P1, LayarSoal/Menu dll. P2 | Sama | Cocok |
| Jadwal & gerbang | 15/16/20/24/27 Nov, 1 Des | Sama, + 30 Nov tag `v1.0.0-rc1` | Cocok |
| Tenggat soal Koordinator | 16 Nov (level 1-2), 22 Nov (sisa + 2 teks) | Sama | Cocok |
| Teknis | 4.7.2, Compatibility, GDScript, Web tanpa thread | Sama | Cocok |
| Selesai berarti | HP 2 GB, 6 level tamat, kunci + angka acak dicek, disclaimer | Sama + offline, tanpa login/iklan/analitik | Cocok |
| Cut list | 5 butir berurutan | Dirujuk di §8 | Cocok |
| Hal yang hanya ada di CONTRACT | | Alur Git, PR, 2 approval setelah 27 Nov, aturan `.tscn`, folder `contoh/` dihapus sebelum rilis | Tambahan, tidak bertentangan |

Catatan kecil:
- GDD menyebut cadangan APK jika Web terlalu berat (keputusan paling lambat 16 Nov). CONTRACT juga menyebut ini, tetapi **hasil keputusannya tidak tercatat di mana pun** di repo atau issue.
- Tabel persetujuan di CONTRACT §11 masih kosong, dan `CONTRACT.md` sendiri belum masuk `main` lewat PR.

## 3. GDD vs prototipe (`contoh/prototipe/`)

### 3.1 Sudah sesuai GDD

| Fitur GDD | Di prototipe |
|---|---|
| Mode blok: 6 blok, parameter sesuai tabel | Ya ([blok.gd](../contoh/prototipe/scripts/blok.gd)) |
| Ulangi N 1-10, satu tingkat | Ya ([zona_blok.gd](../contoh/prototipe/scripts/zona_blok.gd)) |
| Batas 200 langkah | Ya ([interpreter.gd](../contoh/prototipe/scripts/interpreter.gd)) |
| Cek isi panggung, bukan bentuk susunan | Ya. **Ini keputusan desain GDD**, jadi temuan analisis sebelumnya ("Tambah 9 tanpa Ulangi dianggap benar") memang disengaja |
| Jawaban salah tetap dianimasikan | Ya |
| Angka acak + syarat | Ya ([soal_bank.gd](../contoh/prototipe/scripts/soal_bank.gd)) |
| 3x salah: penjelasan + susunan contoh, lanjut | Ya ([gameplay.gd](../contoh/prototipe/scripts/gameplay.gd)) |
| Mode kartu: teks gulir, Periksa, kunci/goyang, sorot bukti | Ya |
| Isi 6 butir Bahasa Indonesia + 2 teks bacaan | Persis sama dengan GDD |
| Soal "Kue Pesta Teh" + palet + pengecoh Pindahkan | Sama (M-04) |
| Mimo 3 ekspresi, palet warna ungu/toska/kuning/mawar/krem | Ya (digambar dari kode) |
| 1600x720, canvas_items, expand, touch emulation, Compatibility | Ya ([project.godot](../project.godot)) |

### 3.2 Belum ada di prototipe (dan belum ada di repo)

| Fitur GDD | Pemilik (CONTRACT) | Catatan |
|---|---|---|
| Hint 2 tahap (sorot bagian penting; tunjukkan langkah pertama) | P1 + P2 | Field `hint` ada di contoh SoalData GDD, prototipe hanya punya `tip` statis |
| Bintang 3/2/1 per soal, total 54 | P1 | Tidak ada |
| Sorot kalimat soal aktif saat blok berjalan dan saat salah ke-1 | P2 | Prototipe menyorot **blok**, bukan **kalimat soal**. Butuh pemetaan blok/peristiwa ke kalimat di SoalData |
| Struktur 6 level x 3 soal, Jam Teh 6 langkah, Peta, Menu, Hasil, Tamat, Main lagi | P2, P3 | Prototipe hanya daftar 10 soal linear + overlay penutup |
| Tombol Urungkan (wireframe) | P2 | Prototipe hanya Reset |
| Tutorial Mimo 3 balon di soal pertama level 1 | P2 | Prototipe 1 balon tip |
| Layar Putar HP-mu | P2 | Tidak ada |
| Simpan ConfigFile di `user://` | P3 | Tidak ada |
| 6 SFX CC0 + `CREDITS.md` | UI/UX, P3 | Tidak ada |
| Efek pop/kilau/bintang (partikel) | P3, artist | Hanya Tween sederhana |
| SoalData `.tres` + autoload SoalDB | P1, UI/UX | Prototipe pakai Dictionary di skrip |
| `maks_blok` | P1 | Ada di contoh GDD, tidak dijelaskan dan tidak diterapkan di prototipe |
| Field `kompetensi` | Koordinator | Tidak ada |
| Blok beda **bentuk** dan ikon, tidak hanya warna | UI/UX | Prototipe beda warna + ikon teks, bentuk sama |
| Ekspor Web (Thread Support mati) | P3 | `export_presets.cfg` belum ada |

### 3.3 Konten soal

| Level | GDD | Prototipe | Kurang |
|---|---|---|---|
| 1 Tambah/Ambil | 3 soal | 1 (M-01) | 2 |
| 2 Ulangi | 3 soal | 1 (M-02) | 2 |
| 3 Bagi rata | 3 soal | 1 (M-03) | 2 |
| 4 Campuran | 3 soal | 1 (M-04 = contoh GDD) | 2 |
| 5 Teks fiksi | 3 butir | 3 | 0 |
| 6 Teks informasi | 3 butir | 3 | 0 |

**8 dari 12 soal Matematika belum ada** di GDD maupun di repo (`docs/soal/` belum dibuat). Semuanya seharusnya masuk paling lambat 22 Nov.

Catatan: GDD level 1 menyebut "tambah atau kurang **1 langkah**", tetapi M-01 di prototipe butuh 2 langkah (Tambah lalu Ambil). Lebih cocok jadi soal ke-3 level 1 daripada soal tutorial.

## 4. Ketidakjelasan dan masalah di GDD

1. **Ukuran sentuh vs resolusi dasar (paling penting).** GDD memakai acuan 800 x 360 dp, sedangkan resolusi dasarnya 1600 x 720, jadi 1 dp ≈ 2 px. Artinya target 48 dp = **96 px**, tombol utama 56 dp = **112 px**, dan teks 18 sp ≈ **36 px** di koordinat Godot. Ukuran di prototipe kira-kira setengahnya: tombol +/- 40x42 px, palet 48 px, teks soal 21 px, teks blok 18-20 px. Tata letak 4 panel juga akan sangat sempit pada ukuran itu. UI/UX dan P2 perlu menyepakati apakah angka GDD dalam dp sungguhan (dan desain disesuaikan) atau sebenarnya px pada 1600x720.
2. **Contoh `cek` di SoalData GDD terlalu longgar.** `keranjang_1 == (nampan * isi - dimakan) / 3` hanya mengecek satu keranjang. Pemain bisa lolos dengan `Pindahkan` ke keranjang 1 saja. Prototipe sudah benar: semua keranjang sama dan `meja == 0`. Pakai versi prototipe.
3. **`wadah` di contoh GDD hanya daftar id.** Panggung butuh juga `nama` tampilan dan `jenis` (meja/keranjang/nampan/piring) untuk menggambar, seperti di prototipe.
4. **Bentrok nama variabel di `cek`.** Isi wadah dan parameter digabung ke satu ruang nama `Expression`. Jika ada wadah dan parameter bernama sama (mis. wadah `nampan` + parameter `nampan`), cek salah tanpa peringatan. SoalData atau tes perlu melarangnya.
5. **Bintang setelah salah ke-3 tidak dijelaskan.** Tabel umpan balik: "1 bintang setelahnya". Apakah soal yang selesai lewat penjelasan (3x salah) dapat 0 atau 1 bintang? Apakah memakai hint mengurangi bintang? Perlu diputuskan P1 + Koordinator.
6. **Diagram core loop tidak memuat jalur 3x salah.** Judulnya "Soal diulang sampai benar", padahal teks GDD bilang setelah 3x salah game lanjut. Diagram perlu panah "salah ke-3 → penjelasan → soal berikutnya".
7. **Palet "piring"** disebut di wadah art, tetapi belum dipakai soal mana pun. Pastikan ada soal yang memakainya atau hapus dari daftar aset.
8. **"Kunci setiap soal dicek termasuk semua kemungkinan angka acak".** Autotest prototipe hanya mencoba satu set angka per soal. M-04 sendiri punya 3x5x8 = 120 kombinasi (sebagian difilter syarat). Tes di `tests/` harus menelusuri semua kombinasi dan memastikan setiap nilai muat di rentang blok (jumlah 1-10, Ulangi 1-10). Untuk M-01..M-04 saat ini semua nilai masih ≤ 10.
9. **Acak gagal diam-diam.** Jika `syarat` tidak terpenuhi dalam 500 percobaan, prototipe memakai angka yang tidak valid tanpa peringatan. Perlu error jelas di SoalDB.
10. **Mode kartu mudah ditebak.** Kartu benar langsung terkunci dan ada 3 percobaan. Di butir amanat (1 slot, 3 kartu) jawaban pasti ketemu. Bintang 3/2/1 dari GDD sudah mengurangi masalah ini, jadi cukup dipantau saat playtest.

## 5. CONTRACT vs repo saat ini

| Butir CONTRACT | Kondisi repo |
|---|---|
| Struktur folder dibuat 15 Nov (P3) | Belum ada; hanya `contoh/` |
| `.gitignore` lengkap hari 1 | Ada `.godot/` dan `.mcp.json`; **belum** ada `build/`, `*.zip`, `*.apk`, `*.aab`, `*.keystore`, `*.jks` |
| `.gitattributes` LF | Ada |
| `CONTRACT.md` masuk lewat PR | Masih untracked di `fattah` |
| `class_name` game utama tidak boleh `Proto*` | Belum ada game utama; prototipe sudah memakai awalan `Proto` |
| `contoh/` dihapus sebelum rilis | Masih ada (wajar sampai build rilis) |
| `project.godot` hanya diubah P3 | Berisi sisa template yang tidak terpakai: Jolt Physics 3D, driver `d3d12`. Tidak berbahaya |
| Main scene | Belum diatur (disengaja, menunggu game utama) |
| Hanya `main` dan `<nama>/<topik>` | Branch kerja bernama `fattah`, bukan `fattah/<topik>` seperti format CONTRACT |

## 6. Yang bisa langsung diambil dari prototipe untuk game utama

1. `interpreter.gd`: sudah memisahkan logika dari animasi, sesuai GDD (kelas biasa tanpa node). Ganti nama kelas dari `Proto*`.
2. `panggung.gd` + `wadah.gd`: pola memutar peristiwa dengan Tween, termasuk Bagi rata yang dibagikan bergiliran.
3. `blok.gd` / `zona_blok.gd` / `item_palet.gd`: seret-lepas bawaan Control, termasuk Ulangi dan ketuk-untuk-tambah.
4. Mode kartu (`mode_kartu.gd`, `kartu.gd`, `slot_kartu.gd`, `kolam_kartu.gd`).
5. `soal_bank.gd`: pola `parameter/syarat/turunan/cek/solusi`. Field `solusi` tidak ada di GDD, tetapi sangat berguna untuk tes otomatis dan untuk "susunan contoh" saat salah ke-3. Sebaiknya ditambahkan ke SoalData.

## 7. Usulan prioritas (belum dikerjakan)

1. Pastikan semua pekerjaan anggota sudah di-push. Jika belum ada yang bisa dimainkan, Koordinator memutuskan cut list hari ini dan mencatatnya di issue.
2. P1: kunci SoalData (tambah `nama`/`jenis` wadah, `solusi`, `kompetensi`, `hint`, `maks_blok` atau hapus), lalu tes yang menelusuri semua angka acak.
3. Koordinator: 8 soal Matematika yang kurang.
4. UI/UX + P2: putuskan tafsir dp vs px untuk ukuran sentuh.
5. P3: lengkapi `.gitignore`, buat struktur folder dan `export_presets.cfg`, catat keputusan Web vs APK.
