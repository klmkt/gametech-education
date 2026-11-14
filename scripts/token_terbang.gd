class_name TokenTerbang
extends Control
## Satu objek yang sedang bergerak antarwadah selama animasi.

var objek := "kue"


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	GambarObjek.gambar(self, objek, size / 2.0, size.x * 0.9)
