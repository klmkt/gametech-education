# Tutorial Pengerjaan: Wonderland: Blok Ajaib

Panduan ini disusun ulang (reverse engineering) dari game yang sudah jadi di repo ini.
Urutannya adalah urutan **paling efisien**: logika dan tes dulu, tampilan belakangan,
sehingga setiap langkah bisa dicek sendiri sebelum lanjut.

Ditulis supaya bisa dikerjakan bersama **AI chat gratis** (konteks pendek, tanpa akses ke file):
setiap langkah berdiri sendiri, menyebut file apa yang dibuat, antarmuka yang harus dipatuhi,
prompt yang siap ditempel, dan cara memastikan langkah itu selesai.

---

## 0. Cara memakai panduan ini dengan AI gratis

1. **Satu langkah = satu percakapan baru.** AI gratis cepat "lupa" kalau percakapan panjang.
2. Setiap percakapan dimulai dengan menempelkan **Kartu Konteks** (bagian 1) lalu **prompt langkah**.
3. Kalau langkah itu bergantung pada file sebelumnya, tempelkan **hanya bagian antarmukanya**
   (nama kelas, sinyal, fungsi publik), bukan seluruh file. Antarmuka sudah ditulis di setiap langkah.
4. Minta AI menulis **satu file per jawaban**. File panjang memancing AI memotong kode.
5. Setelah menyalin kode, **jalankan perintah cek** di langkah itu. Kalau error, tempel pesan error
   apa adanya ke AI: "Godot 4.7 memberi error ini: ... Perbaiki file X saja."
6. Jangan biarkan AI mengganti nama kelas, sinyal, atau fungsi di antarmuka. Kalau AI mengusulkan
   nama lain, tolak; langkah berikutnya bergantung pada nama itu.

Perintah Godot di bawah memakai `godot` sebagai nama program. Di Windows ganti dengan path lengkap, mis.
`D:\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe` (pakai versi *console* supaya
hasil `print` terlihat).

---

## 1. Kartu Konteks (tempel di awal setiap percakapan)

```
Saya membuat game edukasi "Wonderland: Blok Ajaib" di Godot 4.7.2, GDScript saja (tanpa C#).
- Murni 2D, renderer Compatibility, ekspor Web (thread mati) untuk HP Android RAM 2 GB, landscape.
- Resolusi dasar 1600x720, stretch canvas_items, aspect expand. Input sentuh = mouse (emulate_mouse_from_touch).
- Semua UI dibuat dari kode di _ready()/setup(); file .tscn hanya berisi node akar + skrip.
- Gambar sementara digambar dengan _draw(); nanti diganti PNG dengan nama file tetap.
- Seret-lepas memakai _get_drag_data / _can_drop_data / _drop_data bawaan Control.
- Nama file snake_case, class_name PascalCase, bahasa nama Indonesia.
- Warna: UNGU #3b2a5c, UNGU_MUDA #6a55a0, TOSKA #2fb5a5, KUNING #f2c14e, MAWAR #e0566b, KREM #fff4e0, TEKS #2a1f3d.
Isi game: 6 level x 3 soal. Level 1-4 Matematika "mode blok": pemain menyusun blok
(Tambah, Ambil, Pindahkan, Bagi rata, Ulangi, Jawab), menekan JALANKAN, objek di panggung bergerak,
lalu isi wadah dicek dengan Expression. Level 5-6 Bahasa Indonesia "mode kartu": teks bacaan,
kartu diseret ke slot, tombol PERIKSA. 3 percobaan per soal; bintang 3/2/1, 0 bila gagal 3x.
Petunjuk 2 tahap. Jam Teh Raksasa maju 1 dari 6 langkah tiap level selesai.
Tolong tulis kode GDScript 4 yang lengkap untuk satu file saja, dengan komentar singkat berbahasa Indonesia.
Gunakan type hint. Jangan memakai lambda satu baris yang berisi titik koma.
```

---

## 2. Peta ketergantungan

