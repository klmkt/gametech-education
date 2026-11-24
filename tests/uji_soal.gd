extends SceneTree
## Uji semua soal di data/soal/, termasuk SETIAP kombinasi angka acak.
## Jalankan dari folder proyek:
##   godot --headless --path . --script res://tests/uji_soal.gd
## Keluar dengan kode 0 bila lulus, 1 bila ada yang gagal.

const TIPE_BLOK := ["tambah", "ambil", "pindahkan", "bagi_rata", "ulangi", "jawab"]
const JENIS_WADAH := ["meja", "keranjang", "nampan", "piring"]
const OBJEK := ["kue", "wortel", "apel", "cangkir", "teko"]
const MAKS_ANGKA := 10  # batas tombol +/- di blok

var gagal := 0
var peringatan := 0


func salah(id: String, pesan: String) -> void:
	gagal += 1
	print("  GAGAL  %s: %s" % [id, pesan])


func awas(id: String, pesan: String) -> void:
	peringatan += 1
	print("  AWAS   %s: %s" % [id, pesan])


func _init() -> void:
	var semua: Array[SoalData] = []
	var dir := DirAccess.open("res://data/soal/")
	for f in dir.get_files():
		if f.ends_with(".tres"):
			semua.append(load("res://data/soal/" + f))
	print("Menguji %d soal" % semua.size())
	var posisi := {}
	for s in semua:
		var kunci := "%d-%d" % [s.level, s.urutan]
		if posisi.has(kunci):
			salah(s.id, "level %d urutan %d dipakai juga oleh %s" % [s.level, s.urutan, posisi[kunci]])
		posisi[kunci] = s.id
		if s.kompetensi == "" or s.kompetensi.begins_with("("):
			awas(s.id, "kode kompetensi belum diisi")
		if s.hint.is_empty():
			salah(s.id, "hint kosong")
		if s.mode == "blok":
			uji_blok(s)
		else:
			uji_kartu(s)
	for level in range(1, 7):
		for u in range(1, 4):
			if not posisi.has("%d-%d" % [level, u]):
				salah("level %d" % level, "soal urutan %d tidak ada" % u)
	print("")
	print("HASIL: %s (gagal %d, peringatan %d)" % ["LULUS" if gagal == 0 else "GAGAL", gagal, peringatan])
	quit(0 if gagal == 0 else 1)


func uji_blok(s: SoalData) -> void:
	var ids: Array = s.wadah.map(func(w): return w.id)
	if ids.is_empty():
		salah(s.id, "tidak ada wadah")
		return
	if not s.objek in OBJEK:
		salah(s.id, "objek tidak dikenal: " + s.objek)
	for w in s.wadah:
		if not w.get("jenis", "") in JENIS_WADAH:
			salah(s.id, "jenis wadah tidak dikenal: %s" % w)
		if not w.has("nama"):
			salah(s.id, "wadah tanpa nama: %s" % w)
	# Nama yang dipakai bersama di ekspresi cek tidak boleh bentrok
	var nama_vars: Array = s.parameter.keys() + s.turunan.keys() + ids
	for n in nama_vars:
		if nama_vars.count(n) > 1:
			salah(s.id, "nama '%s' dipakai lebih dari sekali (parameter/turunan/wadah)" % n)
			break
	for t in s.palet:
		if not t in TIPE_BLOK:
			salah(s.id, "tipe blok tidak dikenal di palet: " + t)
	if not "jawab" in s.palet:
		salah(s.id, "palet tidak punya Jawab")
	_cek_tipe_solusi(s, s.solusi)
	var n_kalimat := Pengecek.pecah_kalimat(s.teks).size()
	for t in s.kalimat_blok:
		if int(s.kalimat_blok[t]) >= n_kalimat:
			salah(s.id, "kalimat_blok[%s] = %d, padahal hanya ada %d kalimat" % [t, s.kalimat_blok[t], n_kalimat])
	for i in s.kalimat_penting:
		if i >= n_kalimat:
			salah(s.id, "kalimat_penting %d di luar jumlah kalimat %d" % [i, n_kalimat])
	if _hitung_blok(s.solusi) > s.maks_blok:
		salah(s.id, "solusi memakai %d blok, maks_blok %d" % [_hitung_blok(s.solusi), s.maks_blok])

	var kombinasi := Pengecek.semua_kombinasi(s)
	if kombinasi.is_empty():
		salah(s.id, "tidak ada kombinasi angka yang memenuhi syarat")
		return
	var gagal_awal := gagal
	for nilai in kombinasi:
		if gagal - gagal_awal >= 3:
			print("  ...    %s: berhenti setelah 3 kegagalan" % s.id)
			break
		_uji_satu(s, nilai, ids)
	print("  ok     %s  (%d kombinasi angka)" % [s.id, kombinasi.size()] if gagal == gagal_awal else "")


