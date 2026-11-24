extends Control
## LayarSoal: memainkan 3 soal satu level (mode blok atau kartu), menghitung percobaan,
## bintang, petunjuk 2 tahap, umpan balik, dan tutorial Mimo di soal pertama level 1.

const MODE_KARTU_SCENE := preload("res://scenes/mode_kartu/ModeKartu.tscn")

var level := 1
var daftar: Array = []
var indeks := 0
var siap: SoalSiap
var mode: Control
var percobaan := 0
var tahap_hint := 0
var selesai := false

var latar: Latar
var label_judul: Label
var bintang_soal: BarisBintang
var tombol_hint: Button
var wadah_mode: MarginContainer
var penghalang: Control
var toast: PanelContainer
var toast_label: Label
var dialog: Dialog
var _tw_toast: Tween


func _ready() -> void:
	theme = Tema.buat()
	latar = Latar.new()
	add_child(latar)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		m.add_theme_constant_override(k, 12)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	v.add_child(_bar_atas())
	wadah_mode = MarginContainer.new()
	wadah_mode.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(wadah_mode)

	penghalang = Control.new()
	penghalang.set_anchors_preset(Control.PRESET_FULL_RECT)
	penghalang.mouse_filter = Control.MOUSE_FILTER_STOP
	penghalang.visible = false
	add_child(penghalang)
	_bangun_toast()
	dialog = Dialog.new()
	add_child(dialog)

	level = GameState.level_aktif
	daftar = SoalDB.soal_level(level)
	if daftar.is_empty():
		push_error("Level %d tidak punya soal" % level)
		return
	muat(0)


func _bar_atas() -> Control:
	var bar_panel := PanelContainer.new()
	bar_panel.add_theme_stylebox_override("panel", Tema.panel_gelap(8))
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 14)
	bar_panel.add_child(bar)
	var menu := Tema.tombol("< Peta", Tema.UNGU_MUDA, 22)
	menu.custom_minimum_size = Vector2(130, 60)
	menu.pressed.connect(_konfirmasi_keluar)
	bar.add_child(menu)
	label_judul = Tema.label("", 26, Tema.KREM)
	label_judul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label_judul.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_judul.clip_text = true
	bar.add_child(label_judul)
	bintang_soal = BarisBintang.new()
	bintang_soal.ukuran = 18
	bintang_soal.tooltip_text = "Bintang yang masih bisa didapat"
	bar.add_child(bintang_soal)
	tombol_hint = Tema.tombol("? Petunjuk", Tema.KUNING, 22, Tema.TEKS)
	tombol_hint.custom_minimum_size = Vector2(200, 60)
	tombol_hint.pressed.connect(buka_hint)
	bar.add_child(tombol_hint)
	return bar_panel


func _bangun_toast() -> void:
	var lapis := VBoxContainer.new()
	lapis.set_anchors_preset(Control.PRESET_FULL_RECT)
	lapis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lapis)
	var jarak := Control.new()
	jarak.custom_minimum_size.y = 90
	jarak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(jarak)
	toast = PanelContainer.new()
	toast.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.add_theme_stylebox_override("panel", Tema.kotak(Tema.UNGU, 16, 3, Tema.KUNING, 16))
	toast.modulate.a = 0.0
	toast_label = Tema.label("", 24, Tema.KREM)
	toast.add_child(toast_label)
	lapis.add_child(toast)


func muat(i: int) -> void:
	indeks = i
	var data: SoalData = daftar[indeks]
	siap = SoalDB.siapkan(data)
	percobaan = 0
	tahap_hint = 0
	selesai = false
	dialog.tutup()
	penghalang.visible = false
	if mode:
		mode.queue_free()
	if data.mode == "blok":
		mode = ModeBlok.new().setup(siap)
	else:
		mode = MODE_KARTU_SCENE.instantiate().setup(siap)
	mode.dijawab.connect(_saat_dijawab)
	mode.pesan.connect(tampilkan_pesan)
	mode.kunci.connect(func(aktif): penghalang.visible = aktif)
	wadah_mode.add_child(mode)
	latar.area = SoalDB.area_level(level)
	label_judul.text = "%s  ·  Level %d  ·  Soal %d dari %d  ·  %s" % [SoalDB.area_level(level), level, indeks + 1, daftar.size(), data.judul]
	_perbarui_bar()
	# animasi masuk
	mode.modulate.a = 0.0
	create_tween().tween_property(mode, "modulate:a", 1.0, 0.25)
	if level == 1 and indeks == 0 and not GameState.tutorial_selesai and data.mode == "blok":
		_mulai_tutorial.call_deferred()


