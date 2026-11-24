class_name MimoGambar
extends Control
## Mimo, kelinci penjaga waktu. Memakai assets/art/mimo/mimo_<ekspresi>.png bila ada,
## kalau belum digambar dari bentuk dasar. Ukuran gambar mengikuti ukuran node.

var ekspresi := "netral":
	set(v):
		ekspresi = v
		queue_redraw()
		_lompat()


func _init() -> void:
	custom_minimum_size = Vector2(96, 110)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	resized.connect(func(): pivot_offset = Vector2(size.x / 2.0, size.y))


func _lompat() -> void:
	if not is_inside_tree():
		return
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.08, 0.92), 0.08)
	tw.tween_property(self, "scale", Vector2(0.96, 1.06), 0.1)
	tw.tween_property(self, "scale", Vector2.ONE, 0.12)


func _elips(c: Vector2, r: Vector2, warna: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	draw_colored_polygon(pts, warna)


func _draw() -> void:
	var tex := Gambar.tekstur("res://assets/art/mimo/mimo_%s.png" % ekspresi)
	if tex:
		var k := minf(size.x / tex.get_width(), size.y / tex.get_height())
		var s := tex.get_size() * k
		draw_texture_rect(tex, Rect2((size - s) / 2.0, s), false)
		return
	# Digambar pada kotak 96 x 110 lalu diskalakan ke ukuran node.
	var k := minf(size.x / 96.0, size.y / 110.0)
	draw_set_transform(Vector2((size.x - 96.0 * k) / 2.0, size.y - 110.0 * k), 0.0, Vector2(k, k))
	var c := Vector2(48, 68)
	var bulu := Color("f7f1e8")
	var pink := Color("f4a6c0")
	var garis := Color("3b2a5c")
	var miring := 0.25 if ekspresi == "berpikir" else 0.0
	_elips(c + Vector2(-15 - miring * 20, -50), Vector2(11, 28), bulu)
	_elips(c + Vector2(15, -50), Vector2(11, 28), bulu)
	_elips(c + Vector2(-15 - miring * 20, -48), Vector2(5, 19), pink)
	_elips(c + Vector2(15, -48), Vector2(5, 19), pink)
	_elips(c + Vector2(0, 36), Vector2(30, 18), bulu.darkened(0.06))
	draw_circle(c, 32, bulu)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, 30), c + Vector2(-14, 22), c + Vector2(-14, 38)]), Tema.TOSKA)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, 30), c + Vector2(14, 22), c + Vector2(14, 38)]), Tema.TOSKA)
	if ekspresi == "senang":
		draw_arc(c + Vector2(-11, -2), 6, PI + 0.3, TAU - 0.3, 8, garis, 3)
		draw_arc(c + Vector2(11, -2), 6, PI + 0.3, TAU - 0.3, 8, garis, 3)
	else:
		draw_circle(c + Vector2(-11, -4), 4.5, garis)
		draw_circle(c + Vector2(11, -4), 4.5, garis)
		draw_circle(c + Vector2(-9.5, -5.5), 1.5, Color.WHITE)
		draw_circle(c + Vector2(12.5, -5.5), 1.5, Color.WHITE)
	draw_circle(c + Vector2(-20, 8), 5, Color(pink, 0.6))
	draw_circle(c + Vector2(20, 8), 5, Color(pink, 0.6))
	draw_circle(c + Vector2(0, 6), 3.5, pink.darkened(0.2))
	if ekspresi == "berpikir":
		draw_line(c + Vector2(-6, 15), c + Vector2(6, 13), garis, 2.5)
		draw_circle(c + Vector2(34, -30), 3, Color(garis, 0.5))
		draw_circle(c + Vector2(40, -40), 4.5, Color(garis, 0.5))
	elif ekspresi == "senang":
		draw_arc(c + Vector2(0, 10), 8, 0.2, PI - 0.2, 10, garis, 3)
	else:
		draw_arc(c + Vector2(0, 9), 7, 0.3, PI - 0.3, 8, garis, 2.5)
	draw_set_transform(Vector2.ZERO)
