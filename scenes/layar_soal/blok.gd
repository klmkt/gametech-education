class_name Blok
extends PanelContainer
## Satu blok perintah di ruang susun. Bisa diseret, angkanya diatur dengan + / -,
## wadahnya diganti dengan diketuk. Blok Ulangi punya ZonaBlok di dalamnya.
## Bentuk dan ikon berbeda per jenis (bukan hanya warna), sesuai GDD.

const INFO := {
	"tambah": {"nama": "Tambah", "ikon": "+", "warna": Color("2fb5a5")},
	"ambil": {"nama": "Ambil", "ikon": "-", "warna": Color("e0566b")},
	"pindahkan": {"nama": "Pindahkan", "ikon": ">", "warna": Color("4a8fd9")},
	"bagi_rata": {"nama": "Bagi rata", "ikon": "÷", "warna": Color("d98a1f")},
	"ulangi": {"nama": "Ulangi", "ikon": "×", "warna": Color("8a5cc7")},
	"jawab": {"nama": "Jawab", "ikon": "=", "warna": Color("3b2a5c")},
}
const MAKS_ANGKA := 10

var tipe := ""
var siap: SoalSiap
var nilai: Dictionary = {}
var zona_dalam: ZonaBlok = null
var _isi: HBoxContainer
var _widget: Dictionary = {}
var _gaya_biasa: StyleBoxFlat
var _gaya_sorot: StyleBoxFlat


func setup(p_tipe: String, p_siap: SoalSiap) -> Blok:
	tipe = p_tipe
	siap = p_siap
	var ids := siap.id_wadah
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


## Membuat blok dari data program (angka sudah berupa int, wadah berupa id).
static func dari_data(d: Dictionary, p_siap: SoalSiap) -> Blok:
	var b := Blok.new().setup(d.tipe, p_siap)
	for k in d:
		if k != "tipe" and k != "isi" and k != "ref":
			b.atur(k, d[k])
	for c in d.get("isi", []):
		b.zona_dalam.tambah_blok(Blok.dari_data(c, p_siap))
	return b


static func gaya(p_tipe: String, warna: Color, garis: Color, tebal: int) -> StyleBoxFlat:
	var s := Tema.kotak(warna, 14, tebal, garis, 8)
	match p_tipe:
		"tambah":
			s.set_corner_radius_all(30)
		"ambil":
			s.set_corner_radius_all(4)
		"pindahkan":
			s.skew = Vector2(0.12, 0)
			s.set_corner_radius_all(8)
		"bagi_rata":
			s.corner_radius_bottom_left = 0
			s.corner_radius_bottom_right = 0
			s.corner_radius_top_left = 24
			s.corner_radius_top_right = 24
		"ulangi":
			s.border_width_left = maxi(tebal, 14)
			s.set_corner_radius_all(10)
		"jawab":
			s.set_corner_radius_all(30)
			s.set_border_width_all(maxi(tebal, 5))
			s.border_color = Tema.KUNING
	if p_tipe == "pindahkan":
		s.content_margin_left = 18
		s.content_margin_right = 18
	else:
		s.content_margin_left = 12
		s.content_margin_right = 10
	return s


func _bangun() -> void:
	var info: Dictionary = INFO[tipe]
	var warna: Color = info.warna
	_gaya_biasa = gaya(tipe, warna, warna.darkened(0.35), 3)
	_gaya_sorot = gaya(tipe, warna.lightened(0.2), Tema.KUNING, 6)
	if tipe != "jawab":
		_gaya_sorot.border_color = Tema.KUNING
	add_theme_stylebox_override("panel", _gaya_biasa)
	custom_minimum_size = Vector2(0, Tema.TINGGI_BLOK)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	_isi = HBoxContainer.new()
	_isi.add_theme_constant_override("separation", 6)
	_isi.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_isi)
	_ikon(info.ikon)
	_teks(info.nama, 22)
	match tipe:
		"tambah":
			_angka("jumlah", 1, MAKS_ANGKA)
			_teks(siap.data.objek)
			_teks("ke")
			_pilih_wadah("wadah")
		"ambil":
			_angka("jumlah", 1, MAKS_ANGKA)
			_teks("dari")
			_pilih_wadah("wadah")
		"pindahkan":
			_angka("jumlah", 1, MAKS_ANGKA)
			_teks("dari")
			_pilih_wadah("dari")
			_teks("ke")
			_pilih_wadah("ke")
		"bagi_rata":
			_pilih_wadah("dari")
			_teks("ke")
			_angka("n", 1, maxi(1, siap.id_wadah.size() - 1))
			_teks("wadah")
		"ulangi":
			_angka("n", 1, MAKS_ANGKA)
			_teks("kali")
			zona_dalam = ZonaBlok.new(true)
			zona_dalam.siap = siap
			_isi.add_child(zona_dalam)
	var hapus := Button.new()
	hapus.text = "x"
	hapus.tooltip_text = "Buang blok"
	hapus.focus_mode = Control.FOCUS_NONE
	hapus.mouse_filter = Control.MOUSE_FILTER_PASS
	hapus.custom_minimum_size = Vector2(44, 44)
	hapus.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hapus.add_theme_font_size_override("font_size", 20)
	for k in ["normal", "hover", "pressed"]:
		hapus.add_theme_stylebox_override(k, Tema.kotak(Color(0, 0, 0, 0.22 if k == "normal" else 0.4), 22, 0, Color.TRANSPARENT, 2))
	hapus.pressed.connect(buang)
	_isi.add_child(hapus)


