extends Control
## Menu Utama: judul, Jam Teh Raksasa, Mimo, tombol Main, keterangan tidak berafiliasi.

var dialog: Dialog
var tombol_suara: Button


func _ready() -> void:
	theme = Tema.buat()
	var latar := Latar.new()
	latar.area = "Hutan Angka"
	add_child(latar)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	for k in ["margin_left", "margin_right"]:
		m.add_theme_constant_override(k, 80)
	m.add_theme_constant_override("margin_top", 40)
	m.add_theme_constant_override("margin_bottom", 20)
	add_child(m)
	var v := VBoxContainer.new()
	m.add_child(v)
	var h := HBoxContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 40)
	v.add_child(h)

	var kiri := VBoxContainer.new()
	kiri.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kiri.alignment = BoxContainer.ALIGNMENT_CENTER
	kiri.add_theme_constant_override("separation", 16)
	h.add_child(kiri)
	var judul1 := Tema.label("Wonderland:", 58, Tema.KUNING)
	var judul2 := Tema.label("Blok Ajaib", 96, Tema.KREM)
	for l in [judul1, judul2]:
		l.add_theme_color_override("font_outline_color", Tema.UNGU)
		l.add_theme_constant_override("outline_size", 14)
		kiri.add_child(l)
	var sub := Tema.label("Jam Teh Raksasa berhenti berdetik!\nBantu Mimo memutarnya lagi dengan memecahkan soal.", 28, Tema.KREM)
	kiri.add_child(sub)
	var jarak := Control.new()
	jarak.custom_minimum_size.y = 12
	kiri.add_child(jarak)
	var ada_progres := GameState.level_terbuka > 1 or not GameState.bintang.is_empty()
	var main := Tema.tombol("Lanjutkan" if ada_progres else "Main", Tema.KUNING, 40, Tema.TEKS)
	main.custom_minimum_size = Vector2(380, 100)
	main.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	main.pressed.connect(func(): GameState.ganti_layar("res://scenes/layar/Peta.tscn"))
	kiri.add_child(main)
	var baris := HBoxContainer.new()
	baris.add_theme_constant_override("separation", 14)
	kiri.add_child(baris)
	tombol_suara = Tema.tombol("", Tema.UNGU_MUDA, 22)
	tombol_suara.custom_minimum_size = Vector2(200, Tema.TINGGI_TOMBOL)
	tombol_suara.pressed.connect(_ganti_suara)
	baris.add_child(tombol_suara)
	_perbarui_suara()
	if ada_progres:
		var ulang := Tema.tombol("Mulai dari awal", Tema.MAWAR, 22)
		ulang.custom_minimum_size = Vector2(240, Tema.TINGGI_TOMBOL)
		ulang.pressed.connect(_konfirmasi_ulang)
		baris.add_child(ulang)

	var kanan := VBoxContainer.new()
	kanan.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(kanan)
	var jam := JamTeh.new()
	jam.custom_minimum_size = Vector2(380, 360)
	jam.langkah = GameState.langkah_jam()
	kanan.add_child(jam)
	var mimo := MimoGambar.new()
	mimo.custom_minimum_size = Vector2(150, 170)
	mimo.ekspresi = "senang"
	mimo.position = Vector2(-40, 200)
	jam.add_child(mimo)

	var catatan := Tema.label("Bukan soal TKA resmi. Tidak berafiliasi dengan Kemendikdasmen maupun Pusmendik.  ·  Tanpa iklan, tanpa login, tanpa data pribadi.", 17, Color(Tema.KREM, 0.75))
	catatan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	catatan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(catatan)

	dialog = Dialog.new()
	add_child(dialog)


func _perbarui_suara() -> void:
	tombol_suara.text = "Suara: Nyala" if Sfx.aktif else "Suara: Mati"


func _konfirmasi_ulang() -> void:
	dialog.tampilkan("Mulai dari awal?", "Semua bintang dan level yang sudah terbuka akan dihapus.", "berpikir",
		[["Batal", Tema.TOSKA, func(): pass], ["Hapus progres", Tema.MAWAR, _hapus_progres]])


func _ganti_suara() -> void:
	Sfx.aktif = not Sfx.aktif
	_perbarui_suara()


func _hapus_progres() -> void:
	GameState.reset()
	GameState.ganti_layar("res://scenes/layar/Menu.tscn")
