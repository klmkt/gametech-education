extends Node
## Autoload SoalDB: memuat semua SoalData dari data/soal/ dan mengisi angka acak.

const FOLDER := "res://data/soal/"
const JUMLAH_LEVEL := 6

## level (1-6) -> Array[SoalData] terurut
var per_level: Dictionary = {}
var semua: Array[SoalData] = []


func _ready() -> void:
	muat()


func muat() -> void:
	semua.clear()
	per_level.clear()
	var dir := DirAccess.open(FOLDER)
	if dir == null:
		push_error("Folder soal tidak ditemukan: " + FOLDER)
		return
	for f in dir.get_files():
		# Di build ekspor, .tres bisa muncul sebagai .tres.remap
		var nama := f.trim_suffix(".remap")
		if not nama.ends_with(".tres"):
			continue
		var s := load(FOLDER + nama) as SoalData
		if s == null:
			push_error("Bukan SoalData: " + nama)
			continue
		semua.append(s)
	semua.sort_custom(func(a, b): return a.level * 10 + a.urutan < b.level * 10 + b.urutan)
	for s in semua:
		if not per_level.has(s.level):
			per_level[s.level] = []
		per_level[s.level].append(s)


func soal_level(level: int) -> Array:
	return per_level.get(level, [])


func area_level(level: int) -> String:
	return "Hutan Angka" if level <= 4 else "Taman Kata"


## Memilih satu kombinasi angka acak yang valid (dari semua kombinasi yang memenuhi syarat).
func siapkan(s: SoalData) -> SoalSiap:
	if s.mode != "blok":
		return SoalSiap.new(s, {})
	var kombinasi := Pengecek.semua_kombinasi(s)
	if kombinasi.is_empty():
		push_error("Soal %s: tidak ada angka yang memenuhi syarat" % s.id)
		return SoalSiap.new(s, {})
	return SoalSiap.new(s, kombinasi.pick_random())
