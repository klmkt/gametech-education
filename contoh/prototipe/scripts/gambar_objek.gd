class_name ProtoGambarObjek
extends RefCounted
## Menggambar objek soal (kue, wortel, apel, cangkir) langsung dengan API _draw.
## Pengganti sementara sprite dari 2D artist.

static func gambar(ci: CanvasItem, jenis: String, c: Vector2, s: float) -> void:
	var r := s * 0.5
	var tebal := maxf(2.0, s * 0.09)
	match jenis:
		"kue":
			ci.draw_circle(c, r * 0.95, Color("9c5f2c"))
			ci.draw_circle(c, r * 0.8, Color("d9a05b"))
			ci.draw_circle(c + Vector2(-r * 0.3, -r * 0.2), r * 0.14, Color("5a3315"))
			ci.draw_circle(c + Vector2(r * 0.32, -r * 0.05), r * 0.14, Color("5a3315"))
			ci.draw_circle(c + Vector2(-r * 0.05, r * 0.35), r * 0.14, Color("5a3315"))
		"wortel":
			var daun := Color("3f9b4a")
			var pangkal := c + Vector2(0, -r * 0.45)
			ci.draw_line(pangkal, c + Vector2(-r * 0.35, -r * 0.95), daun, tebal)
			ci.draw_line(pangkal, c + Vector2(0, -r), daun, tebal)
			ci.draw_line(pangkal, c + Vector2(r * 0.35, -r * 0.95), daun, tebal)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.42, -r * 0.5), c + Vector2(r * 0.42, -r * 0.5), c + Vector2(0, r)]), Color("f28c28"))
			ci.draw_line(c + Vector2(-r * 0.2, -r * 0.1), c + Vector2(0, -r * 0.05), Color("c76a12"), maxf(1.0, tebal * 0.6))
		"apel":
			ci.draw_line(c + Vector2(0, -r * 0.55), c + Vector2(r * 0.12, -r), Color("5a3315"), tebal)
			ci.draw_circle(c + Vector2(0, r * 0.1), r * 0.82, Color("d93a3a"))
			ci.draw_circle(c + Vector2(-r * 0.3, -r * 0.15), r * 0.18, Color(1, 1, 1, 0.45))
			ci.draw_circle(c + Vector2(r * 0.38, -r * 0.8), r * 0.2, Color("3f9b4a"))
		"cangkir":
			var biru := Color("4a8fd9")
			ci.draw_arc(c + Vector2(r * 0.52, 0), r * 0.3, -PI / 2, PI / 2, 10, biru.darkened(0.2), tebal)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.62, -r * 0.5), c + Vector2(r * 0.62, -r * 0.5),
				c + Vector2(r * 0.45, r * 0.55), c + Vector2(-r * 0.45, r * 0.55)]), biru)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.62, -r * 0.5), Vector2(r * 1.24, r * 0.2)), Color("b7743a"))
			ci.draw_rect(Rect2(c + Vector2(-r * 0.9, r * 0.55), Vector2(r * 1.8, r * 0.22)), Color("e8e0d0"))
		_:
			ci.draw_circle(c, r * 0.8, Color.GRAY)
