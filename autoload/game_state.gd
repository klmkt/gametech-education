extends Node
## Autoload GameState: level terbuka, bintang terbaik per soal, simpan dan muat.
## Simpan memakai ConfigFile di user:// (di Web: IndexedDB). Jika gagal, game tetap jalan.

## Uji otomatis memakai berkas lain supaya progres pemain tidak terhapus.
var BERKAS := "user://progres.cfg"
const JUMLAH_LEVEL := 6

var level_terbuka := 1
## id soal -> bintang terbaik (0-3)
var bintang: Dictionary = {}
var tutorial_selesai := false

## Level yang sedang dimainkan dan bintang tiap soal di permainan ini.
var level_aktif := 1
var hasil_level: Array[int] = []
## Diisi layar Hasil: true bila level ini baru pertama kali selesai (jarum jam maju).
var level_baru_selesai := false


var _tirai: ColorRect
var _berpindah := false


func _ready() -> void:
	muat()
	var lapis := CanvasLayer.new()
	lapis.layer = 100
	add_child(lapis)
	_tirai = ColorRect.new()
	_tirai.color = Color("231640")
	_tirai.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tirai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tirai.modulate.a = 0.0
	lapis.add_child(_tirai)


## Pindah layar dengan efek memudar.
func ganti_layar(path: String) -> void:
	if _berpindah:
		return
	_berpindah = true
	_tirai.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(_tirai, "modulate:a", 1.0, 0.2)
	await tw.finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	tw = create_tween()
	tw.tween_property(_tirai, "modulate:a", 0.0, 0.25)
	await tw.finished
	_tirai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_berpindah = false


func muat() -> void:
	var c := ConfigFile.new()
	if c.load(BERKAS) != OK:
		return
	level_terbuka = clampi(int(c.get_value("progres", "level_terbuka", 1)), 1, JUMLAH_LEVEL + 1)
	bintang = c.get_value("progres", "bintang", {})
	tutorial_selesai = bool(c.get_value("progres", "tutorial_selesai", false))


func simpan() -> void:
	var c := ConfigFile.new()
	c.set_value("progres", "level_terbuka", level_terbuka)
	c.set_value("progres", "bintang", bintang)
	c.set_value("progres", "tutorial_selesai", tutorial_selesai)
	var err := c.save(BERKAS)
	if err != OK:
		push_warning("Progres tidak bisa disimpan (%s); game tetap jalan." % error_string(err))


func reset() -> void:
	level_terbuka = 1
	bintang.clear()
	tutorial_selesai = false
	simpan()


func mulai_level(level: int) -> void:
	level_aktif = level
	hasil_level.clear()


## Dipanggil setiap soal selesai. Mengembalikan true bila level juga selesai.
func catat_soal(id: String, n_bintang: int) -> bool:
	hasil_level.append(n_bintang)
	bintang[id] = maxi(int(bintang.get(id, 0)), n_bintang)
	var selesai := hasil_level.size() >= SoalDB.soal_level(level_aktif).size()
	if selesai:
		level_baru_selesai = level_aktif >= level_terbuka
		level_terbuka = maxi(level_terbuka, level_aktif + 1)
	simpan()
	return selesai


func bintang_level(level: int) -> int:
	var n := 0
	for s in SoalDB.soal_level(level):
		n += int(bintang.get(s.id, 0))
	return n


func total_bintang() -> int:
	var n := 0
	for v in bintang.values():
		n += int(v)
	return n


func maks_bintang() -> int:
	return SoalDB.semua.size() * 3


## Jumlah langkah jarum Jam Teh (0-6) = level yang sudah selesai.
func langkah_jam() -> int:
	return clampi(level_terbuka - 1, 0, JUMLAH_LEVEL)


func tamat() -> bool:
	return level_terbuka > JUMLAH_LEVEL