```
Langkah 1 project.godot ─┐
Langkah 2 SoalData ──────┼─> Langkah 3 Pengecek, SoalSiap, Interpreter ─> Langkah 4 uji_soal.gd
                         │                                                │
                         │                     Langkah 5 isi 18 soal <────┘ (tes harus LULUS)
                         │
                         └─> Langkah 6 Autoload (SoalDB, GameState, Sfx)
                              └─> Langkah 7 Tema + gambar pengganti + Dialog + BarisBintang
                                   ├─> Langkah 8 Panggung + Wadah
                                   ├─> Langkah 9 Blok, ZonaBlok, ItemPalet, PanelPalet
                                   │    └─> Langkah 10 ModeBlok
                                   ├─> Langkah 11 ModeKartu (+ Kartu, Slot, Kolam)
                                   └─> Langkah 12 LayarSoal + Tutorial
                                        └─> Langkah 13 Menu, Peta, Hasil, Tamat, PutarHp
                                             └─> Langkah 14 uji_alur (main sampai tamat)
                                                  └─> Langkah 15 ekspor Web, Langkah 16 aset asli
```

Langkah 8, 9, dan 11 bisa dikerjakan orang yang berbeda secara bersamaan (sesuai pemilik folder di CONTRACT.md).

---

## Langkah 1. Proyek dan pengaturan

**Pemilik:** Programmer 3. **Waktu:** 30 menit.

Buat folder (CONTRACT §3): `autoload core data/soal data/bacaan scenes/layar_soal scenes/panggung scenes/mode_kartu scenes/layar ui/theme ui/placeholder tests docs/soal assets/art assets/audio/sfx`.

`project.godot` (bagian penting):

```ini
[application]
config/name="Wonderland: Blok Ajaib"
run/main_scene="res://scenes/layar/Menu.tscn"
config/features=PackedStringArray("4.7", "GL Compatibility")

[autoload]
SoalDB="*res://autoload/soal_db.gd"
GameState="*res://autoload/game_state.gd"
Sfx="*res://autoload/sfx.gd"
PutarHp="*res://scenes/layar/PutarHp.tscn"

[display]
window/size/viewport_width=1600
window/size/viewport_height=720
window/handheld/orientation=0
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[gui]
common/drop_mouse_on_gui_input_disabled=true

[input_devices]
pointing/emulate_mouse_from_touch=true

[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
```

`.gitignore`: `.godot/`, `build/`, `*.zip`, `*.apk`, `*.aab`, `*.keystore`, `*.jks`, `.mcp.json`.

**Selesai bila:** proyek terbuka di Godot 4.7.2 tanpa error (autoload yang belum ada boleh error dulu).

---

## Langkah 2. Format data soal

**Pemilik:** Programmer 1. **File:** `core/soal_data.gd`, `core/bacaan_data.gd`.

Antarmuka (WAJIB sama persis, karena 18 file .tres memakai nama field ini):

```gdscript
class_name BacaanData extends Resource
@export var judul := ""
@export_multiline var paragraf: Array[String] = []

class_name SoalData extends Resource
@export var id := ""                    # "M-04-03" / "B-05-01"
@export_range(1, 6) var level := 1
@export_range(1, 3) var urutan := 1
@export var kompetensi := ""
@export_enum("blok", "kartu") var mode := "blok"
@export var judul := ""
@export_multiline var penjelasan := ""   # boleh {placeholder} dan BBCode
@export var hint: Array[String] = []     # hint[0] = arahan tahap 1
# --- mode blok
@export_multiline var teks := ""         # "Ada {a} apel. ..." ; kalimat dipisah . ? !
@export_multiline var tip := ""          # balon Mimo
@export var parameter: Dictionary = {}   # {"a": [2, 6]}
@export var turunan: Dictionary = {}     # {"hasil": "a + b"} (HANYA boleh memakai parameter)
@export var syarat := "true"
@export var objek := "kue"               # kue wortel apel cangkir teko
@export var wadah: Array = []            # [{"id","nama","jenis"}], jenis: meja keranjang nampan piring
@export var isi_awal: Dictionary = {}    # {"keranjang": "a"}
@export var palet: Array[String] = []
@export var maks_blok := 8
@export var cek := ""                    # "keranjang == a + b"
@export var solusi: Array = []           # [{"tipe":"tambah","jumlah":"b","wadah":"keranjang"}, {"tipe":"jawab"}]
@export var kalimat_blok: Dictionary = {}    # tipe blok -> nomor kalimat yang disorot saat berjalan
@export var kalimat_penting: Array[int] = [] # disorot saat salah / hint tahap 1
# --- mode kartu
@export var bacaan: BacaanData
@export_multiline var pertanyaan := ""
@export var slot: Array = []             # [{"label":"1","jawaban":"<id kartu>"}]
@export var kartu: Array = []            # [{"id":"A","teks":"...","bukti":"kalimat persis dari bacaan"}]
```