func _perbarui_bar() -> void:
	bintang_soal.jumlah = 3 - percobaan
	tombol_hint.disabled = tahap_hint >= 2
	tombol_hint.text = "? Petunjuk" if tahap_hint == 0 else ("? Petunjuk 2" if tahap_hint == 1 else "Petunjuk habis")


func buka_hint() -> void:
	if tahap_hint >= 2 or selesai:
		return
	tahap_hint += 1
	mode.tunjukkan_hint(tahap_hint)
	_perbarui_bar()


func _saat_dijawab(benar: bool, pesan: String) -> void:
	if selesai:
		return
	if benar:
		selesai = true
		var n := 3 - percobaan
		Sfx.putar("benar")
		dialog.tampilkan("Benar, hebat!", pesan, "senang", [["Lanjut", Tema.TOSKA, _selesai_soal.bind(n)]], n)
		return
	percobaan += 1
	Sfx.putar("salah")
	if percobaan >= 3:
		selesai = true
		mode.tampilkan_jawaban()
		_perbarui_bar()
		dialog.tampilkan("Ayo lihat caranya", mode.teks_penjelasan(), "berpikir", [["Lanjut", Tema.TOSKA, _selesai_soal.bind(0)]], 0)
	else:
		_perbarui_bar()
		var tombol := [["Coba lagi", Tema.TOSKA, func(): pass]]
		if tahap_hint < 2:
			tombol.push_front(["Buka petunjuk", Tema.KUNING, buka_hint])
		dialog.tampilkan("Belum tepat", "%s\n\nKamu masih punya [b]%d[/b] kesempatan lagi." % [pesan, 3 - percobaan], "berpikir", tombol)


func _selesai_soal(n_bintang: int) -> void:
	var level_selesai := GameState.catat_soal(siap.data.id, n_bintang)
	if level_selesai:
		GameState.ganti_layar("res://scenes/layar/Hasil.tscn")
	else:
		muat(indeks + 1)


func _konfirmasi_keluar() -> void:
	dialog.tampilkan("Kembali ke peta?", "Bintang di level ini belum tersimpan kalau kamu keluar sekarang.", "berpikir",
		[["Tetap main", Tema.TOSKA, func(): pass], ["Ke peta", Tema.MAWAR, func(): GameState.ganti_layar("res://scenes/layar/Peta.tscn")]])


func tampilkan_pesan(teks: String) -> void:
	toast_label.text = teks
	if _tw_toast:
		_tw_toast.kill()
	_tw_toast = create_tween()
	_tw_toast.tween_property(toast, "modulate:a", 1.0, 0.15)
	_tw_toast.tween_interval(3.0)
	_tw_toast.tween_property(toast, "modulate:a", 0.0, 0.4)


func _mulai_tutorial() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var mb := mode as ModeBlok
	var t := Tutorial.new()
	add_child(t)
	var palet: Control = mb.item_palet.values()[0].get_parent()
	t.mulai([
		[palet, "Ini palet blok. Ketuk blok Tambah, atau seret ke ruang susun di bawah."],
		[mb.zona.get_parent().get_parent(), "Ini ruang susun, tempat langkah-langkahmu. Atur angka dengan tombol + dan -, lalu taruh blok Jawab di akhir."],
		[mb.tombol_jalankan, "Tekan JALANKAN untuk melihat wortelnya bergerak. Kalau belum tepat, coba lagi saja!"],
	])
	t.selesai.connect(func():
		GameState.tutorial_selesai = true
		GameState.simpan())
