class_name SoalData
extends Resource
## Satu soal. Disimpan sebagai data/soal/<ID>.tres dan diisi lewat Inspector.
##
## Format dikunci (Programmer 1). Mengubah field: umumkan di grup, catat di sini.
##
## Aturan penamaan:
## - Nama parameter, turunan, dan id wadah dipakai bersama di ekspresi `cek`,
##   jadi tidak boleh ada yang sama (tests/uji_soal.gd memeriksanya).
## - Placeholder di teks ditulis {nama}, mis. "Ada {a} wortel".

# ------------------------------------------------------------------ umum
## Mis. "M-04-01" (Matematika level 4 soal 1) atau "B-05-02".
@export var id := ""
## Level 1-6 dan urutan di level (1-3).
@export_range(1, 6) var level := 1
@export_range(1, 3) var urutan := 1
## Kode kompetensi dari Kerangka Asesmen resmi (diisi Koordinator).
@export var kompetensi := ""
## "blok" (Matematika) atau "kartu" (Bahasa Indonesia).
@export_enum("blok", "kartu") var mode := "blok"
@export var judul := ""
## Penjelasan setelah salah ke-3. Boleh memakai {placeholder} dan BBCode.
@export_multiline var penjelasan := ""
## Dua tahap petunjuk. Tahap 1: arahan + sorot kalimat penting.
## Tahap 2 (mode blok) otomatis menunjukkan langkah pertama dari `solusi`.
@export var hint: Array[String] = []

# ------------------------------------------------------------------ mode blok
## Teks soal. Kalimat dipisah titik/tanda tanya; nomor kalimat (mulai 0)
## dipakai oleh `kalimat_blok` dan `kalimat_penting`.
@export_multiline var teks := ""
## Kalimat Mimo di balon samping soal (pengantar / blok baru).
@export_multiline var tip := ""
## nama -> [min, max] (bilangan bulat, inklusif).
@export var parameter: Dictionary = {}
## nama -> ekspresi, dihitung setelah parameter (mis. "hasil": "a + b").
@export var turunan: Dictionary = {}
## Ekspresi yang harus true untuk kombinasi angka yang dipakai.
@export var syarat := "true"
## kue, wortel, apel, cangkir, teko
@export var objek := "kue"
## Daftar wadah: {"id": "meja", "nama": "Meja", "jenis": "meja|keranjang|nampan|piring"}.
## Wadah pertama tampil besar di atas panggung.
@export var wadah: Array = []
## id wadah -> angka atau ekspresi. Wadah yang tidak disebut mulai dari 0.
@export var isi_awal: Dictionary = {}
## Blok yang muncul di palet: tambah, ambil, pindahkan, bagi_rata, ulangi, jawab.
@export var palet: Array[String] = []
## Batas jumlah blok di ruang susun (blok di dalam Ulangi ikut dihitung).
@export var maks_blok := 8
## Ekspresi pengecekan isi panggung, mis. "keranjang == a + b".
@export var cek := ""
## Contoh susunan benar. Dipakai tes, hint tahap 2, dan penjelasan salah ke-3.
## {"tipe": "tambah", "jumlah": "b", "wadah": "keranjang"} - angka boleh ekspresi.
@export var solusi: Array = []
## tipe blok -> nomor kalimat yang disorot saat blok itu berjalan.
@export var kalimat_blok: Dictionary = {}
## Nomor kalimat yang disorot pada hint tahap 1 dan setelah jawaban salah.
@export var kalimat_penting: Array[int] = []

# ------------------------------------------------------------------ mode kartu
@export var bacaan: BacaanData
@export_multiline var pertanyaan := ""
## {"label": "1", "jawaban": "<id kartu>"}
@export var slot: Array = []
## {"id": "A", "teks": "...", "bukti": "kalimat persis dari bacaan"} - bukti boleh kosong (pengecoh).
@export var kartu: Array = []