**Prompt AI:**
> (Kartu Konteks) Tulis `core/soal_data.gd` dan `core/bacaan_data.gd` persis dengan field berikut: (tempel antarmuka di atas). Tambahkan komentar dokumentasi `##` untuk tiap field.

**Kenapa ada `solusi`:** satu field ini dipakai tiga kali: tes otomatis, hint tahap 2 ("langkah pertama"),
dan susunan contoh setelah salah ke-3. Tanpa `solusi`, kunci soal tidak bisa diuji otomatis.

**Selesai bila:** di Godot, klik kanan `data/soal` > New Resource > SoalData muncul dan semua field terlihat di Inspector.

---

## Langkah 3. Logika murni (tanpa node)

**Pemilik:** Programmer 1. **File:** `core/pengecek.gd`, `core/soal_siap.gd`, `core/interpreter.gd`.

Antarmuka:

```gdscript
class_name Pengecek extends RefCounted
static func evaluasi(ekspr: String, vars: Dictionary)            # Expression; null + push_error bila gagal
static func isi_template(teks: String, nilai: Dictionary, tebal: bool) -> String   # {a} -> 5 / [b]5[/b]
static func pecah_kalimat(teks: String) -> Array[String]         # pisah di . ? ! yang diikuti spasi
static func solusi_ke_program(solusi: Array, nilai: Dictionary, ids: Array) -> Array  # ekspresi -> int, id wadah tetap
static func teks_blok(d: Dictionary, objek: String, nama: Dictionary, nilai: Dictionary, ids: Array) -> String
static func semua_kombinasi(soal: SoalData) -> Array             # semua nilai parameter yang lolos syarat (+ turunan)

class_name SoalSiap extends RefCounted
var data: SoalData; var nilai: Dictionary; var kalimat: Array[String]
var isi_awal: Dictionary; var nama_wadah: Dictionary; var id_wadah: Array
func _init(p_data: SoalData, p_nilai: Dictionary)
func isi(teks: String) -> String
func teks_bbcode(sorot: Array = [], aktif: int = -1) -> String   # kuning untuk sorot, toska untuk aktif
func program_solusi() -> Array
func cek(isi_akhir: Dictionary) -> bool                          # nilai + isi wadah -> Expression `cek`
func ringkas_isi(isi_akhir: Dictionary) -> String                # "Meja berisi 0, Keranjang 1 berisi 5"
func teks_langkah(d: Dictionary) -> String

class_name Interpreter extends RefCounted
const BATAS_LANGKAH := 200
static func jalankan(program: Array, isi_awal: Dictionary, urutan_wadah: Array, nama: Dictionary = {}) -> Dictionary
# -> {"isi": {...}, "peristiwa": [...], "dijawab": bool, "galat": String}
# peristiwa: {"op": "tambah|ambil|pindah|bagi|sorot|jawab|galat", "tipe": <tipe blok>, "ref": <blok UI>, ...}
```

Aturan Interpreter: Ambil/Pindahkan lebih dari isi -> galat dengan kalimat ramah anak;
Bagi rata ke n wadah pertama selain asal (pembagian bulat); Ulangi menjalankan isi n kali;
Jawab menghentikan program. Setiap blok menambah 1 langkah; lebih dari 200 -> galat.

**Prompt AI (satu file per percakapan):**
> (Kartu Konteks) Tulis `core/interpreter.gd` dengan antarmuka ini: (tempel bagian Interpreter + aturan).
> Interpreter tidak boleh menyentuh node apa pun supaya bisa diuji tanpa UI.

