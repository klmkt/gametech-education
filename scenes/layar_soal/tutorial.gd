class_name Tutorial
extends Control
## Tutorial Mimo di soal pertama level 1: 3 balon petunjuk yang menyorot bagian layar.
## langkah: [[Control target, "teks"], ...]. Sinyal selesai setelah balon terakhir.

signal selesai

var _langkah: Array = []
var _i := 0
var _target: Control
var _balon: PanelContainer
var _teks: Label
var _mimo: MimoGambar
var _tombol: Button


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_balon = PanelContainer.new()
	_balon.add_theme_stylebox_override("panel", Tema.kotak(Tema.KREM, 22, 5, Tema.KUNING, 18))
	add_child(_balon)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	_balon.add_child(h)
	_mimo = MimoGambar.new()
	_mimo.custom_minimum_size = Vector2(96, 112)
	_mimo.ekspresi = "senang"
	h.add_child(_mimo)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	h.add_child(v)
	_teks = Tema.label("", 25)
	_teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_teks.custom_minimum_size.x = 460
	v.add_child(_teks)
	_tombol = Tema.tombol("Lanjut", Tema.TOSKA, 24)
	_tombol.size_flags_horizontal = Control.SIZE_SHRINK_END
	_tombol.custom_minimum_size.x = 180
	_tombol.pressed.connect(lanjut)
	v.add_child(_tombol)


func mulai(langkah: Array) -> void:
	_langkah = langkah
	_i = 0
	_tampilkan()


func lanjut() -> void:
	_i += 1
	if _i >= _langkah.size():
		selesai.emit()
		queue_free()
		return
	_tampilkan()


func _tampilkan() -> void:
	_target = _langkah[_i][0]
	_teks.text = _langkah[_i][1]
	_tombol.text = "Ayo main!" if _i == _langkah.size() - 1 else "Lanjut (%d/%d)" % [_i + 1, _langkah.size()]
	_balon.reset_size()
	_atur_posisi.call_deferred()
	queue_redraw()


func _atur_posisi() -> void:
	var r := _rect_target()
	var b := _balon.get_combined_minimum_size()
	var p := Vector2(r.position.x + r.size.x / 2.0 - b.x / 2.0, r.position.y - b.y - 20)
	if p.y < 10:
		p.y = r.end.y + 20
	if p.y + b.y > size.y - 10:
		p = Vector2(r.position.x - b.x - 20, r.position.y + r.size.y / 2.0 - b.y / 2.0)
	p.x = clampf(p.x, 10, size.x - b.x - 10)
	p.y = clampf(p.y, 10, size.y - b.y - 10)
	_balon.position = p
	queue_redraw()


func _rect_target() -> Rect2:
	if _target == null or not is_instance_valid(_target):
		return Rect2(size / 2.0, Vector2.ZERO)
	return Rect2(_target.global_position - global_position, _target.size).grow(8)


func _draw() -> void:
	var r := _rect_target()
	var gelap := Color(0.05, 0.02, 0.1, 0.62)
	draw_rect(Rect2(0, 0, size.x, r.position.y), gelap)
	draw_rect(Rect2(0, r.end.y, size.x, size.y - r.end.y), gelap)
	draw_rect(Rect2(0, r.position.y, r.position.x, r.size.y), gelap)
	draw_rect(Rect2(r.end.x, r.position.y, size.x - r.end.x, r.size.y), gelap)
	draw_style_box(Tema.kotak(Color.TRANSPARENT, 16, 5, Tema.KUNING), r)
