class_name BarisBintang
extends Control
## Deretan bintang (terisi / kosong). muncul() menganimasikan bintang satu per satu.

var maks := 3:
	set(v):
		maks = v
		_atur_ukuran()
var jumlah := 0:
	set(v):
		jumlah = v
		queue_redraw()
var ukuran := 28.0:
	set(v):
		ukuran = v
		_atur_ukuran()
## true bila bintang diletakkan di atas panel terang (bintang kosong digambar ungu).
var latar_terang := false
var _skala: Array[float] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_atur_ukuran()


func _atur_ukuran() -> void:
	custom_minimum_size = Vector2(maks * ukuran * 2.2, ukuran * 2.2)
	_skala.resize(maks)
	_skala.fill(1.0)
	queue_redraw()


func _draw() -> void:
	var lebar := maks * ukuran * 2.2
	var x0 := (size.x - lebar) / 2.0 + ukuran * 1.1
	for i in maks:
		var k: float = _skala[i] if i < _skala.size() else 1.0
		Gambar.bintang(self, Vector2(x0 + i * ukuran * 2.2, size.y / 2.0), ukuran * k, i < jumlah, latar_terang)


## Animasi: bintang terisi muncul satu per satu sambil berbunyi.
func muncul(n: int) -> void:
	jumlah = 0
	for i in n:
		await get_tree().create_timer(0.25).timeout
		jumlah = i + 1
		Sfx.putar("bintang")
		var tw := create_tween()
		tw.tween_method(_atur_skala.bind(i), 1.6, 1.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _atur_skala(v: float, i: int) -> void:
	if i < _skala.size():
		_skala[i] = v
	queue_redraw()