**Tips efisiensi:** `semua_kombinasi` memakai rekursi atas semua nilai parameter. Dengan rentang kecil
(paling banyak ratusan kombinasi), SoalDB cukup memilih acak dari daftar ini. Tidak perlu loop
"coba 500 kali", dan tidak ada risiko diam-diam memakai angka yang tidak valid.

---

## Langkah 4. Tes data dan kunci soal (sebelum ada UI!)

**Pemilik:** Programmer 1. **File:** `tests/uji_soal.gd` (`extends SceneTree`, dijalankan dengan `--script`).

Yang diperiksa untuk **setiap soal dan setiap kombinasi angka**:

| Pemeriksaan | Alasan |
|---|---|
| Ada tepat 3 soal per level 1-6 | Struktur level |
| Nama parameter, turunan, id wadah tidak ada yang sama | Mereka berbagi satu ruang nama di `cek` |
| Semua tipe di `solusi` ada di `palet`, dan palet punya `jawab` | Soal harus bisa diselesaikan |
| `kalimat_blok` dan `kalimat_penting` < jumlah kalimat | Sorotan tidak meleset |
| `solusi` dijalankan Interpreter -> tanpa galat, berakhir Jawab, lolos `cek` | Kunci benar |
| Angka di solusi 1-10, Ulangi 1-10, Bagi rata <= jumlah wadah - 1 | Bisa diatur dengan tombol +/- |
| Hanya menekan Jawab **tidak** lolos `cek` | Soal tidak bisa ditebak tanpa berpikir |
| Tidak ada `{placeholder}` tersisa di teks, tip, hint, penjelasan | Teks rapi |
| Kartu: id unik, jawaban slot ada, setiap `bukti` ditemukan **persis** di bacaan | Sorotan bukti berfungsi |
| Peringatan: kompetensi kosong, tidak ada pengecoh, bacaan di luar 150-200 kata | Pengingat Koordinator |

**Cek:** `godot --headless --path . --script res://tests/uji_soal.gd` -> baris terakhir `HASIL: LULUS`.

**Bug nyata yang ditemukan tes ini:** di soal "Wortel di Keranjang" (a + b - c), bila b == c jawabannya sama
dengan isi awal, sehingga menekan Jawab saja dianggap benar. Perbaikannya: `syarat = "a + b - c > 0 and b != c"`.

---

## Langkah 5. Mengisi 18 soal

**Pemilik:** UI/UX designer (data), Koordinator (naskah). **File:** `data/soal/<ID>.tres`, `data/bacaan/*.tres`.

Dua cara:
1. **Inspector:** New Resource > SoalData, isi field, simpan sebagai `data/soal/M-01-01.tres`.
2. **Skrip pembuat** (lebih cepat untuk banyak soal): skrip `extends SceneTree` yang membuat `SoalData.new()`,
   mengisi field, lalu `ResourceSaver.save(s, "res://data/soal/%s.tres" % s.id)`. Jalankan sekali dengan
   `--headless --script`. Setelah itu file .tres menjadi sumber kebenaran.

Pola soal per level (lihat `docs/soal/daftar_soal.md` untuk isi lengkap):

| Level | Hal baru | Contoh pola |
|---|---|---|
| 1 | Tambah / Ambil, 1 langkah (soal 1 = tutorial) | Ada a; tambah b. / Ada a; dimakan b. / Ada a; +b; -c |
| 2 | Ulangi = perkalian | n pohon x k apel. / n hari x k kue. / a awal + n x k |
| 3 | Bagi rata | total = x*3 ke 3 nampan. / ke 2 keranjang. / (a+b) ke 4 piring |
| 4 | Pindahkan + campuran, pengecoh | pindahkan b lalu tambah c. / Ulangi lalu pindahkan. / Kue Pesta Teh (3 langkah) |
| 5 | Teks fiksi | urutan kejadian, perubahan perasaan, amanat |
| 6 | Teks informasi | informasi tersurat, ide pokok, bagan proses |

**Perhatian:** saat disimpan, Godot mengurutkan kunci Dictionary secara alfabet. Karena itu `turunan`
tidak boleh bergantung pada turunan lain (tulis `"per": "(a + b) / 4"`, bukan `"per": "total / 4"`).

