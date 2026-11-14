class_name ProtoSoalBank
extends RefCounted
## Data soal prototipe (4 Matematika mode blok, 6 Bahasa Indonesia mode kartu)
## plus pengacak angka. Nanti bisa dipindah ke Resource SoalData (.tres).

static var BACAAN_TEKO := [
	"Sore itu aku membantu Mimo di Kebun Teh. Kami menyiapkan pesta untuk teman-teman. Meja sudah penuh dengan kue jahe dan roti madu. Mimo menyuruhku mengambil teko biru. Teko itu milik nenek Mimo. Teko itu sudah sangat tua.",
	"Aku berjalan cepat ke dapur. Aku ingin cepat kembali ke taman. Lantainya licin karena air hujan. Kakiku tergelincir. Teko biru jatuh ke lantai. Tutupnya retak kecil.",
	"Jantungku berdebar kencang. Aku takut Mimo marah. Aku ingin menyembunyikan teko itu di lemari. Tetapi aku teringat pesan ibuku. Ibu selalu bilang bahwa kejujuran itu penting.",
	'Aku membawa teko itu kepada Mimo. Suaraku pelan sekali. "Maaf, Mimo. Aku menjatuhkan teko nenekmu."',
	'Mimo memandang tutup yang retak. Lalu ia tersenyum. "Terima kasih sudah jujur," katanya. "Retak kecil ini bisa kita lem bersama."',
	"Kami merekatkan tutup teko dengan lem khusus. Teman-teman datang membawa bunga. Mimo menuang teh dari teko biru itu. Pesta teh tetap berjalan meriah. Hatiku terasa ringan. Aku senang telah berkata jujur.",
]

static var BACAAN_KEBUN := [
	"Teh adalah minuman hangat yang disukai banyak orang. Teh dibuat dari daun tanaman teh. Tanaman ini tumbuh baik di dataran tinggi. Udaranya sejuk dan hujannya cukup. Di Indonesia, banyak kebun teh berada di Jawa Barat. Kebun teh juga ada di Sumatra Utara dan Jawa Tengah.",
	"Petani memetik daun teh dengan teliti. Mereka tidak memetik semua daun. Mereka hanya memetik pucuk yang masih muda. Biasanya pucuk dipetik bersama dua helai daun di bawahnya. Daun muda menghasilkan teh yang lebih harum. Pucuk baru akan tumbuh lagi, sehingga daun bisa dipetik berkali-kali.",
	"Setelah dipetik, daun teh dibawa ke pabrik. Di sana daun dilayukan agar lemas. Kemudian daun digulung dengan mesin. Setelah itu daun dikeringkan sampai renyah. Langkahnya bisa sedikit berbeda untuk setiap jenis teh. Daun kering lalu dikemas dan dikirim ke toko. Di rumah, kita menyeduhnya dengan air panas.",
	"Jadi, secangkir teh yang kita minum sudah melewati perjalanan panjang dari kebun ke cangkir.",
]


