class_name ProtoBlok
extends PanelContainer
## Satu blok perintah di ruang susun. Bisa diseret, angkanya diatur dengan + / -,
## wadahnya diganti dengan diketuk. Blok Ulangi punya ZonaBlok di dalamnya.

static var INFO := {
	"tambah": {"nama": "Tambah", "ikon": "+", "warna": Color("2fb5a5")},
	"ambil": {"nama": "Ambil", "ikon": "-", "warna": Color("e0566b")},
	"pindahkan": {"nama": "Pindahkan", "ikon": ">", "warna": Color("4a8fd9")},
	"bagi_rata": {"nama": "Bagi rata", "ikon": "÷", "warna": Color("d98a1f")},
	"ulangi": {"nama": "Ulangi", "ikon": "×", "warna": Color("8a5cc7")},
	"jawab": {"nama": "Jawab", "ikon": "=", "warna": Color("3b2a5c")},
}

var tipe := ""
var soal: Dictionary = {}
var nilai: Dictionary = {}
var zona_dalam: ProtoZonaBlok = null
var _isi: HBoxContainer
var _widget: Dictionary = {}
var _gaya_biasa: StyleBoxFlat
var _gaya_sorot: StyleBoxFlat


func setup(p_tipe: String, p_soal: Dictionary) -> ProtoBlok:
	tipe = p_tipe
	soal = p_soal
	var ids := _ids()
	match tipe:
		"tambah", "ambil":
			nilai = {"jumlah": 1, "wadah": ids[0]}
		"pindahkan":
			nilai = {"jumlah": 1, "dari": ids[0], "ke": ids[mini(1, ids.size() - 1)]}
		"bagi_rata":
			nilai = {"dari": ids[0], "n": mini(2, maxi(1, ids.size() - 1))}
		"ulangi":
			nilai = {"n": 2}
	_bangun()
	return self


func _ids() -> Array:
	return soal.wadah.map(func(w): return w.id)


func _nama_wadah(id: String) -> String:
	for w in soal.wadah:
		if w.id == id:
			return w.nama
	return id


func _bangun() -> void:
	var info: Dictionary = INFO[tipe]
	var warna: Color = info.warna
	_gaya_biasa = ProtoUiTheme.kotak(warna, 12, 3, warna.darkened(0.35), 6)
	_gaya_sorot = ProtoUiTheme.kotak(warna.lightened(0.2), 12, 5, ProtoUiTheme.KUNING, 6)
	add_theme_stylebox_override("panel", _gaya_biasa)
	custom_minimum_size = Vector2(0, 60)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	_isi = HBoxContainer.new()
	_isi.add_theme_constant_override("separation", 6)
	_isi.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_isi)
	_teks("%s %s" % [info.ikon, info.nama], 20)
	match tipe:
		"tambah":
			_angka("jumlah", 1, 10)
			_teks(soal.objek)
			_teks("ke")
			_pilih_wadah("wadah")
		"ambil":
			_angka("jumlah", 1, 10)
			_teks("dari")
			_pilih_wadah("wadah")
		"pindahkan":
			_angka("jumlah", 1, 10)
			_teks("dari")
			_pilih_wadah("dari")
			_teks("ke")
			_pilih_wadah("ke")
		"bagi_rata":
			_pilih_wadah("dari")
			_teks("ke")
			_angka("n", 1, maxi(1, soal.wadah.size() - 1))
			_teks("wadah")
		"ulangi":
			_angka("n", 1, 10)
			_teks("kali")
			zona_dalam = ProtoZonaBlok.new(true)
			zona_dalam.soal = soal
			_isi.add_child(zona_dalam)
	var hapus := Button.new()
	hapus.text = "x"
	hapus.tooltip_text = "Buang blok"
	hapus.focus_mode = Control.FOCUS_NONE
	hapus.mouse_filter = Control.MOUSE_FILTER_PASS
	hapus.custom_minimum_size = Vector2(34, 34)
	hapus.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hapus.add_theme_font_size_override("font_size", 16)
	for k in ["normal", "hover", "pressed"]:
		hapus.add_theme_stylebox_override(k, ProtoUiTheme.kotak(Color(0, 0, 0, 0.22 if k == "normal" else 0.4), 17, 0, Color.TRANSPARENT, 2))
	hapus.pressed.connect(queue_free)
	_isi.add_child(hapus)


