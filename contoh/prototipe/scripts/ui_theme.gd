class_name ProtoUiTheme
extends RefCounted
## Palet warna dan pembuat gaya UI. Semua aset prototipe digambar dari kode.

static var UNGU := Color("3b2a5c")
static var UNGU_MUDA := Color("6a55a0")
static var TOSKA := Color("2fb5a5")
static var KUNING := Color("f2c14e")
static var MAWAR := Color("e0566b")
static var KREM := Color("fff4e0")
static var TEKS := Color("2a1f3d")
static var BIRU := Color("4a8fd9")


static func kotak(warna: Color, radius: int = 12, tebal: int = 0, warna_garis: Color = Color.TRANSPARENT, pad: int = 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = warna
	s.set_corner_radius_all(radius)
	if tebal > 0:
		s.set_border_width_all(tebal)
		s.border_color = warna_garis
	s.set_content_margin_all(pad)
	return s


static func buat() -> Theme:
	var t := Theme.new()
	t.default_font_size = 20
	t.set_stylebox("normal", "Button", kotak(UNGU_MUDA, 12, 0, Color.TRANSPARENT, 10))
	t.set_stylebox("hover", "Button", kotak(UNGU_MUDA.lightened(0.12), 12, 0, Color.TRANSPARENT, 10))
	t.set_stylebox("pressed", "Button", kotak(UNGU, 12, 0, Color.TRANSPARENT, 10))
	t.set_stylebox("disabled", "Button", kotak(Color(0.55, 0.55, 0.6), 12, 0, Color.TRANSPARENT, 10))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(k, "Button", KREM)
	t.set_stylebox("panel", "PanelContainer", kotak(KREM, 16, 0, Color.TRANSPARENT, 12))
	t.set_color("font_color", "Label", TEKS)
	t.set_color("default_color", "RichTextLabel", TEKS)
	t.set_font_size("normal_font_size", "RichTextLabel", 20)
	t.set_font_size("bold_font_size", "RichTextLabel", 20)
	return t


static func label(teks: String, ukuran: int = 20, warna: Color = Color("2a1f3d")) -> Label:
	var l := Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	return l


static func tombol(teks: String, warna: Color, ukuran: int = 20, warna_teks: Color = Color("fff4e0")) -> Button:
	var b := Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", ukuran)
	b.add_theme_stylebox_override("normal", kotak(warna, 12, 0, Color.TRANSPARENT, 10))
	b.add_theme_stylebox_override("hover", kotak(warna.lightened(0.1), 12, 0, Color.TRANSPARENT, 10))
	b.add_theme_stylebox_override("pressed", kotak(warna.darkened(0.15), 12, 0, Color.TRANSPARENT, 10))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, warna_teks)
	b.custom_minimum_size = Vector2(0, 56)
	return b
