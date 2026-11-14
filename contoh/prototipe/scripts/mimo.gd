class_name ProtoMimoGambar
extends Control
## Mimo, kelinci penjaga waktu, digambar dari bentuk dasar (pengganti potret dari artist).

var ekspresi := "netral":
	set(v):
		ekspresi = v
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(96, 110)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _elips(c: Vector2, r: Vector2, warna: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	draw_colored_polygon(pts, warna)


func _draw() -> void:
	var c := Vector2(size.x / 2.0, size.y * 0.62)
	var bulu := Color("f7f1e8")
	var pink := Color("f4a6c0")
	var garis := Color("3b2a5c")
	var miring := 0.25 if ekspresi == "berpikir" else 0.0
	# telinga
	_elips(c + Vector2(-15 - miring * 20, -50), Vector2(11, 28), bulu)
	_elips(c + Vector2(15, -50), Vector2(11, 28), bulu)
	_elips(c + Vector2(-15 - miring * 20, -48), Vector2(5, 19), pink)
	_elips(c + Vector2(15, -48), Vector2(5, 19), pink)
	# badan dan kepala
	_elips(c + Vector2(0, 36), Vector2(30, 18), bulu.darkened(0.06))
	draw_circle(c, 32, bulu)
	# dasi kupu-kupu toska
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, 30), c + Vector2(-14, 22), c + Vector2(-14, 38)]), ProtoUiTheme.TOSKA)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, 30), c + Vector2(14, 22), c + Vector2(14, 38)]), ProtoUiTheme.TOSKA)
	# mata
	if ekspresi == "senang":
		draw_arc(c + Vector2(-11, -2), 6, PI + 0.3, TAU - 0.3, 8, garis, 3)
		draw_arc(c + Vector2(11, -2), 6, PI + 0.3, TAU - 0.3, 8, garis, 3)
	else:
		draw_circle(c + Vector2(-11, -4), 4.5, garis)
		draw_circle(c + Vector2(11, -4), 4.5, garis)
		draw_circle(c + Vector2(-9.5, -5.5), 1.5, Color.WHITE)
		draw_circle(c + Vector2(12.5, -5.5), 1.5, Color.WHITE)
	# pipi, hidung, mulut
	draw_circle(c + Vector2(-20, 8), 5, Color(pink, 0.6))
	draw_circle(c + Vector2(20, 8), 5, Color(pink, 0.6))
	draw_circle(c + Vector2(0, 6), 3.5, pink.darkened(0.2))
	if ekspresi == "berpikir":
		draw_line(c + Vector2(-6, 15), c + Vector2(6, 13), garis, 2.5)
	else:
		draw_arc(c + Vector2(0, 9), 7, 0.3, PI - 0.3, 8, garis, 2.5)
