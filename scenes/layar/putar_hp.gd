extends CanvasLayer
## Autoload PutarHp: menutupi layar dengan ajakan memutar HP bila jendela lebih tinggi daripada lebar.

var _tutup: Control
var _hp: Control


func _ready() -> void:
	layer = 120
	_tutup = ColorRect.new()
	(_tutup as ColorRect).color = Color("231640")
	_tutup.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tutup.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_tutup)
	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tutup.add_child(tengah)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 30)
	tengah.add_child(v)
	_hp = _GambarHp.new()
	_hp.custom_minimum_size = Vector2(300, 300)
	_hp.pivot_offset = Vector2(150, 150)
	v.add_child(_hp)
	var l := Tema.label("Putar HP-mu", 80, Tema.KUNING)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var s := Tema.label("Wonderland: Blok Ajaib dimainkan\ndalam posisi mendatar.", 48, Tema.KREM)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	var tw := _hp.create_tween().set_loops()
	tw.tween_property(_hp, "rotation", -PI / 2, 0.8).set_delay(0.6).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_hp, "rotation", 0.0, 0.01).set_delay(0.8)
	get_tree().root.size_changed.connect(_periksa)
	_periksa()


func _periksa() -> void:
	var s := get_tree().root.size
	_tutup.visible = s.y > s.x


class _GambarHp:
	extends Control

	func _draw() -> void:
		var r := Rect2(size.x / 2.0 - 70, size.y / 2.0 - 125, 140, 250)
		draw_style_box(Tema.kotak(Tema.KREM, 22), r)
		draw_style_box(Tema.kotak(Tema.UNGU_MUDA, 10), r.grow(-12))
		draw_circle(Vector2(r.get_center().x, r.end.y - 8), 4, Tema.UNGU)
