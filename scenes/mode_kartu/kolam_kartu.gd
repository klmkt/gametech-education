class_name KolamKartu
extends PanelContainer
## Tempat kartu yang belum dipakai. Kartu bisa diseret kembali ke sini.

var box: HFlowContainer


func _init() -> void:
	box = HFlowContainer.new()
	box.add_theme_constant_override("h_separation", 10)
	box.add_theme_constant_override("v_separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Gulir hanya sebagai pengaman bila kartu tidak muat
	var gulir := ScrollContainer.new()
	gulir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gulir.mouse_filter = Control.MOUSE_FILTER_PASS
	gulir.add_child(box)
	add_child(gulir)
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_stylebox_override("panel", Tema.panel_gelap(12))


func _can_drop_data(_p: Vector2, data: Variant) -> bool:
	return typeof(data) == TYPE_DICTIONARY and data.get("jenis_drag", "") == "kartu"


func _drop_data(_p: Vector2, data: Variant) -> void:
	terima_kartu(data.kartu)


func terima_kartu(k: Kartu) -> void:
	var slot := k.get_parent() as SlotKartu
	if slot:
		if slot.terkunci:
			return
		slot.lepas()
	if k.get_parent():
		k.get_parent().remove_child(k)
	k.size_flags_horizontal = Control.SIZE_FILL
	k.custom_minimum_size.x = k.lebar_kolam
	k.normal()
	box.add_child(k)
