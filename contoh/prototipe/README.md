# Contoh: prototipe gameplay

Folder ini **hanya contoh / referensi**, bukan bagian dari game utama. Game utama dibuat tim di luar folder `contoh/`.
Boleh dibaca, disalin, atau dihapus seluruhnya kapan saja tanpa memengaruhi game utama.

Isinya prototipe cepat dari GDD: baca soal, susun blok (Matematika) atau kartu (Bahasa Indonesia), lalu benar / salah.
Semua aset digambar dari kode sebagai pengganti sementara.

## Cara mencoba

Buka `contoh/prototipe/gameplay.tscn` di editor, lalu tekan **F6** (Run Current Scene).
Proyek sengaja tidak memakai scene ini sebagai main scene.

Uji otomatis semua soal (dari folder proyek):

```
Godot_v4.7.2-stable_win64_console.exe --path . res://contoh/prototipe/gameplay.tscn -- --autotest
```

## Yang bisa dijadikan acuan

| File | Isi |
|------|-----|
| `scripts/interpreter.gd` | Menjalankan susunan blok, menghasilkan daftar peristiwa, batas 200 langkah |
| `scripts/panggung.gd`, `wadah.gd` | Memutar peristiwa menjadi animasi Tween |
| `scripts/blok.gd`, `zona_blok.gd`, `item_palet.gd` | Seret-lepas blok dengan `_get_drag_data` / `_can_drop_data` / `_drop_data`, termasuk blok Ulangi |
| `scripts/mode_kartu.gd`, `kartu.gd`, `slot_kartu.gd` | Mode kartu: slot, kunci kartu benar, sorot kalimat bukti |
| `scripts/soal_bank.gd` | Data soal, angka acak, cek jawaban dengan `Expression` |
| `scripts/gameplay.gd` | Hitungan percobaan (3x) dan umpan balik |

## Catatan untuk tim

- Semua `class_name` di sini diberi awalan `Proto` (mis. `ProtoInterpreter`, `ProtoPanggung`) supaya tidak bentrok dengan nama kelas game utama.
- Data soal masih ditulis di skrip, belum sebagai Resource `SoalData` (.tres) seperti rencana GDD.
- Jangan memanggil kelas `Proto*` dari game utama; salin kodenya bila perlu, supaya folder ini tetap bisa dihapus.
