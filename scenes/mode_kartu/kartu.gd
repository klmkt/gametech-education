class_name Kartu
extends PanelContainer
## Kartu jawaban mode literasi. Diseret ke slot, atau diketuk untuk dipindah otomatis.

signal diketuk(k: Kartu)

var id := ""
var teks := ""
var bukti := ""
var terkunci := false
## Lebar kartu saat di kolam (pas dengan teks). Di slot, kartu mengikuti lebar slot.
var lebar_kolam := 210.0
var _label: Label


func setup(d: Dictionary) -> Kartu:
	id = d.id
	teks = d.teks
	bukti = d.get("bukti", "")
	_gaya(Color.WHITE, Tema.UNGU_MUDA)
	var lebar := ThemeDB.fallback_font.get_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 34
	lebar_kolam = clampf(lebar, 140, 300)
	custom_minimum_size = Vector2(lebar_kolam, 64)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	_label = Tema.label(teks, 22)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_label.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_label)
	return self


func _gaya(isi: Color, garis: Color) -> void:
	var s := Tema.kotak(isi, 12, 3, garis, 12)
	s.border_width_bottom = 6
	add_theme_stylebox_override("panel", s)


func kunci() -> void:
	terkunci = true
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	_gaya(Color("d6f5ef"), Tema.TOSKA)
	pivot_offset = size / 2.0
	# kilau: membesar sebentar dan berkilat
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.08, 1.08), 0.12)
	tw.parallel().tween_property(self, "modulate", Color(1.4, 1.4, 1.2), 0.12)
	tw.tween_property(self, "scale", Vector2.ONE, 0.15)
	tw.parallel().tween_property(self, "modulate", Color.WHITE, 0.2)


func goyang() -> void:
	_gaya(Color("fde3e7"), Tema.MAWAR)
	var x := position.x
	var tw := create_tween()
	for d in [-10.0, 10.0, -7.0, 7.0, 0.0]:
		tw.tween_property(self, "position:x", x + d, 0.06)


func normal() -> void:
	_gaya(Color.WHITE, Tema.UNGU_MUDA)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and not terkunci:
		diketuk.emit(self)


func _get_drag_data(_p: Vector2) -> Variant:
	if terkunci:
		return null
	var pv := PanelContainer.new()
	pv.add_theme_stylebox_override("panel", Tema.kotak(Color.WHITE, 12, 3, Tema.KUNING, 12))
	pv.custom_minimum_size = Vector2(minf(size.x, 360), size.y)
	var l := Tema.label(teks, 22)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pv.add_child(l)
	pv.modulate.a = 0.9
	set_drag_preview(pv)
	return {"jenis_drag": "kartu", "kartu": self}


func _wadah() -> Node:
	var p := get_parent()
	while p != null and not p.has_method("terima_kartu"):
		p = p.get_parent()
	return p


func _can_drop_data(p: Vector2, data: Variant) -> bool:
	var w := _wadah()
	return w != null and w._can_drop_data(p, data)


func _drop_data(_p: Vector2, data: Variant) -> void:
	_wadah().terima_kartu(data.kartu)