static func semua() -> Array:
	return [
		{
			"id": "M-01", "mode": "blok", "area": "Hutan Angka", "judul": "Wortel di Keranjang",
			"teks": "Di keranjang ada {a} wortel. Mimo memetik {b} wortel lagi dan memasukkannya ke keranjang. Lalu Mimo memberi {c} wortel kepada Tupai Kecil. Berapa wortel di keranjang sekarang?",
			"parameter": {"a": [2, 6], "b": [2, 6], "c": [1, 4]},
			"turunan": {"hasil": "a + b - c"},
			"syarat": "a + b - c > 0",
			"objek": "wortel",
			"wadah": [{"id": "keranjang", "nama": "Keranjang", "jenis": "keranjang"}],
			"isi_awal": {"keranjang": "a"},
			"palet": ["tambah", "ambil", "jawab"],
			"cek": "keranjang == a + b - c",
			"solusi": [
				{"tipe": "tambah", "jumlah": "b", "wadah": "keranjang"},
				{"tipe": "ambil", "jumlah": "c", "wadah": "keranjang"},
				{"tipe": "jawab"},
			],
			"tip": "Halo, aku Mimo! Seret blok dari palet ke ruang susun, atau ketuk saja bloknya. Atur angka dengan + dan -, taruh Jawab di akhir, lalu tekan JALANKAN.",
			"penjelasan": "Wortel bertambah {b}, lalu berkurang {c}. Jadi {a} + {b} - {c} = {hasil} wortel.",
		},
		{
			"id": "M-02", "mode": "blok", "area": "Hutan Angka", "judul": "Panen Apel",
			"teks": "Di Hutan Angka ada {n} pohon apel. Mimo memetik {k} apel dari setiap pohon dan memasukkan semuanya ke keranjang. Berapa apel di keranjang sekarang?",
			"parameter": {"n": [3, 5], "k": [2, 6]},
			"turunan": {"hasil": "n * k"},
			"syarat": "true",
			"objek": "apel",
			"wadah": [{"id": "keranjang", "nama": "Keranjang", "jenis": "keranjang"}],
			"isi_awal": {},
			"palet": ["tambah", "ulangi", "jawab"],
			"cek": "keranjang == n * k",
			"solusi": [
				{"tipe": "ulangi", "n": "n", "isi": [{"tipe": "tambah", "jumlah": "k", "wadah": "keranjang"}]},
				{"tipe": "jawab"},
			],
			"tip": "Memetik {k} apel sebanyak {n} kali? Pakai blok Ulangi, lalu taruh blok Tambah di dalam kotaknya.",
			"penjelasan": "{n} pohon x {k} apel = {hasil} apel. Perkalian adalah penjumlahan yang diulang.",
		},
		{
			"id": "M-03", "mode": "blok", "area": "Hutan Angka", "judul": "Cangkir untuk Tamu",
			"teks": "Ada {total} cangkir teh di meja. Mimo membagi rata semua cangkir ke 3 nampan untuk para tamu. Berapa cangkir di setiap nampan?",
			"parameter": {"x": [2, 6]},
			"turunan": {"total": "x * 3"},
			"syarat": "true",
			"objek": "cangkir",
			"wadah": [
				{"id": "meja", "nama": "Meja", "jenis": "meja"},
				{"id": "nampan_1", "nama": "Nampan 1", "jenis": "nampan"},
				{"id": "nampan_2", "nama": "Nampan 2", "jenis": "nampan"},
				{"id": "nampan_3", "nama": "Nampan 3", "jenis": "nampan"},
			],
			"isi_awal": {"meja": "total"},
			"palet": ["ambil", "bagi_rata", "jawab"],
			"cek": "meja == 0 and nampan_1 == x and nampan_2 == x and nampan_3 == x",
			"solusi": [
				{"tipe": "bagi_rata", "dari": "meja", "n": "3"},
				{"tipe": "jawab"},
			],
			"tip": "Blok Bagi rata membagi isi satu wadah sama banyak ke beberapa wadah lain. Ke berapa wadah ya?",
			"penjelasan": "{total} cangkir dibagi rata ke 3 nampan = {x} cangkir di setiap nampan.",
		},
		{
			"id": "M-04", "mode": "blok", "area": "Hutan Angka", "judul": "Kue Pesta Teh",
			"teks": "Mimo memanggang {nampan} nampan kue. Setiap nampan berisi {per_nampan} kue. Sebanyak {dimakan} kue dimakan tamu pesta teh. Sisa kue dibagi rata ke dalam 3 keranjang. Berapa kue di setiap keranjang?",
			"parameter": {"nampan": [3, 5], "per_nampan": [4, 8], "dimakan": [2, 9]},
			"turunan": {"total": "nampan * per_nampan", "sisa": "nampan * per_nampan - dimakan", "per": "(nampan * per_nampan - dimakan) / 3"},
			"syarat": "(nampan * per_nampan - dimakan) % 3 == 0 and nampan * per_nampan - dimakan > 0",
			"objek": "kue",
			"wadah": [
				{"id": "meja", "nama": "Meja", "jenis": "meja"},
				{"id": "keranjang_1", "nama": "Keranjang 1", "jenis": "keranjang"},
				{"id": "keranjang_2", "nama": "Keranjang 2", "jenis": "keranjang"},
				{"id": "keranjang_3", "nama": "Keranjang 3", "jenis": "keranjang"},
			],
			"isi_awal": {},
			"palet": ["tambah", "ambil", "pindahkan", "bagi_rata", "ulangi", "jawab"],
			"cek": "meja == 0 and keranjang_1 == per and keranjang_2 == per and keranjang_3 == per",
			"solusi": [
				{"tipe": "ulangi", "n": "nampan", "isi": [{"tipe": "tambah", "jumlah": "per_nampan", "wadah": "meja"}]},
				{"tipe": "ambil", "jumlah": "dimakan", "wadah": "meja"},
				{"tipe": "bagi_rata", "dari": "meja", "n": "3"},
				{"tipe": "jawab"},
			],
			"tip": "Soal ini punya tiga langkah: memanggang, dimakan, lalu dibagi. Kerjakan satu per satu, ya!",
			"penjelasan": "{nampan} x {per_nampan} = {total} kue. {total} - {dimakan} = {sisa} kue. {sisa} dibagi 3 = {per} kue di setiap keranjang.",
		},
		{
			"id": "B-05-1", "mode": "kartu", "area": "Taman Kata", "judul": "Teko Biru Nenek",
			"bacaan_judul": "Teko Biru Nenek", "bacaan": BACAAN_TEKO,
			"pertanyaan": "Susun urutan kejadian dalam cerita! Seret kartu ke slot 1 sampai 4.",
			"slot": [{"label": "1", "jawaban": "B"}, {"label": "2", "jawaban": "A"}, {"label": "3", "jawaban": "C"}, {"label": "4", "jawaban": "D"}],
			"kartu": [
				{"id": "A", "teks": "Kakiku tergelincir dan teko jatuh.", "bukti": "Kakiku tergelincir."},
				{"id": "B", "teks": "Mimo menyuruhku mengambil teko biru.", "bukti": "Mimo menyuruhku mengambil teko biru."},
				{"id": "C", "teks": "Aku mengaku kepada Mimo.", "bukti": "Aku membawa teko itu kepada Mimo."},
				{"id": "D", "teks": "Kami merekatkan tutup teko bersama.", "bukti": "Kami merekatkan tutup teko dengan lem khusus."},
				{"id": "E", "teks": "Aku menyembunyikan teko di lemari.", "bukti": "Aku ingin menyembunyikan teko itu di lemari."},
			],
			"penjelasan": "Urutannya: Mimo menyuruh mengambil teko, kaki tergelincir, aku mengaku, lalu tutup teko direkatkan. Kartu 'menyembunyikan teko' salah karena tokoh hanya [i]ingin[/i] menyembunyikan, tidak melakukannya.",
		},
		{
			"id": "B-05-2", "mode": "kartu", "area": "Taman Kata", "judul": "Teko Biru Nenek",
			"bacaan_judul": "Teko Biru Nenek", "bacaan": BACAAN_TEKO,
			"pertanyaan": "Bagaimana perasaan \"aku\" berubah? Taruh kartu perasaan di slot yang tepat.",
			"slot": [{"label": "Saat teko jatuh", "jawaban": "takut"}, {"label": "Di akhir cerita", "jawaban": "lega"}],
			"kartu": [
				{"id": "takut", "teks": "Takut", "bukti": "Aku takut Mimo marah."},
				{"id": "lega", "teks": "Lega", "bukti": "Hatiku terasa ringan."},
				{"id": "marah", "teks": "Marah"},
				{"id": "bosan", "teks": "Bosan"},
			],
			"penjelasan": "Saat teko jatuh: takut (\"Aku takut Mimo marah.\"). Di akhir cerita: lega (\"Hatiku terasa ringan.\").",
		},
		{
			"id": "B-05-3", "mode": "kartu", "area": "Taman Kata", "judul": "Teko Biru Nenek",
			"bacaan_judul": "Teko Biru Nenek", "bacaan": BACAAN_TEKO,
			"pertanyaan": "Apa amanat cerita ini? Taruh kartu yang tepat di slot Amanat.",
			"slot": [{"label": "Amanat", "jawaban": "jujur"}],
			"kartu": [
				{"id": "jujur", "teks": "Berkata jujur meskipun takut dimarahi.", "bukti": "Aku senang telah berkata jujur."},
				{"id": "licin", "teks": "Jangan berjalan di lantai yang licin."},
				{"id": "lemari", "teks": "Teko tua sebaiknya disimpan di lemari."},
			],
			"penjelasan": "Amanat adalah pesan untuk pembaca. Tokoh aku memilih jujur walau takut, dan hatinya menjadi ringan.",
		},
		{
			"id": "B-06-1", "mode": "kartu", "area": "Taman Kata", "judul": "Dari Kebun ke Cangkir",
			"bacaan_judul": "Dari Kebun ke Cangkir", "bacaan": BACAAN_KEBUN,
			"pertanyaan": "Bagian tanaman apa yang dipetik petani?",
			"slot": [{"label": "Yang dipetik", "jawaban": "pucuk"}],
			"kartu": [
				{"id": "pucuk", "teks": "Pucuk muda dan dua helai daun di bawahnya", "bukti": "Biasanya pucuk dipetik bersama dua helai daun di bawahnya."},
				{"id": "semua", "teks": "Semua daun"},
				{"id": "batang", "teks": "Batang muda"},
				{"id": "akar", "teks": "Akar"},
			],
			"penjelasan": "Informasinya tertulis di paragraf 2: pucuk dipetik bersama dua helai daun di bawahnya.",
		},
		{
			"id": "B-06-2", "mode": "kartu", "area": "Taman Kata", "judul": "Dari Kebun ke Cangkir",
			"bacaan_judul": "Dari Kebun ke Cangkir", "bacaan": BACAAN_KEBUN,
			"pertanyaan": "Tentukan ide pokok paragraf 1, 2, dan 3!",
			"slot": [{"label": "Paragraf 1", "jawaban": "p1"}, {"label": "Paragraf 2", "jawaban": "p2"}, {"label": "Paragraf 3", "jawaban": "p3"}],
			"kartu": [
				{"id": "p1", "teks": "Tanaman teh tumbuh baik di dataran tinggi.", "bukti": "Tanaman ini tumbuh baik di dataran tinggi."},
				{"id": "p2", "teks": "Petani hanya memetik pucuk teh yang muda.", "bukti": "Mereka hanya memetik pucuk yang masih muda."},
				{"id": "p3", "teks": "Daun teh diolah di pabrik sebelum diseduh.", "bukti": "Setelah dipetik, daun teh dibawa ke pabrik."},
				{"id": "x", "teks": "Teh adalah minuman hangat yang disukai banyak orang."},
			],
			"penjelasan": "Ide pokok adalah gagasan utama satu paragraf. Kartu 'Teh adalah minuman hangat' hanya kalimat pembuka, bukan ide pokok.",
		},
		{
			"id": "B-06-3", "mode": "kartu", "area": "Taman Kata", "judul": "Dari Kebun ke Cangkir",
			"bacaan_judul": "Dari Kebun ke Cangkir", "bacaan": BACAAN_KEBUN,
			"pertanyaan": "Lengkapi bagan perjalanan teh dari kebun ke cangkir!",
			"slot": [{"label": "1", "jawaban": "petik"}, {"label": "2", "jawaban": "layu"}, {"label": "3", "jawaban": "gulung"}, {"label": "4", "jawaban": "kering"}, {"label": "5", "jawaban": "seduh"}],
			"kartu": [
				{"id": "kering", "teks": "Dikeringkan", "bukti": "Setelah itu daun dikeringkan sampai renyah."},
				{"id": "petik", "teks": "Dipetik pucuknya", "bukti": "Petani memetik daun teh dengan teliti."},
				{"id": "gulung", "teks": "Digulung", "bukti": "Kemudian daun digulung dengan mesin."},
				{"id": "seduh", "teks": "Diseduh", "bukti": "Di rumah, kita menyeduhnya dengan air panas."},
				{"id": "layu", "teks": "Dilayukan", "bukti": "Di sana daun dilayukan agar lemas."},
			],
			"penjelasan": "Urutannya: dipetik, dilayukan, digulung, dikeringkan, lalu diseduh di rumah.",
		},
	]


