class_name ProtoItemPalet
extends Button
## Blok di palet. Seret ke ruang susun, atau ketuk untuk menaruhnya di akhir.

var tipe := ""
var zona: ProtoZonaBlok


func setup(p_tipe: String, p_zona: ProtoZonaBlok) -> ProtoItemPalet:
	tipe = p_tipe
	zona = p_zona
	var info: Dictionary = ProtoBlok.INFO[tipe]
	var warna: Color = info.warna
	text = "%s   %s" % [info.ikon, info.nama]
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_PASS
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	custom_minimum_size = Vector2(0, 48)
	add_theme_font_size_override("font_size", 20)
	add_theme_stylebox_override("normal", ProtoUiTheme.kotak(warna, 12, 3, warna.darkened(0.35), 8))
	add_theme_stylebox_override("hover", ProtoUiTheme.kotak(warna.lightened(0.12), 12, 3, warna.darkened(0.35), 8))
	add_theme_stylebox_override("pressed", ProtoUiTheme.kotak(warna.darkened(0.1), 12, 3, warna.darkened(0.35), 8))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		add_theme_color_override(k, Color.WHITE)
	add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.45))
	add_theme_constant_override("outline_size", 4)
	pressed.connect(func(): zona.sisipkan({"jenis_drag": "palet", "tipe": tipe}, -1))
	return self


func _get_drag_data(_p: Vector2) -> Variant:
	var pv := ProtoBlok.new().setup(tipe, zona.soal)
	pv.modulate.a = 0.85
	set_drag_preview(pv)
	return {"jenis_drag": "palet", "tipe": tipe}
