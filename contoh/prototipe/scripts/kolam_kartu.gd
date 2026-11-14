class_name ProtoKolamKartu
extends PanelContainer
## Tempat kartu yang belum dipakai. Kartu bisa diseret kembali ke sini.

var box: HFlowContainer


func _init() -> void:
	box = HFlowContainer.new()
	box.add_theme_constant_override("h_separation", 10)
	box.add_theme_constant_override("v_separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(box)
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_stylebox_override("panel", ProtoUiTheme.kotak(Color(0.12, 0.08, 0.22, 0.55), 14, 0, Color.TRANSPARENT, 12))


func _can_drop_data(_p: Vector2, data: Variant) -> bool:
	return typeof(data) == TYPE_DICTIONARY and data.get("jenis_drag", "") == "kartu"


func _drop_data(_p: Vector2, data: Variant) -> void:
	terima_kartu(data.kartu)


func terima_kartu(k: ProtoKartu) -> void:
	var slot := k.get_parent() as ProtoSlotKartu
	if slot:
		if slot.terkunci:
			return
		slot.lepas()
	if k.get_parent():
		k.get_parent().remove_child(k)
	k.size_flags_horizontal = Control.SIZE_FILL
	k.normal()
	box.add_child(k)
