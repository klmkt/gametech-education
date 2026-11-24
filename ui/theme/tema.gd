class_name Tema
extends RefCounted
## Palet warna, ukuran, dan pembuat gaya UI (pengganti Godot Theme dari UI/UX designer).
## Ukuran mengacu resolusi dasar 1600 x 720. Di HP 6" landscape, 1 px dasar kira-kira 0,55 dp,
## jadi tombol utama 88 px ~ 48 dp dan teks soal 26 px ~ 14 sp.

const UNGU := Color("3b2a5c")
const UNGU_MUDA := Color("6a55a0")
const TOSKA := Color("2fb5a5")
const KUNING := Color("f2c14e")
const MAWAR := Color("e0566b")
const KREM := Color("fff4e0")
const TEKS := Color("2a1f3d")
const BIRU := Color("4a8fd9")
const GELAP := Color(0.12, 0.08, 0.22, 0.78)

const TEKS_SOAL := 26
const TEKS_BACAAN := 24
const TEKS_UI := 24
const TINGGI_TOMBOL := 72
const TINGGI_TOMBOL_UTAMA := 88
const TINGGI_BLOK := 72


static func kotak(warna: Color, radius: int = 14, tebal: int = 0, warna_garis: Color = Color.TRANSPARENT, pad: int = 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = warna
	s.set_corner_radius_all(radius)
	if tebal > 0:
		s.set_border_width_all(tebal)
		s.border_color = warna_garis
	s.set_content_margin_all(pad)
	s.anti_aliasing = true
	return s


static func buat() -> Theme:
	var t := Theme.new()
	t.default_font_size = TEKS_UI
	t.set_stylebox("normal", "Button", kotak(UNGU_MUDA, 14, 0, Color.TRANSPARENT, 12))
	t.set_stylebox("hover", "Button", kotak(UNGU_MUDA.lightened(0.12), 14, 0, Color.TRANSPARENT, 12))
	t.set_stylebox("pressed", "Button", kotak(UNGU, 14, 0, Color.TRANSPARENT, 12))
	t.set_stylebox("disabled", "Button", kotak(Color(0.55, 0.55, 0.6), 14, 0, Color.TRANSPARENT, 12))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(k, "Button", KREM)
	t.set_stylebox("panel", "PanelContainer", kotak(KREM, 18, 0, Color.TRANSPARENT, 14))
	t.set_color("font_color", "Label", TEKS)
	t.set_color("default_color", "RichTextLabel", TEKS)
	for k in ["normal_font_size", "bold_font_size", "italics_font_size"]:
		t.set_font_size(k, "RichTextLabel", TEKS_SOAL)
	t.set_constant("line_separation", "RichTextLabel", 6)
	# Scrollbar tebal supaya mudah digeser jari
	var grabber := kotak(Color(UNGU_MUDA, 0.75), 8, 0, Color.TRANSPARENT, 0)
	var jalur := kotak(Color(UNGU_MUDA, 0.15), 8, 0, Color.TRANSPARENT, 0)
	jalur.content_margin_left = 12
	jalur.content_margin_right = 12
	for k in ["grabber", "grabber_highlight", "grabber_pressed"]:
		t.set_stylebox(k, "VScrollBar", grabber)
	t.set_stylebox("scroll", "VScrollBar", jalur)
	t.set_color("font_color", "TooltipLabel", KREM)
	t.set_stylebox("panel", "TooltipPanel", kotak(UNGU, 8))
	return t


static func label(teks: String, ukuran: int = TEKS_UI, warna: Color = TEKS) -> Label:
	var l := Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	return l


static func tombol(teks: String, warna: Color, ukuran: int = TEKS_UI, warna_teks: Color = KREM) -> Button:
	var b := Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", ukuran)
	var garis := warna.darkened(0.3)
	b.add_theme_stylebox_override("normal", _gaya_tombol(warna, garis))
	b.add_theme_stylebox_override("hover", _gaya_tombol(warna.lightened(0.1), garis))
	b.add_theme_stylebox_override("pressed", _gaya_tombol(warna.darkened(0.12), garis, true))
	b.add_theme_stylebox_override("disabled", _gaya_tombol(Color(0.6, 0.58, 0.65), Color(0.45, 0.43, 0.5)))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, warna_teks)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.7))
	b.custom_minimum_size = Vector2(0, TINGGI_TOMBOL)
	b.pressed.connect(Sfx.putar.bind("klik"))
	return b


## Tombol bergaya "timbul": garis bawah lebih tebal, hilang saat ditekan.
static func _gaya_tombol(warna: Color, garis: Color, ditekan := false) -> StyleBoxFlat:
	var s := kotak(warna, 16, 0, Color.TRANSPARENT, 12)
	s.border_color = garis
	s.border_width_bottom = 2 if ditekan else 6
	if ditekan:
		s.content_margin_top = 16
	return s


## Panel gelap transparan (palet, bar atas).
static func panel_gelap(pad := 12) -> StyleBoxFlat:
	return kotak(GELAP, 18, 0, Color.TRANSPARENT, pad)


static func area_warna(area: String) -> Color:
	return TOSKA if area == "Hutan Angka" else MAWAR