**Selesai bila:** Langkah 4 LULUS untuk 18 soal.

---

## Langkah 6. Autoload

**File:** `autoload/soal_db.gd` (P1), `autoload/game_state.gd` (P3), `autoload/sfx.gd` (P3). Tanpa `class_name`.

```gdscript
# SoalDB
const JUMLAH_LEVEL := 6
var semua: Array[SoalData]
func muat() -> void                     # baca data/soal/*.tres (juga *.tres.remap di build ekspor)
func soal_level(level: int) -> Array    # terurut menurut `urutan`
func area_level(level: int) -> String   # 1-4 "Hutan Angka", 5-6 "Taman Kata"
func siapkan(s: SoalData) -> SoalSiap   # pilih acak dari Pengecek.semua_kombinasi(s)

# GameState  (ConfigFile di user://progres.cfg; gagal simpan tidak boleh membuat game berhenti)
var BERKAS := "user://progres.cfg"      # var, supaya tes bisa memakai berkas lain
var level_terbuka := 1; var bintang := {}  # id soal -> bintang terbaik
var tutorial_selesai := false; var level_aktif := 1; var hasil_level: Array[int]; var level_baru_selesai := false
func muat(); func simpan(); func reset()
func mulai_level(level: int)
func catat_soal(id: String, n_bintang: int) -> bool   # true bila level selesai; membuka level berikutnya
func bintang_level(level) -> int; func total_bintang() -> int; func maks_bintang() -> int
func langkah_jam() -> int               # level_terbuka - 1, maks 6
func tamat() -> bool
func ganti_layar(path: String)          # tirai CanvasLayer memudar, lalu change_scene_to_file

# Sfx
var aktif := true
func putar(nama: String)                # pasang jalankan benar salah bintang klik
# Pakai assets/audio/sfx/<nama>.ogg|.wav bila ada; kalau tidak, buat AudioStreamWAV 16-bit dari gelombang sinus.
```

---

## Langkah 7. Tema, gambar pengganti, dan komponen umum

**Pemilik:** UI/UX designer (tema), Artist (placeholder). **File:** `ui/theme/tema.gd`, `ui/theme/dialog.gd`,
`ui/theme/baris_bintang.gd`, `ui/placeholder/gambar.gd`, `mimo.gd`, `latar.gd`, `jam_teh.gd`.

```gdscript
class_name Tema   # konstanta warna + TEKS_SOAL 26, TEKS_BACAAN 24, TINGGI_TOMBOL 72, TINGGI_TOMBOL_UTAMA 88, TINGGI_BLOK 72
static func kotak(warna, radius=14, tebal=0, warna_garis=TRANSPARENT, pad=10) -> StyleBoxFlat
static func buat() -> Theme
static func label(teks, ukuran=24, warna=TEKS) -> Label
static func tombol(teks, warna, ukuran=24, warna_teks=KREM) -> Button   # gaya "timbul", bunyi klik
static func panel_gelap(pad=12) -> StyleBoxFlat

class_name Gambar
static func tekstur(path) -> Texture2D          # null bila file belum ada (di-cache)
static func objek(ci: CanvasItem, jenis, pusat, ukuran)   # PNG bila ada, kalau tidak digambar
static func bintang(ci, pusat, r, terisi, latar_terang=false)
static func gembok(ci, pusat, ukuran)

class_name MimoGambar extends Control   # var ekspresi: "netral|senang|berpikir" (melompat kecil saat berubah)
class_name Latar extends Control        # var area: "Hutan Angka|Taman Kata"
class_name JamTeh extends Control       # var langkah: float 0-6; func maju_ke(target, durasi) -> Tween
class_name BarisBintang extends Control # maks, jumlah, ukuran, latar_terang; func muncul(n) (animasi + bunyi)
class_name Dialog extends Control       # func tampilkan(judul, pesan_bbcode, ekspresi, [[teks, warna, Callable]], bintang=-1); tutup(); tekan(i)
```

**Kunci "ganti aset tanpa ubah kode":** setiap fungsi gambar memeriksa `Gambar.tekstur("res://assets/art/...")`
dulu. Artist cukup menaruh PNG bernama sama (daftar nama ada di README).