func _teks(t: String, ukuran: int = 18) -> void:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.45))
	l.add_theme_constant_override("outline_size", 4)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_isi.add_child(l)


func _tombol_kecil(t: String) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.custom_minimum_size = Vector2(40, 42)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_stylebox_override("normal", ProtoUiTheme.kotak(Color(1, 1, 1, 0.25), 10, 0, Color.TRANSPARENT, 2))
	b.add_theme_stylebox_override("hover", ProtoUiTheme.kotak(Color(1, 1, 1, 0.4), 10, 0, Color.TRANSPARENT, 2))
	b.add_theme_stylebox_override("pressed", ProtoUiTheme.kotak(Color(1, 1, 1, 0.55), 10, 0, Color.TRANSPARENT, 2))
	return b


func _angka(kunci: String, mn: int, mx: int) -> void:
	var kurang := _tombol_kecil("-")
	var l := Label.new()
	l.add_theme_stylebox_override("normal", ProtoUiTheme.kotak(ProtoUiTheme.KREM, 8, 0, Color.TRANSPARENT, 4))
	l.add_theme_color_override("font_color", ProtoUiTheme.TEKS)
	l.add_theme_font_size_override("font_size", 22)
	l.custom_minimum_size = Vector2(38, 42)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.text = str(nilai[kunci])
	var tambah := _tombol_kecil("+")
	kurang.pressed.connect(_ubah_angka.bind(kunci, -1, mn, mx))
	tambah.pressed.connect(_ubah_angka.bind(kunci, 1, mn, mx))
	_isi.add_child(kurang)
	_isi.add_child(l)
	_isi.add_child(tambah)
	_widget[kunci] = l


func _ubah_angka(kunci: String, d: int, mn: int, mx: int) -> void:
	atur(kunci, clampi(int(nilai[kunci]) + d, mn, mx))


func _pilih_wadah(kunci: String) -> void:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.custom_minimum_size = Vector2(0, 42)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.tooltip_text = "Ketuk untuk ganti wadah"
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_stylebox_override("normal", ProtoUiTheme.kotak(ProtoUiTheme.KREM, 8, 0, Color.TRANSPARENT, 8))
	b.add_theme_stylebox_override("hover", ProtoUiTheme.kotak(Color.WHITE, 8, 0, Color.TRANSPARENT, 8))
	b.add_theme_stylebox_override("pressed", ProtoUiTheme.kotak(ProtoUiTheme.KUNING, 8, 0, Color.TRANSPARENT, 8))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, ProtoUiTheme.TEKS)
	b.text = _nama_wadah(nilai[kunci]) + " v"
	b.pressed.connect(_ganti_wadah.bind(kunci))
	_isi.add_child(b)
	_widget[kunci] = b


func _ganti_wadah(kunci: String) -> void:
	var ids := _ids()
	atur(kunci, ids[(ids.find(nilai[kunci]) + 1) % ids.size()])


## Mengatur nilai parameter dari kode (dipakai juga untuk memasang contoh susunan).
func atur(kunci: String, v) -> void:
	if not nilai.has(kunci):
		return
	nilai[kunci] = v
	var w = _widget.get(kunci)
	if w is Label:
		w.text = str(v)
	elif w is Button:
		w.text = _nama_wadah(v) + " v"


func sorot(aktif: bool) -> void:
	add_theme_stylebox_override("panel", _gaya_sorot if aktif else _gaya_biasa)


func ke_program() -> Dictionary:
	var d := nilai.duplicate()
	d["tipe"] = tipe
	d["ref"] = self
	if zona_dalam:
		d["isi"] = zona_dalam.ke_program()
	return d


# ---------------------------------------------------------------- seret & lepas

func _get_drag_data(_p: Vector2) -> Variant:
	var pv := ProtoBlok.new().setup(tipe, soal)
	for k in nilai:
		pv.atur(k, nilai[k])
	pv.modulate.a = 0.85
	set_drag_preview(pv)
	return {"jenis_drag": "blok", "blok": self}


func _zona() -> ProtoZonaBlok:
	var p := get_parent()
	while p != null and not (p is ProtoZonaBlok):
		p = p.get_parent()
	return p as ProtoZonaBlok


func _can_drop_data(_p: Vector2, data: Variant) -> bool:
	var z := _zona()
	return z != null and z.boleh(data)


func _drop_data(p: Vector2, data: Variant) -> void:
	_zona().sisipkan(data, get_index() + (1 if p.x > size.x / 2.0 else 0))
