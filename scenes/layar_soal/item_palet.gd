class_name ItemPalet
extends Button
## Blok di palet. Seret ke ruang susun, atau ketuk untuk menaruhnya di akhir.

var tipe := ""
var zona: ZonaBlok


func setup(p_tipe: String, p_zona: ZonaBlok) -> ItemPalet:
	tipe = p_tipe
	zona = p_zona
	var info: Dictionary = Blok.INFO[tipe]
	var warna: Color = info.warna
	text = "%s\n%s" % [info.ikon, info.nama]
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_PASS
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	custom_minimum_size = Vector2(118, 96)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_font_size_override("font_size", 22)
	add_theme_constant_override("line_spacing", -2)
	add_theme_stylebox_override("normal", Blok.gaya(tipe, warna, warna.darkened(0.35), 3))
	add_theme_stylebox_override("hover", Blok.gaya(tipe, warna.lightened(0.12), warna.darkened(0.35), 3))
	add_theme_stylebox_override("pressed", Blok.gaya(tipe, warna.darkened(0.1), warna.darkened(0.35), 3))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		add_theme_color_override(k, Color.WHITE)
	add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.45))
	add_theme_constant_override("outline_size", 4)
	pressed.connect(func(): zona.tambah_dari_palet(tipe))
	return self


## Kedip kuning untuk menunjukkan blok ini (hint tahap 2, tutorial).
func kedip() -> void:
	var tw := create_tween().set_loops(3)
	tw.tween_property(self, "modulate", Color(1.5, 1.4, 0.7), 0.25)
	tw.tween_property(self, "modulate", Color.WHITE, 0.25)


func _get_drag_data(_p: Vector2) -> Variant:
	var pv := Blok.new().setup(tipe, zona.siap)
	pv.modulate.a = 0.85
	set_drag_preview(pv)
	return {"jenis_drag": "palet", "tipe": tipe}
