extends Control
## Peta 6 level: Hutan Angka (1-4) dan Taman Kata (5-6). Level dibuka berurutan.
## Bingkai 1600 x 720 diletakkan di tengah supaya posisi titik level tetap.

const POSISI := {
	1: Vector2(190, 530), 2: Vector2(420, 340), 3: Vector2(660, 540),
	4: Vector2(900, 330), 5: Vector2(1150, 500), 6: Vector2(1390, 310),
}
const JUDUL := {
	1: "Tambah & Ambil", 2: "Ulangi", 3: "Bagi Rata", 4: "Campuran",
	5: "Teko Biru Nenek", 6: "Dari Kebun ke Cangkir",
}

var bingkai: Control
var tombol_level: Dictionary = {}


func _ready() -> void:
	theme = Tema.buat()
	var latar := Latar.new()
	latar.area = "Hutan Angka"
	add_child(latar)
	var taman := Latar.new()
	taman.area = "Taman Kata"
	taman.anchor_left = 0.64
	taman.clip_contents = true
	add_child(taman)

	bingkai = Control.new()
	bingkai.size = Vector2(1600, 720)
	bingkai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bingkai)
	resized.connect(_tengahkan)
	_tengahkan()

	var jalur := _Jalur.new()
	jalur.size = bingkai.size
	bingkai.add_child(jalur)
	for lv in POSISI:
		_titik_level(lv)

	_label_area("HUTAN ANGKA", Vector2(60, 120), Tema.TOSKA)
	_label_area("TAMAN KATA", Vector2(1060, 120), Tema.MAWAR)

	var bar := HBoxContainer.new()
	bar.position = Vector2(24, 20)
	bar.size = Vector2(1552, 72)
	bar.add_theme_constant_override("separation", 20)
	bingkai.add_child(bar)
	var kembali := Tema.tombol("< Menu", Tema.UNGU_MUDA, 22)
	kembali.custom_minimum_size = Vector2(150, 64)
	kembali.pressed.connect(func(): GameState.ganti_layar("res://scenes/layar/Menu.tscn"))
	bar.add_child(kembali)
	var judul := Tema.label("Peta Wonderland", 40, Tema.KREM)
	judul.add_theme_color_override("font_outline_color", Tema.UNGU)
	judul.add_theme_constant_override("outline_size", 10)
	judul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(judul)
	var pt := PanelContainer.new()
	pt.add_theme_stylebox_override("panel", Tema.panel_gelap(10))
	var ht := HBoxContainer.new()
	pt.add_child(ht)
	var bt := BarisBintang.new()
	bt.maks = 1
	bt.jumlah = 1
	bt.ukuran = 16
	ht.add_child(bt)
	ht.add_child(Tema.label("%d / %d" % [GameState.total_bintang(), GameState.maks_bintang()], 26, Tema.KREM))
	bar.add_child(pt)

	var jam := JamTeh.new()
	jam.custom_minimum_size = Vector2(210, 210)
	jam.size = jam.custom_minimum_size
	jam.position = Vector2(1360, 490)
	jam.langkah = GameState.langkah_jam()
	bingkai.add_child(jam)


func _tengahkan() -> void:
	bingkai.position = ((size - bingkai.size) / 2.0).floor()


func _label_area(t: String, p: Vector2, warna: Color) -> void:
	var l := Tema.label(t, 26, Tema.KREM)
	l.add_theme_stylebox_override("normal", Tema.kotak(Color(warna, 0.85), 14, 0, Color.TRANSPARENT, 10))
	l.position = p
	bingkai.add_child(l)


func _titik_level(lv: int) -> void:
	var terbuka := lv <= GameState.level_terbuka
	var selesai := lv < GameState.level_terbuka
	var pusat: Vector2 = POSISI[lv]
	var warna := Tema.area_warna(SoalDB.area_level(lv))
	var b := Button.new()
	b.text = str(lv) if terbuka else ""
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 52)
	b.size = Vector2(124, 124)
	b.position = pusat - b.size / 2.0
	b.pivot_offset = b.size / 2.0
	var isi := warna if terbuka else Color(0.45, 0.42, 0.52)
	for k in ["normal", "hover", "pressed", "disabled"]:
		var s := Tema.kotak(isi.lightened(0.1) if k == "hover" else isi, 62, 6, Tema.KUNING if selesai else Tema.KREM, 0)
		s.border_width_bottom = 12 if k != "pressed" else 6
		s.border_color = Tema.KUNING if selesai else isi.darkened(0.35)
		b.add_theme_stylebox_override(k, s)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, Tema.KREM)
	b.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.3))
	b.add_theme_constant_override("outline_size", 8)
	b.disabled = not terbuka
	b.pressed.connect(_main.bind(lv))
	b.pressed.connect(Sfx.putar.bind("klik"))
	bingkai.add_child(b)
	tombol_level[lv] = b
	if not terbuka:
		var g := _Gembok.new()
		g.size = b.size
		b.add_child(g)
	elif not selesai:
		# level berikutnya berdenyut
		var tw := b.create_tween().set_loops()
		tw.tween_property(b, "scale", Vector2(1.08, 1.08), 0.5).set_trans(Tween.TRANS_SINE)
		tw.tween_property(b, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE)

	var info := VBoxContainer.new()
	info.position = pusat + Vector2(-110, 70)
	info.size = Vector2(220, 80)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_theme_constant_override("separation", 0)
	bingkai.add_child(info)
	var nama := Tema.label(JUDUL[lv], 21, Tema.KREM)
	nama.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nama.add_theme_color_override("font_outline_color", Tema.UNGU)
	nama.add_theme_constant_override("outline_size", 8)
	info.add_child(nama)
	if terbuka:
		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		info.add_child(hb)
		var bt := BarisBintang.new()
		bt.maks = 1
		bt.jumlah = 1
		bt.ukuran = 12
		hb.add_child(bt)
		var n := Tema.label("%d / %d" % [GameState.bintang_level(lv), SoalDB.soal_level(lv).size() * 3], 20, Tema.KREM)
		n.add_theme_color_override("font_outline_color", Tema.UNGU)
		n.add_theme_constant_override("outline_size", 6)
		hb.add_child(n)


func _main(lv: int) -> void:
	GameState.mulai_level(lv)
	GameState.ganti_layar("res://scenes/layar_soal/LayarSoal.tscn")


class _Jalur:
	extends Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var titik: Array = []
		for lv in range(1, 7):
			titik.append(POSISI[lv])
		for i in titik.size() - 1:
			var a: Vector2 = titik[i]
			var b: Vector2 = titik[i + 1]
			var kontrol := (a + b) / 2.0 + Vector2(0, -60 if i % 2 == 0 else 60)
			var n := 24
			for k in n:
				var t := float(k) / n
				var p := a.lerp(kontrol, t).lerp(kontrol.lerp(b, t), t)
				var sudah := i + 1 < GameState.level_terbuka
				draw_circle(p, 7, Color(Tema.KUNING, 0.95) if sudah else Color(Tema.KREM, 0.55))


class _Gembok:
	extends Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		Gambar.gembok(self, size / 2.0, 54)
