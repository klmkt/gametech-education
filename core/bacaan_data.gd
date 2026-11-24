class_name BacaanData
extends Resource
## Teks bacaan Bahasa Indonesia, dipakai bersama oleh beberapa soal kartu.
## Disimpan sebagai data/bacaan/<nama>.tres.

@export var judul := ""
## Satu elemen = satu paragraf. Jangan memakai tanda [ ] (bentrok dengan BBCode).
@export_multiline var paragraf: Array[String] = []
