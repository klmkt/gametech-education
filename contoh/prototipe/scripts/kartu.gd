class_name ProtoKartu
extends PanelContainer
## Kartu jawaban mode literasi. Diseret ke slot, atau diketuk untuk dipindah otomatis.

signal diketuk(k: ProtoKartu)

var id := ""
var teks := ""
var bukti := ""
var terkunci := false


func setup(d: Dictionary) -> ProtoKartu:
	id = d.id
	teks = d.teks
	bukti = d.get("bukti", "")
	_gaya(Color.WHITE, ProtoUiTheme.UNGU_MUDA)
	custom_minimum_size = Vector2(215, 50)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	var l := ProtoUiTheme.label(teks, 19)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(l)
	return self


func _gaya(isi: Color, garis: Color) -> void:
	add_theme_stylebox_override("panel", ProtoUiTheme.kotak(isi, 10, 3, garis, 10))


func kunci() -> void:
	terkunci = true
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	_gaya(Color("d6f5ef"), ProtoUiTheme.TOSKA)
	pivot_offset = size / 2.0
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.06, 1.06), 0.12)
	tw.tween_property(self, "scale", Vector2.ONE, 0.12)


func goyang() -> void:
	_gaya(Color("fde3e7"), ProtoUiTheme.MAWAR)
	var x := position.x
	var tw := create_tween()
	for d in [-10.0, 10.0, -7.0, 7.0, 0.0]:
		tw.tween_property(self, "position:x", x + d, 0.06)


func normal() -> void:
	_gaya(Color.WHITE, ProtoUiTheme.UNGU_MUDA)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and not terkunci:
		diketuk.emit(self)


func _get_drag_data(_p: Vector2) -> Variant:
	if terkunci:
		return null
	var pv := PanelContainer.new()
	pv.add_theme_stylebox_override("panel", ProtoUiTheme.kotak(Color.WHITE, 10, 3, ProtoUiTheme.KUNING, 10))
	pv.custom_minimum_size = Vector2(minf(size.x, 340), size.y)
	var l := ProtoUiTheme.label(teks, 19)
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