## Menyalin soal lalu mengisi angka acak, teks jadi, dan isi awal wadah.
static func siapkan(asli: Dictionary) -> Dictionary:
	var s: Dictionary = asli.duplicate(true)
	if s.mode != "blok":
		return s
	var nilai := acak_parameter(s)
	s["nilai"] = nilai
	s["teks_jadi"] = isi_template(s.teks, nilai, true)
	s["tip_jadi"] = isi_template(s.get("tip", ""), nilai, false)
	s["penjelasan_jadi"] = isi_template(s.get("penjelasan", ""), nilai, false)
	var awal := {}
	for w in s.wadah:
		var v = s.isi_awal.get(w.id, 0)
		if v is String:
			v = evaluasi(v, nilai)
		awal[w.id] = int(v)
	s["isi_awal_jadi"] = awal
	return s


static func acak_parameter(s: Dictionary) -> Dictionary:
	var nilai := {}
	for coba in 500:
		nilai = {}
		for k in s.parameter:
			var r: Array = s.parameter[k]
			nilai[k] = randi_range(r[0], r[1])
		if evaluasi(s.get("syarat", "true"), nilai) == true:
			break
	for k in s.get("turunan", {}):
		nilai[k] = evaluasi(s.turunan[k], nilai)
	return nilai


static func isi_template(teks: String, nilai: Dictionary, tebal: bool) -> String:
	for k in nilai:
		teks = teks.replace("{%s}" % k, ("[b]%s[/b]" if tebal else "%s") % str(nilai[k]))
	return teks


static func evaluasi(ekspr: String, vars: Dictionary):
	var e := Expression.new()
	if e.parse(ekspr, PackedStringArray(vars.keys())) != OK:
		push_error("Ekspresi tidak valid: %s (%s)" % [ekspr, e.get_error_text()])
		return null
	var hasil = e.execute(vars.values(), null, false)
	if e.has_execute_failed():
		push_error("Ekspresi gagal: %s" % ekspr)
		return null
	return hasil
