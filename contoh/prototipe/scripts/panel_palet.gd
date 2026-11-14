class_name ProtoPanelPalet
extends PanelContainer
## Panel palet. Blok dari ruang susun yang diseret ke sini akan dibuang.

func _can_drop_data(_p: Vector2, data: Variant) -> bool:
	return typeof(data) == TYPE_DICTIONARY and data.get("jenis_drag", "") == "blok"


func _drop_data(_p: Vector2, data: Variant) -> void:
	var b: Node = data.blok
	b.get_parent().remove_child(b)
	b.queue_free()
