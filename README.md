# Wonderland: Blok Ajaib

Puzzle edukasi blok untuk latihan numerasi dan literasi membaca SD kelas 4-6 (persiapan TKA).
Jam Teh Raksasa berhenti berdetik; pemain memutarnya lagi dengan menyusun blok perintah (Matematika)
dan menyusun kartu (Bahasa Indonesia). 2 area, 6 level, 18 soal.

Bukan soal TKA resmi. Tidak berafiliasi dengan Kemendikdasmen maupun Pusmendik.

## Menjalankan

1. Buka folder ini dengan **Godot 4.7.2-stable**.
2. Tekan **F5**. Main scene: `scenes/layar/Menu.tscn`.

## Menguji

```
godot --headless --path . --script res://tests/uji_soal.gd     # semua soal + semua angka acak
godot --headless --path . res://tests/UjiAlur.tscn              # main dari Menu sampai Tamat
godot --path . res://tests/UjiAlur.tscn -- --shots=D:/foto      # sama, plus tangkapan layar
```

Keduanya mencetak `LULUS` dan keluar dengan kode 0 bila tidak ada yang gagal.

## Struktur

| Folder | Isi | Pemilik (CONTRACT.md) |
|---|---|---|
| `core/` | SoalData, BacaanData, SoalSiap, Pengecek, Interpreter | Programmer 1 |
| `autoload/` | SoalDB, GameState (simpan, pindah layar), Sfx | P1 / P3 |
| `data/soal/`, `data/bacaan/` | 18 soal dan 2 bacaan (.tres) | UI/UX designer |
| `scenes/layar_soal/` | LayarSoal, mode blok, palet, ruang susun, tutorial | Programmer 2 |
| `scenes/panggung/` | Panggung dan wadah (animasi Tween) | Programmer 3 |
| `scenes/mode_kartu/` | ModeKartu, kartu, slot | Programmer 3 |
| `scenes/layar/` | Menu, Peta, Hasil, Tamat, Putar HP-mu | Programmer 2 |
| `ui/theme/` | Warna, ukuran, tombol, dialog, bintang | UI/UX designer |
| `ui/placeholder/` | Gambar pengganti dari kode (dipakai bila PNG belum ada) | Artist / UI/UX |
| `tests/` | Uji soal dan uji alur | Programmer 1 |
| `docs/` | Analisis, daftar soal, tutorial pengerjaan | Koordinator |

## Mengganti gambar dan suara pengganti

Taruh file dengan nama berikut; game otomatis memakainya tanpa mengubah kode:

- `assets/art/objek/<kue|wortel|apel|cangkir|teko>.png`
- `assets/art/wadah/<meja|keranjang|nampan|piring>.png`
- `assets/art/latar/<hutan_angka|taman_kata>.png` (1600 x 720)
- `assets/art/mimo/mimo_<netral|senang|berpikir>.png`
- `assets/art/jam/jam_badan.png`, `jam_jarum.png` (jarum menghadap atas, poros di tengah bawah)
- `assets/audio/sfx/<pasang|jalankan|benar|salah|bintang|klik>.ogg` (atau .wav)

Langkah pengerjaan lengkap: [docs/TUTORIAL_PENGERJAAN.md](docs/TUTORIAL_PENGERJAAN.md).
