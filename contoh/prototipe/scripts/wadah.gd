class_name ProtoWadah
extends Control
## Satu wadah di panggung (meja, keranjang, nampan). Menggambar dirinya dan isinya.

const TINGGI_LABEL := 32.0

var id := ""
var nama := ""
var jenis := "keranjang"
var objek := "kue"
var jumlah := 0
## Objek yang sedang terbang menuju wadah ini (sudah dipesan tempatnya).
var cadang := 0
var sorot := Color.TRANSPARENT


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _badan() -> Rect2:
	return Rect2(Vector2.ZERO, Vector2(size.x, size.y - TINGGI_LABEL))


func area_isi() -> Rect2:
	var r := _badan()
	match jenis:
		"meja":
			return Rect2(r.position.x + 10, r.position.y + 4, r.size.x - 20, r.size.y - 46)
		"keranjang":
			return Rect2(r.position.x + r.size.x * 0.12, r.position.y + 4, r.size.x * 0.76, r.size.y - 16)
		"nampan":
			return Rect2(r.position.x + 8, r.position.y + 4, r.size.x - 16, r.size.y - 26)
	return r.grow(-8)


func _ukuran_token(n: int, area: Rect2) -> float:
	var s := 40.0
	while s > 10.0:
		var kolom := maxi(1, int(area.size.x / s))
		var baris := ceili(float(n) / kolom)
		if baris * s <= area.size.y:
			break
		s -= 2.0
	return s


func ukuran_token() -> float:
	return _ukuran_token(maxi(1, jumlah + cadang), area_isi())


## Posisi lokal pusat objek ke-i. Objek ditumpuk dari bawah, tiap baris di tengah.
func pos_token(i: int) -> Vector2:
	var area := area_isi()
	var n := maxi(jumlah + cadang, i + 1)
	var s := _ukuran_token(n, area)
	var kolom := maxi(1, int(area.size.x / s))
	var baris_ke := i / kolom
	var kol := i % kolom
	var dipakai := mini(n - baris_ke * kolom, kolom)
	var x0 := area.position.x + (area.size.x - dipakai * s) / 2.0
	return Vector2(x0 + kol * s + s / 2.0, area.end.y - baris_ke * s - s / 2.0)


func _draw() -> void:
	var r := _badan()
	if sorot.a > 0.0:
		draw_style_box(ProtoUiTheme.kotak(sorot, 18), Rect2(Vector2.ZERO, size).grow(6))
	match jenis:
		"meja":
			var kayu := Color("8a5a35")
			draw_rect(Rect2(r.position.x + 18, r.end.y - 28, 14, 28), kayu.darkened(0.25))
			draw_rect(Rect2(r.end.x - 32, r.end.y - 28, 14, 28), kayu.darkened(0.25))
			draw_style_box(ProtoUiTheme.kotak(kayu, 6), Rect2(r.position.x, r.end.y - 42, r.size.x, 16))
		"keranjang":
			var anyam := Color("c48a4a")
			var atas := r.end.y - minf(r.size.y * 0.55, 80.0)
			var poly := PackedVector2Array([
				Vector2(r.position.x + 2, atas), Vector2(r.end.x - 2, atas),
				Vector2(r.end.x - r.size.x * 0.12, r.end.y), Vector2(r.position.x + r.size.x * 0.12, r.end.y)])
			draw_colored_polygon(poly, anyam)
			var y := atas + 14.0
			while y < r.end.y - 4:
				var t := (y - atas) / (r.end.y - atas)
				var kiri := lerpf(r.position.x + 2, r.position.x + r.size.x * 0.12, t)
				draw_line(Vector2(kiri, y), Vector2(r.end.x - (kiri - r.position.x), y), anyam.darkened(0.25), 2.0)
				y += 14.0
			draw_style_box(ProtoUiTheme.kotak(anyam.darkened(0.3), 6), Rect2(r.position.x, atas - 6, r.size.x, 12))
		"nampan":
			draw_style_box(ProtoUiTheme.kotak(Color("c9ced6"), 9), Rect2(r.position.x, r.end.y - 18, r.size.x, 18))
			draw_rect(Rect2(r.position.x + 6, r.end.y - 16, r.size.x - 12, 4), Color(1, 1, 1, 0.6))
	var s := ukuran_token()
	for i in jumlah:
		ProtoGambarObjek.gambar(self, objek, pos_token(i), s * 0.9)
	var label := Rect2(0, size.y - TINGGI_LABEL + 4, size.x, TINGGI_LABEL - 4)
	draw_style_box(ProtoUiTheme.kotak(Color(0.1, 0.06, 0.18, 0.7), 12), label)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(0, label.position.y + 21), "%s: %d" % [nama, jumlah], HORIZONTAL_ALIGNMENT_CENTER, size.x, 18, ProtoUiTheme.KREM)
