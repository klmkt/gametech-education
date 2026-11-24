class_name Gambar
extends RefCounted
## Aset gambar: memakai PNG dari assets/art/ bila sudah ada, kalau belum digambar dari kode.
## Artist cukup menaruh file dengan nama yang sama; tidak perlu mengubah kode atau scene.
##
##   assets/art/objek/<kue|wortel|apel|cangkir|teko>.png   (~128 px)
##   assets/art/wadah/<meja|keranjang|nampan|piring>.png    (~256 px)
##   assets/art/latar/<hutan_angka|taman_kata>.png          (1600 x 720)
##   assets/art/mimo/mimo_<netral|senang|berpikir>.png
##   assets/art/jam/jam_badan.png, jam_jarum.png (jarum menunjuk ke atas, poros di tengah bawah)

static var _cache: Dictionary = {}


static func tekstur(path: String) -> Texture2D:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]


## Menggambar objek soal berpusat di c dengan ukuran s.
static func objek(ci: CanvasItem, jenis: String, c: Vector2, s: float) -> void:
	var tex := tekstur("res://assets/art/objek/%s.png" % jenis)
	if tex:
		ci.draw_texture_rect(tex, Rect2(c - Vector2(s, s) / 2.0, Vector2(s, s)), false)
		return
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
		"teko":
			var badan := Color("4a8fd9")
			ci.draw_line(c + Vector2(r * 0.5, 0), c + Vector2(r * 0.95, -r * 0.45), badan.darkened(0.2), tebal * 1.3)
			ci.draw_arc(c + Vector2(-r * 0.62, 0), r * 0.3, PI / 2, PI * 1.5, 10, badan.darkened(0.2), tebal)
			ci.draw_circle(c + Vector2(0, r * 0.15), r * 0.68, badan)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.35, -r * 0.6), Vector2(r * 0.7, r * 0.2)), badan.darkened(0.15))
			ci.draw_circle(c + Vector2(0, -r * 0.7), r * 0.12, KUNING_TUTUP)
		_:
			ci.draw_circle(c, r * 0.8, Color.GRAY)


const KUNING_TUTUP := Color("f2c14e")


## Bintang lima sudut (terisi atau kosong).
static func bintang(ci: CanvasItem, c: Vector2, r: float, terisi: bool, latar_terang := false) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2 + PI * i / 5.0
		var rr := r if i % 2 == 0 else r * 0.45
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	if terisi:
		ci.draw_colored_polygon(pts, Tema.KUNING)
		pts.append(pts[0])
		ci.draw_polyline(pts, Tema.KUNING.darkened(0.3), maxf(2.0, r * 0.1), true)
	else:
		var garis := Color(Tema.UNGU_MUDA, 0.55) if latar_terang else Color(1, 1, 1, 0.55)
		ci.draw_colored_polygon(pts, Color(garis, 0.15))
		pts.append(pts[0])
		ci.draw_polyline(pts, garis, maxf(2.0, r * 0.08), true)


static func gembok(ci: CanvasItem, c: Vector2, s: float) -> void:
	var w := Color(1, 1, 1, 0.85)
	ci.draw_arc(c + Vector2(0, -s * 0.15), s * 0.28, PI, TAU, 12, w, s * 0.1)
	ci.draw_rect(Rect2(c + Vector2(-s * 0.4, -s * 0.15), Vector2(s * 0.8, s * 0.6)), w)
	ci.draw_circle(c + Vector2(0, s * 0.12), s * 0.08, Tema.UNGU)