func _uji_satu(s: SoalData, nilai: Dictionary, ids: Array) -> void:
	var label := "%s %s" % [s.id, nilai]
	for k in nilai:
		if nilai[k] == null:
			salah(label, "turunan '%s' gagal dihitung (turunan hanya boleh memakai parameter)" % k)
			return
		if typeof(nilai[k]) != TYPE_INT:
			salah(label, "nilai '%s' bukan bilangan bulat" % k)
	var siap := SoalSiap.new(s, nilai)
	for teks in [" ".join(siap.kalimat), siap.isi(s.penjelasan), siap.isi(s.tip), siap.isi(" ".join(s.hint))]:
		if "{" in teks:
			salah(label, "ada {placeholder} yang tidak terisi: " + teks)
			return
	for id in siap.isi_awal:
		if siap.isi_awal[id] < 0:
			salah(label, "isi awal %s negatif" % id)
	var program := siap.program_solusi()
	if not _angka_wajar(label, program, ids.size()):
		return
	var hasil := Interpreter.jalankan(program, siap.isi_awal, siap.id_wadah, siap.nama_wadah)
	if hasil.galat != "":
		salah(label, "solusi galat: " + hasil.galat)
	elif not hasil.dijawab:
		salah(label, "solusi tidak berakhir dengan Jawab")
	elif not siap.cek(hasil.isi):
		salah(label, "solusi tidak lolos cek. Isi: %s" % hasil.isi)
	# Menekan Jawab tanpa berbuat apa-apa tidak boleh dianggap benar
	var kosong := Interpreter.jalankan([{"tipe": "jawab"}], siap.isi_awal, siap.id_wadah)
	if siap.cek(kosong.isi):
		salah(label, "cek sudah benar tanpa satu blok pun")


func _angka_wajar(label: String, program: Array, n_wadah: int) -> bool:
	for b in program:
		match b.tipe:
			"tambah", "ambil", "pindahkan":
				if b.jumlah < 1 or b.jumlah > MAKS_ANGKA:
					salah(label, "jumlah %d di blok %s di luar 1-%d (tidak bisa diatur pemain)" % [b.jumlah, b.tipe, MAKS_ANGKA])
					return false
			"ulangi":
				if b.n < 1 or b.n > MAKS_ANGKA:
					salah(label, "Ulangi %d kali di luar 1-%d" % [b.n, MAKS_ANGKA])
					return false
				if not _angka_wajar(label, b.isi, n_wadah):
					return false
			"bagi_rata":
				if b.n < 1 or b.n > n_wadah - 1:
					salah(label, "Bagi rata ke %d wadah, padahal wadah tujuan hanya %d" % [b.n, n_wadah - 1])
					return false
	return true


func _cek_tipe_solusi(s: SoalData, daftar: Array) -> void:
	for b in daftar:
		if not b.tipe in s.palet:
			salah(s.id, "solusi memakai blok '%s' yang tidak ada di palet" % b.tipe)
		if b.tipe == "ulangi":
			_cek_tipe_solusi(s, b.get("isi", []))


func _hitung_blok(daftar: Array) -> int:
	var n := 0
	for b in daftar:
		n += 1 + _hitung_blok(b.get("isi", []))
	return n


func uji_kartu(s: SoalData) -> void:
	if s.bacaan == null or s.bacaan.paragraf.is_empty():
		salah(s.id, "bacaan kosong")
		return
	var teks := " ".join(s.bacaan.paragraf)
	if "[" in teks or "]" in teks:
		salah(s.id, "bacaan memuat [ ] yang bentrok dengan BBCode")
	var jumlah_kata := teks.split(" ", false).size()
	if jumlah_kata < 120 or jumlah_kata > 220:
		awas(s.id, "bacaan %d kata (GDD: 150-200)" % jumlah_kata)
	var ids := {}
	for k in s.kartu:
		if ids.has(k.id):
			salah(s.id, "id kartu ganda: " + k.id)
		ids[k.id] = k
		var b: String = k.get("bukti", "")
		if b != "" and not b in teks:
			salah(s.id, "bukti kartu %s tidak ditemukan persis di bacaan: \"%s\"" % [k.id, b])
	var dipakai := {}
	for sl in s.slot:
		if not ids.has(sl.jawaban):
			salah(s.id, "jawaban slot '%s' bukan id kartu" % sl.label)
			continue
		if dipakai.has(sl.jawaban):
			salah(s.id, "kartu %s menjadi jawaban dua slot" % sl.jawaban)
		dipakai[sl.jawaban] = true
		if ids[sl.jawaban].get("bukti", "") == "":
			salah(s.id, "kartu jawaban %s tidak punya kalimat bukti" % sl.jawaban)
	if s.kartu.size() <= s.slot.size():
		awas(s.id, "tidak ada kartu pengecoh")
	print("  ok     %s  (%d slot, %d kartu)" % [s.id, s.slot.size(), s.kartu.size()])