**Ukuran sentuh:** pada 1600x720, 1 px kira-kira 0,55 dp di HP 6". Tombol utama 88 px ~ 48 dp.
Jangan membuat tombol yang disentuh anak di bawah 52 px.

---

## Langkah 8. Panggung

**Pemilik:** Programmer 3. **File:** `scenes/panggung/panggung.gd`, `wadah.gd`, `token_terbang.gd`, `Panggung.tscn`.

```gdscript
class_name Panggung extends Control
func siapkan(siap: SoalSiap)      # buat Wadah untuk setiap data.wadah
func atur_isi(isi: Dictionary)    # set jumlah tanpa animasi
func putar(ev: Dictionary)        # coroutine: animasikan satu peristiwa Interpreter (await)
```

Tata letak: bila wadah pertama `meja`, meja di atas dan sisanya sejajar di bawah; selain itu semua sejajar.
Animasi: Tambah = objek jatuh dari atas; Ambil = naik dan memudar; Pindah/Bagi = melengkung (sin), Bagi rata
dibagikan bergiliran seperti membagikan kartu; galat = wadah bergoyang merah; Jawab = semua wadah bersinar.
`Wadah.cadang` menghitung objek yang sedang terbang supaya posisi tumpukan tidak bertabrakan.

**Cek cepat:** scene tes kecil yang memanggil `siapkan()` lalu `putar()` untuk tiap peristiwa dari Interpreter.

---

## Langkah 9. Blok dan ruang susun

**Pemilik:** Programmer 2. **File:** `scenes/layar_soal/blok.gd`, `zona_blok.gd`, `item_palet.gd`, `panel_palet.gd`.

```gdscript
class_name Blok extends PanelContainer
const INFO := {tipe: {"nama","ikon","warna"}}
func setup(tipe: String, siap: SoalSiap) -> Blok
static func dari_data(d: Dictionary, siap: SoalSiap) -> Blok
static func gaya(tipe, warna, garis, tebal) -> StyleBoxFlat   # BENTUK beda per jenis: pil, kotak, miring (skew), tab, siku kiri tebal
func atur(kunci, nilai); func sorot(aktif: bool); func buang()
func ke_program(dengan_ref := true) -> Dictionary; func jumlah_blok() -> int
var zona_dalam: ZonaBlok   # hanya Ulangi

class_name ZonaBlok extends PanelContainer   # dalam=false: ruang susun; dalam=true: isi Ulangi
signal berubah; signal pesan(teks)
func akar() -> ZonaBlok
func sisipkan(data: Dictionary, indeks: int)  # data {"jenis_drag":"palet","tipe"} atau {"jenis_drag":"blok","blok"}
func tambah_dari_palet(tipe)   # ketuk: masuk ke Ulangi kosong terakhir bila ada
func penuh() -> bool           # batas maks_blok
func catat(); func urungkan(); func bisa_urungkan() -> bool; func muat(program: Array); func kosongkan()
func ke_program(dengan_ref := true) -> Array; func jumlah_blok() -> int
```

Aturan: Ulangi tidak boleh di dalam Ulangi. Setiap perubahan memanggil `akar().catat()` **sebelum** berubah
(itulah riwayat Urungkan). Seret blok ke panel palet = buang.

---

## Langkah 10. Mode blok

**Pemilik:** Programmer 2. **File:** `scenes/layar_soal/mode_blok.gd`.

```gdscript
class_name ModeBlok extends VBoxContainer
signal dijawab(benar: bool, pesan: String); signal pesan(teks: String); signal kunci(aktif: bool)
func setup(siap: SoalSiap) -> ModeBlok
func jalankan()                    # coroutine: Interpreter -> putar peristiwa -> sorot blok + kalimat aktif -> cek
func tunjukkan_hint(tahap: int)    # 1: sorot kalimat_penting + hint[0]; 2: "Langkah pertama: ..." + kedip palet
func pasang_solusi(); func tampilkan_jawaban(); func teks_penjelasan() -> String
var zona: ZonaBlok; var item_palet: Dictionary; var tombol_jalankan: Button
```

