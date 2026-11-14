class_name ProtoZonaBlok
extends PanelContainer
## Tempat menaruh blok: ruang susun (dalam = false) atau isi blok Ulangi (dalam = true).
## Blok Ulangi tidak boleh masuk ke Ulangi lain (satu tingkat saja).

var dalam := false
var soal: Dictionary = {}
var box: Container


func _init(p_dalam: bool = false) -> void:
	dalam = p_dalam
	if dalam:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		box = h
		add_theme_stylebox_override("panel", ProtoUiTheme.kotak(Color(1, 1, 1, 0.3), 10, 2, Color(1, 1, 1, 0.75), 4))
		custom_minimum_size = Vector2(130, 52)
	else:
		var f := HFlowContainer.new()
		f.add_theme_constant_override("h_separation", 10)
		f.add_theme_constant_override("v_separation", 10)
		box = f
		add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(box)
	mouse_filter = Control.MOUSE_FILTER_STOP
	box.child_entered_tree.connect(func(_n): queue_redraw())
	box.child_exiting_tree.connect(func(_n): queue_redraw.call_deferred())


func daftar_blok() -> Array:
	return box.get_children().filter(func(c): return c is ProtoBlok and not c.is_queued_for_deletion())


func ke_program() -> Array:
	return daftar_blok().map(func(b): return b.ke_program())


func boleh(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	match data.get("jenis_drag", ""):
		"palet":
			return not (dalam and data.tipe == "ulangi")
		"blok":
			var b: ProtoBlok = data.blok
			return not (dalam and b.tipe == "ulangi")
	return false


func _can_drop_data(_p: Vector2, data: Variant) -> bool:
	return boleh(data)


func _drop_data(_p: Vector2, data: Variant) -> void:
	sisipkan(data, -1)


func sisipkan(data: Dictionary, indeks: int) -> void:
	var b: ProtoBlok
	if data.jenis_drag == "palet":
		b = ProtoBlok.new().setup(data.tipe, soal)
	else:
		b = data.blok
		if b.get_parent() == box and indeks > b.get_index():
			indeks -= 1
		b.get_parent().remove_child(b)
	tambah_blok(b, indeks)


func tambah_blok(b: ProtoBlok, indeks: int = -1) -> void:
	box.add_child(b)
	if indeks >= 0:
		box.move_child(b, mini(indeks, box.get_child_count() - 1))


func kosongkan() -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	queue_redraw()


func _draw() -> void:
	if not daftar_blok().is_empty():
		return
	var f := ThemeDB.fallback_font
	if dalam:
		draw_string(f, Vector2(10, size.y / 2.0 + 6), "taruh blok", HORIZONTAL_ALIGNMENT_LEFT, size.x - 20, 16, Color(1, 1, 1, 0.85))
	else:
		draw_string(f, Vector2(12, 40), "Seret blok dari palet ke sini, atau ketuk bloknya. Blok dijalankan dari kiri ke kanan.", HORIZONTAL_ALIGNMENT_LEFT, size.x - 24, 20, Color(ProtoUiTheme.TEKS, 0.45))