func _ikon(t: String) -> void:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(40, 40)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.add_theme_font_size_override("font_size", 28)
	l.add_theme_color_override("font_color", INFO[tipe].warna.darkened(0.45))
	l.add_theme_stylebox_override("normal", Tema.kotak(Color(1, 1, 1, 0.85), 20, 0, Color.TRANSPARENT, 0))
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	_isi.add_child(l)


func _teks(t: String, ukuran: int = 20) -> void:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.45))
	l.add_theme_constant_override("outline_size", 4)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	_isi.add_child(l)


func _tombol_kecil(t: String) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.custom_minimum_size = Vector2(52, 52)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 28)
	b.add_theme_stylebox_override("normal", Tema.kotak(Color(1, 1, 1, 0.25), 12, 0, Color.TRANSPARENT, 2))
	b.add_theme_stylebox_override("hover", Tema.kotak(Color(1, 1, 1, 0.4), 12, 0, Color.TRANSPARENT, 2))
	b.add_theme_stylebox_override("pressed", Tema.kotak(Color(1, 1, 1, 0.55), 12, 0, Color.TRANSPARENT, 2))
	return b


func _angka(kunci: String, mn: int, mx: int) -> void:
	var kurang := _tombol_kecil("-")
	var l := Label.new()
	l.add_theme_stylebox_override("normal", Tema.kotak(Tema.KREM, 10, 0, Color.TRANSPARENT, 4))
	l.add_theme_color_override("font_color", Tema.TEKS)
	l.add_theme_font_size_override("font_size", 28)
	l.custom_minimum_size = Vector2(48, 52)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	l.text = str(nilai[kunci])
	var tambah := _tombol_kecil("+")
	kurang.pressed.connect(_ubah_angka.bind(kunci, -1, mn, mx))
	tambah.pressed.connect(_ubah_angka.bind(kunci, 1, mn, mx))
	_isi.add_child(kurang)
	_isi.add_child(l)
	_isi.add_child(tambah)
	_widget[kunci] = l


func _ubah_angka(kunci: String, d: int, mn: int, mx: int) -> void:
	var baru := clampi(int(nilai[kunci]) + d, mn, mx)
	if baru == nilai[kunci]:
		return
	_catat()
	atur(kunci, baru)
	Sfx.putar("klik")


func _pilih_wadah(kunci: String) -> void:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.custom_minimum_size = Vector2(0, 52)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.tooltip_text = "Ketuk untuk ganti wadah"
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_stylebox_override("normal", Tema.kotak(Tema.KREM, 10, 0, Color.TRANSPARENT, 10))
	b.add_theme_stylebox_override("hover", Tema.kotak(Color.WHITE, 10, 0, Color.TRANSPARENT, 10))
	b.add_theme_stylebox_override("pressed", Tema.kotak(Tema.KUNING, 10, 0, Color.TRANSPARENT, 10))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, Tema.TEKS)
	b.text = _label_wadah(nilai[kunci])
	b.pressed.connect(_ganti_wadah.bind(kunci))
	_isi.add_child(b)
	_widget[kunci] = b


func _label_wadah(id: String) -> String:
	var n: String = siap.nama_wadah.get(id, id)
	return n + "  v" if siap.id_wadah.size() > 1 else n


func _ganti_wadah(kunci: String) -> void:
	var ids := siap.id_wadah
	if ids.size() < 2:
		return
	_catat()
	atur(kunci, ids[(ids.find(nilai[kunci]) + 1) % ids.size()])
	Sfx.putar("klik")


## Mengatur nilai parameter dari kode (dipakai juga untuk memasang contoh susunan).
func atur(kunci: String, v) -> void:
	if not nilai.has(kunci):
		return
	nilai[kunci] = v
	var w = _widget.get(kunci)
	if w is Label:
		w.text = str(v)
	elif w is Button:
		w.text = _label_wadah(v)


func sorot(aktif: bool) -> void:
	add_theme_stylebox_override("panel", _gaya_sorot if aktif else _gaya_biasa)


func buang() -> void:
	_catat()
	var p := get_parent()
	if p:
		p.remove_child(self)
	queue_free()


func ke_program(dengan_ref := true) -> Dictionary:
	var d := nilai.duplicate()
	d["tipe"] = tipe
	if dengan_ref:
		d["ref"] = self
	if zona_dalam:
		d["isi"] = zona_dalam.ke_program(dengan_ref)
	return d


func jumlah_blok() -> int:
	return 1 + (zona_dalam.jumlah_blok() if zona_dalam else 0)


func _zona() -> ZonaBlok:
	var p := get_parent()
	while p != null and not (p is ZonaBlok):
		p = p.get_parent()
	return p as ZonaBlok


func _catat() -> void:
	var z := _zona()
	if z:
		z.akar().catat()


# ---------------------------------------------------------------- seret & lepas

func _get_drag_data(_p: Vector2) -> Variant:
	var pv := Blok.dari_data(ke_program(false), siap)
	pv.modulate.a = 0.85
	set_drag_preview(pv)
	return {"jenis_drag": "blok", "blok": self}


func _can_drop_data(_p: Vector2, data: Variant) -> bool:
	var z := _zona()
	return z != null and z.boleh(data)


func _drop_data(p: Vector2, data: Variant) -> void:
	_zona().sisipkan(data, get_index() + (1 if p.x > size.x / 2.0 else 0))