Tata letak: panel soal 470 px (teks + Mimo kecil + balon) | Panggung (expand) | palet 268 px (grid 2 kolom)
di atas; ruang susun (expand) | [Urungkan][Reset] + JALANKAN besar di bawah (244 px), kanan bawah dekat ibu jari.

---

## Langkah 11. Mode kartu

**Pemilik:** Programmer 3. **File:** `scenes/mode_kartu/mode_kartu.gd`, `kartu.gd`, `slot_kartu.gd`, `kolam_kartu.gd`, `ModeKartu.tscn`.

```gdscript
class_name ModeKartu extends HBoxContainer   # sinyal sama dengan ModeBlok
func setup(siap: SoalSiap) -> ModeKartu
func periksa_jawaban()     # kartu benar terkunci + kilau; salah bergoyang, kembali ke kolam, bukti disorot
func tunjukkan_hint(tahap) # 1: arahan; 2: sorot bukti untuk slot pertama yang belum terkunci
func pasang_jawaban(); func tampilkan_jawaban(); func teks_penjelasan() -> String
var slots: Array[SlotKartu]; var kartu_semua: Dictionary; var kolam: KolamKartu
```

Detail yang sering salah: lebar kartu di kolam dihitung dari panjang teks (maks 300 px) supaya kata tidak
terpotong; saat masuk slot, lebar minimumnya dinolkan supaya mengikuti lebar slot. Slot > 3 ditata dua kolom.

---

## Langkah 12. Layar soal

**Pemilik:** Programmer 2. **File:** `scenes/layar_soal/layar_soal.gd`, `tutorial.gd`, `LayarSoal.tscn`.

Alur: bar atas (< Peta, judul, bintang yang masih bisa didapat, ? Petunjuk) -> mode blok/kartu untuk soal ke-i.
- Benar: bintang = 3 - percobaan, dialog "Benar, hebat!" + animasi bintang.
- Salah ke-1/2: dialog "Belum tepat" + tombol "Buka petunjuk" dan "Coba lagi".
- Salah ke-3: pasang jawaban, dialog "Ayo lihat caranya" + penjelasan, 0 bintang, lanjut.
- Setelah soal ke-3: `GameState.catat_soal()` -> layar Hasil.
- Soal pertama level 1 (sekali saja): Tutorial 3 balon yang menyorot palet, ruang susun, JALANKAN.

---

## Langkah 13. Layar pendukung

**Pemilik:** Programmer 2. **File:** `scenes/layar/menu.gd, peta.gd, hasil.gd, tamat.gd, putar_hp.gd` + `.tscn`.

| Layar | Isi |
|---|---|
| Menu | Judul, Jam Teh (posisi jarum = progres), Mimo, Main/Lanjutkan, Suara, Mulai dari awal, keterangan tidak berafiliasi |
| Peta | Bingkai 1600x720 di tengah, 6 titik level di jalur berliku, gembok untuk level tertutup, level berikutnya berdenyut, bintang per level, total bintang |
| Hasil | Bintang tiap soal muncul satu per satu, jarum Jam Teh maju (hanya saat level pertama kali selesai) |
| Tamat | Konfeti (CPUParticles2D), jarum berputar, total bintang dari 54, Main lagi (angka diacak ulang otomatis) |
| PutarHp | Autoload CanvasLayer; muncul bila tinggi jendela > lebar |

---

## Langkah 14. Uji alur otomatis dan tinjauan tangkapan layar

**Pemilik:** Programmer 1. **File:** `tests/uji_alur.gd`, `tests/UjiAlur.tscn`.

Uji ini memainkan game dari Menu sampai Tamat: soal pertama setiap level sengaja salah sekali (harus 2 bintang),
satu soal salah 3 kali (harus 0 bintang), petunjuk 2 tahap, batas blok, Urungkan, **input sungguhan**
(ketuk dan seret dengan `Viewport.push_input`), simpan-muat, dan layar Putar HP.

```
godot --headless --path . res://tests/UjiAlur.tscn
godot --path . res://tests/UjiAlur.tscn -- --shots=D:/foto     # simpan 30 tangkapan layar
```

Tinjau tangkapan layar setiap kali tampilan berubah. Tangkapan layar inilah yang menemukan kata terpotong
di kartu, bintang kosong yang tidak terlihat di panel terang, dan ruang susun yang terlalu pendek.

