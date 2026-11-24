class_name Latar
extends Control
## Latar area: Hutan Angka (hutan jamur senja) dan Taman Kata (taman bunga terang).
## Memakai assets/art/latar/<hutan_angka|taman_kata>.png bila ada.

var area := "Hutan Angka":
	set(v):
		area = v
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	resized.connect(queue_redraw)


func _gradien(atas: Color, bawah: Color) -> void:
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
		PackedColorArray([atas, atas, bawah, bawah]))


func _bukit(y: float, warna: Color, rng: RandomNumberGenerator) -> void:
	var pts := PackedVector2Array([Vector2(0, size.y)])
	var x := 0.0
	while x <= size.x + 40:
		pts.append(Vector2(x, y + sin(x * 0.006 + rng.randf() * 0.3) * 30))
		x += 40
	pts.append(Vector2(size.x, size.y))
	draw_colored_polygon(pts, warna)


func _draw() -> void:
	var berkas := "hutan_angka" if area == "Hutan Angka" else "taman_kata"
	var tex := Gambar.tekstur("res://assets/art/latar/%s.png" % berkas)
	if tex:
		# Isi layar tanpa mengubah rasio (dipotong di tepi bila perlu)
		var k := maxf(size.x / tex.get_width(), size.y / tex.get_height())
		var s := tex.get_size() * k
		draw_texture_rect(tex, Rect2((size - s) / 2.0, s), false)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	if area == "Hutan Angka":
		_gradien(Color("231640"), Color("6a4c93"))
		for i in 70:
			draw_circle(Vector2(rng.randf() * size.x, rng.randf() * size.y * 0.6), rng.randf_range(1, 2.5), Color(1, 1, 0.9, rng.randf_range(0.3, 0.9)))
		draw_circle(Vector2(size.x * 0.6, size.y * 0.1), 40, Color("fff1c7"))
		_bukit(size.y * 0.62, Color("2b2350"), rng)
		_bukit(size.y * 0.75, Color("1f3b45"), rng)
		for i in 9:
			var x := rng.randf() * size.x
			var tinggi := rng.randf_range(40, 110)
			var lebar := tinggi * rng.randf_range(0.8, 1.2)
			var dasar := size.y - rng.randf_range(0, 30)
			draw_rect(Rect2(x - lebar * 0.12, dasar - tinggi, lebar * 0.24, tinggi), Color("efe2c8", 0.9))
			var topi := Color("e0566b") if i % 2 == 0 else Color("2fb5a5")
			var c := Vector2(x, dasar - tinggi)
			var pts := PackedVector2Array()
			for k in 13:
				var a := PI + PI * k / 12.0
				pts.append(c + Vector2(cos(a) * lebar * 0.6, sin(a) * lebar * 0.45))
			draw_colored_polygon(pts, topi)
			draw_circle(c + Vector2(-lebar * 0.2, -lebar * 0.2), lebar * 0.07, Color(1, 1, 1, 0.8))
			draw_circle(c + Vector2(lebar * 0.18, -lebar * 0.28), lebar * 0.05, Color(1, 1, 1, 0.8))
	else:
		_gradien(Color("9fd8ea"), Color("fff4e0"))
		draw_circle(Vector2(size.x * 0.12, size.y * 0.14), 50, Color("fff1a8"))
		_bukit(size.y * 0.6, Color("a8dca0"), rng)
		_bukit(size.y * 0.75, Color("7cc47a"), rng)
		for i in 40:
			var p := Vector2(rng.randf() * size.x, rng.randf_range(size.y * 0.7, size.y))
			var warna: Color = [Color("e0566b"), Color("f2c14e"), Color("8a5cc7"), Color("ffffff")][i % 4]
			for k in 5:
				var a := TAU * k / 5.0
				draw_circle(p + Vector2(cos(a), sin(a)) * 7, 5, warna)
			draw_circle(p, 4, Color("f2c14e") if i % 4 != 1 else Color("e0566b"))
