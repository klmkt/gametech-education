class_name JamTeh
extends Control
## Jam Teh Raksasa: badan teko dengan muka jam 6 langkah dan satu jarum.
## Memakai assets/art/jam/jam_badan.png dan jam_jarum.png bila ada.
## `langkah` 0-6; animasikan dengan maju_ke().

const LANGKAH := 6

## true di layar tamat: semua penanda menyala walau jarum terus berputar.
var semua_menyala := false

var langkah := 0.0:
	set(v):
		langkah = v
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(200, 200)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func maju_ke(target: int, durasi := 1.0) -> Tween:
	var tw := create_tween()
	tw.tween_property(self, "langkah", float(target), durasi).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	return tw


func _draw() -> void:
	var r := minf(size.x, size.y) * 0.36
	var c := Vector2(size.x / 2.0, size.y * 0.55)
	var sudut := TAU * langkah / LANGKAH
	var badan := Gambar.tekstur("res://assets/art/jam/jam_badan.png")
	var jarum := Gambar.tekstur("res://assets/art/jam/jam_jarum.png")
	if badan:
		var k := minf(size.x / badan.get_width(), size.y / badan.get_height())
		var s := badan.get_size() * k
		draw_texture_rect(badan, Rect2((size - s) / 2.0, s), false)
	else:
		var biru := Color("4a8fd9")
		# cerat dan pegangan teko
		draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.8, -r * 0.1), c + Vector2(r * 1.45, -r * 0.75),
			c + Vector2(r * 1.5, -r * 0.6), c + Vector2(r * 0.9, r * 0.3)]), biru.darkened(0.15))
		draw_arc(c + Vector2(-r * 0.95, 0), r * 0.45, PI * 0.5, PI * 1.5, 16, biru.darkened(0.15), r * 0.14)
		draw_circle(c, r * 1.02, biru.darkened(0.25))
		draw_circle(c, r * 0.96, biru)
		# tutup
		draw_rect(Rect2(c + Vector2(-r * 0.45, -r * 1.12), Vector2(r * 0.9, r * 0.2)), biru.darkened(0.2))
		draw_circle(c + Vector2(0, -r * 1.2), r * 0.12, Tema.KUNING)
		# muka jam
		draw_circle(c, r * 0.78, Tema.KREM)
		draw_arc(c, r * 0.78, 0, TAU, 48, Tema.KUNING.darkened(0.2), r * 0.05)
	for i in LANGKAH:
		var a := -PI / 2 + TAU * i / LANGKAH
		var p := c + Vector2(cos(a), sin(a)) * r * 0.6
		var lewat := semua_menyala or (i > 0 and i <= int(langkah + 0.01)) or (i == 0 and langkah >= LANGKAH - 0.01)
		draw_circle(p, r * 0.11, Tema.TOSKA if lewat else Color(Tema.UNGU_MUDA, 0.35))
	if jarum:
		var s := Vector2(jarum.get_width(), jarum.get_height()) * (r * 0.7 / jarum.get_height())
		draw_set_transform(c, sudut, Vector2.ONE)
		draw_texture_rect(jarum, Rect2(Vector2(-s.x / 2.0, -s.y), s), false)
		draw_set_transform(Vector2.ZERO)
	else:
		var ujung := c + Vector2(sin(sudut), -cos(sudut)) * r * 0.62
		draw_line(c, ujung, Tema.UNGU, r * 0.08, true)
		draw_circle(ujung, r * 0.06, Tema.UNGU)
		draw_circle(c, r * 0.1, Tema.MAWAR)