**Jebakan penting:** skrip uji tidak boleh menjadi `current_scene`, karena `change_scene_to_file` akan menghapusnya
di tengah uji. Pindahkan `current_scene` ke node pengganti sebelum mulai.

---

## Langkah 15. Ekspor Web dan uji di HP

**Pemilik:** Programmer 3.

1. Editor > Manage Export Templates > Download (4.7.2.stable). Template ini tidak ikut repo.
2. `export_presets.cfg` sudah berisi preset **Web** dengan `variant/thread_support=false`,
   `exclude_filter="contoh/*, tests/*, docs/*"`, keluaran `build/web/index.html`.
3. `godot --headless --path . --export-release Web build/web/index.html`
4. Uji lokal: `python -m http.server -d build/web 8000`, buka dari HP di jaringan yang sama.
5. Zip isi `build/web/` lalu unggah ke itch.io: "played in the browser", mobile friendly, landscape, fullscreen button.
6. Ukur waktu muat dan fps di HP RAM 2 GB. Jika terlalu berat, cadangannya ekspor APK.

---

## Langkah 16. Mengganti placeholder dengan aset asli

**Pemilik:** Artist, UI/UX. Tidak ada kode yang perlu diubah; taruh file dengan nama di README
(`assets/art/...`, `assets/audio/sfx/...`), buka proyek supaya Godot mengimpor, lalu jalankan Langkah 14
dengan `--shots` untuk melihat hasilnya. Catat setiap aset luar di `CREDITS.md` dalam PR yang sama.

---

## Lampiran A. Kesalahan yang benar-benar terjadi saat membuat game ini

| Gejala | Penyebab | Perbaikan |
|---|---|---|
| Menekan Jawab saja dianggap benar | b == c pada soal a + b - c | Tambah syarat `b != c`; uji "Jawab saja harus salah" |
| Turunan bernilai null | Kunci Dictionary diurutkan saat .tres disimpan | Turunan hanya memakai parameter |
| Uji alur berhenti setelah Menu | Runner uji ikut terhapus oleh `change_scene` | Ganti `current_scene` ke node lain dulu |
| Error parse di lambda | `func(): a(); b()` dalam satu baris | Pakai fungsi bernama |
| "Cannot find member" di skrip uji | Variabel bertipe `Node` mengakses properti skrip | Pakai `var x = ...` tanpa tipe |
| Kata terpotong "menyembunyika n" | Kartu terlalu sempit | Lebar kartu dari panjang teks |
| Bintang kosong tidak terlihat | Garis putih di panel krem | Parameter `latar_terang` |
| Tombol "Coba lagi" salah ditekan uji | Anak yang `queue_free` masih terhitung | Saring `is_queued_for_deletion()` |
| Ekspor gagal | Template ekspor belum diunduh | Langkah 15 nomor 1 |

## Lampiran B. Prompt perbaikan error (templat)

```
(Kartu Konteks)
File: <path>
Antarmuka yang tidak boleh berubah: <tempel antarmuka langkah ini>
Godot 4.7.2 memberi error:
<tempel 5-10 baris error, termasuk nama file dan nomor baris>
Isi fungsi yang error:
<tempel hanya fungsi itu>
Perbaiki fungsi itu saja dan jelaskan penyebabnya dalam satu kalimat.
```

## Lampiran C. Prompt menambah soal baru

```
(Kartu Konteks)
Buat satu SoalData mode blok untuk level <n> dengan pola "<pola>".
Field: id, level, urutan, judul, teks dengan {placeholder}, tip, parameter (rentang kecil, hasil akhir <= 10 per blok),
turunan (hanya memakai parameter), syarat, objek, wadah, isi_awal, palet, maks_blok, cek (periksa SEMUA wadah),
solusi, kalimat_blok, kalimat_penting, hint (1 kalimat), penjelasan.
Tulis sebagai Dictionary GDScript. Pastikan menekan Jawab tanpa blok lain TIDAK lolos cek.
```

Setelah ditambahkan, jalankan `tests/uji_soal.gd`. Soal baru belum boleh masuk bila tes belum LULUS.
