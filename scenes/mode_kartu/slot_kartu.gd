class_name SlotKartu
extends PanelContainer
## Slot berlabel yang menampung satu kartu. Menukar kartu bila sudah terisi.

var jawaban := ""
var label := ""
var kolam: KolamKartu
var kartu: Kartu = null
var terkunci := false


func setup(p_label: String, p_jawaban: String, p_kolam: KolamKartu) -> SlotKartu:
	label = p_label
	jawaban = p_jawaban
	kolam = p_kolam
	custom_minimum_size = Vector2(260, 72)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP
	_gaya()
	return self


func _gaya() -> void:
	if terkunci:
		add_theme_stylebox_override("panel", Tema.kotak(Color(Tema.TOSKA, 0.25), 14, 3, Tema.TOSKA, 4))
	elif kartu == null:
		add_theme_stylebox_override("panel", Tema.kotak(Color(Tema.UNGU_MUDA, 0.12), 14, 3, Color(Tema.UNGU_MUDA, 0.5), 4))
	else:
		add_theme_stylebox_override("panel", Tema.kotak(Color(Tema.KUNING, 0.25), 14, 3, Tema.KUNING, 4))


func _draw() -> void:
	if kartu == null:
		draw_string(ThemeDB.fallback_font, Vector2(18, size.y / 2.0 + 7), "taruh kartu di sini", HORIZONTAL_ALIGNMENT_LEFT, size.x - 36, 20, Color(Tema.TEKS, 0.35))


func _can_drop_data(_p: Vector2, data: Variant) -> bool:
	return not terkunci and typeof(data) == TYPE_DICTIONARY and data.get("jenis_drag", "") == "kartu"


func _drop_data(_p: Vector2, data: Variant) -> void:
	terima_kartu(data.kartu)


func terima_kartu(k: Kartu) -> void:
	if k == kartu or terkunci:
		return
	var slot_lama := k.get_parent() as SlotKartu
	if slot_lama:
		slot_lama.lepas()
	if kartu != null:
		var lama := kartu
		lepas()
		if slot_lama:
			slot_lama.terima_kartu(lama)
		else:
			kolam.terima_kartu(lama)
	if k.get_parent():
		k.get_parent().remove_child(k)
	kartu = k
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.custom_minimum_size.x = 0
	k.normal()
	add_child(k)
	_gaya()
	queue_redraw()
	Sfx.putar("pasang")


## Melepas kartu dari slot ini tanpa menaruhnya di mana pun.
func lepas() -> void:
	if kartu and kartu.get_parent() == self:
		remove_child(kartu)
	kartu = null
	_gaya()
	queue_redraw()


func kunci() -> void:
	terkunci = true
	kartu.kunci()
	_gaya()
