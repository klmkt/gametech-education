extends Control
## Scene gameplay prototipe: memuat soal satu per satu (mode blok atau kartu),
## menghitung percobaan, dan menampilkan umpan balik benar / salah.
## Jalankan dengan argumen `-- --autotest [--shots=DIR]` untuk uji otomatis.

var daftar: Array = []
var indeks := 0
var soal: Dictionary
var mode: Control
var percobaan := 0
var selesai := false

var latar: ProtoLatar
var label_judul: Label
var label_percobaan: Label
var wadah_mode: MarginContainer
var penghalang: Control
var toast: PanelContainer
var toast_label: Label
var overlay: Control
var ov_judul: Label
var ov_pesan: RichTextLabel
var ov_tombol: Button
var ov_mimo: ProtoMimoGambar
var _aksi_overlay := ""
var _hasil_uji = null


func _ready() -> void:
	theme = ProtoUiTheme.buat()
	latar = ProtoLatar.new()
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(latar)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		m.add_theme_constant_override(k, 14)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)

	var bar_panel := PanelContainer.new()
	bar_panel.add_theme_stylebox_override("panel", ProtoUiTheme.kotak(Color(0.12, 0.08, 0.22, 0.8), 14, 0, Color.TRANSPARENT, 6))
	v.add_child(bar_panel)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	bar_panel.add_child(bar)
	label_judul = ProtoUiTheme.label("", 22, ProtoUiTheme.KREM)
	label_judul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label_judul.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(label_judul)
	label_percobaan = ProtoUiTheme.label("", 20, ProtoUiTheme.KUNING)
	label_percobaan.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(label_percobaan)
	var sebelum := ProtoUiTheme.tombol("<", ProtoUiTheme.UNGU_MUDA, 20)
	sebelum.custom_minimum_size = Vector2(56, 48)
	sebelum.pressed.connect(func(): muat(indeks - 1))
	bar.add_child(sebelum)
	var lewati := ProtoUiTheme.tombol("Lewati >", ProtoUiTheme.UNGU_MUDA, 20)
	lewati.custom_minimum_size = Vector2(0, 48)
	lewati.pressed.connect(func(): muat(indeks + 1))
	bar.add_child(lewati)

	wadah_mode = MarginContainer.new()
	wadah_mode.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(wadah_mode)

	penghalang = Control.new()
	penghalang.set_anchors_preset(Control.PRESET_FULL_RECT)
	penghalang.mouse_filter = Control.MOUSE_FILTER_STOP
	penghalang.visible = false
	add_child(penghalang)

	_bangun_toast()
	_bangun_overlay()

	daftar = ProtoSoalBank.semua()
	muat(0)
	if OS.get_cmdline_user_args().has("--autotest"):
		_autotest.call_deferred()


func _bangun_toast() -> void:
	var lapis := VBoxContainer.new()
	lapis.set_anchors_preset(Control.PRESET_FULL_RECT)
	lapis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lapis)
	var jarak := Control.new()
	jarak.custom_minimum_size.y = 80
	jarak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(jarak)
	toast = PanelContainer.new()
	toast.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.add_theme_stylebox_override("panel", ProtoUiTheme.kotak(ProtoUiTheme.UNGU, 14, 3, ProtoUiTheme.KUNING, 14))
	toast.modulate.a = 0.0
	toast_label = ProtoUiTheme.label("", 20, ProtoUiTheme.KREM)
	toast.add_child(toast_label)
	lapis.add_child(toast)


func _bangun_overlay() -> void:
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)
	var redup := ColorRect.new()
	redup.color = Color(0.05, 0.02, 0.1, 0.55)
	redup.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(redup)
	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(tengah)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", ProtoUiTheme.kotak(ProtoUiTheme.KREM, 22, 5, ProtoUiTheme.KUNING, 24))
	tengah.add_child(panel)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	panel.add_child(h)
	ov_mimo = ProtoMimoGambar.new()
	ov_mimo.custom_minimum_size = Vector2(110, 130)
	ov_mimo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ov_mimo)
	var vv := VBoxContainer.new()
	vv.add_theme_constant_override("separation", 12)
	h.add_child(vv)
	ov_judul = ProtoUiTheme.label("", 34, ProtoUiTheme.UNGU)
	vv.add_child(ov_judul)
	ov_pesan = RichTextLabel.new()
	ov_pesan.bbcode_enabled = true
	ov_pesan.fit_content = true
	ov_pesan.custom_minimum_size.x = 640
	ov_pesan.add_theme_font_size_override("normal_font_size", 21)
	ov_pesan.add_theme_font_size_override("bold_font_size", 21)
	ov_pesan.add_theme_font_size_override("italics_font_size", 21)
	vv.add_child(ov_pesan)
	ov_tombol = ProtoUiTheme.tombol("", ProtoUiTheme.TOSKA, 24)
	ov_tombol.size_flags_horizontal = Control.SIZE_SHRINK_END
	ov_tombol.custom_minimum_size.x = 260
	ov_tombol.pressed.connect(_tombol_overlay)
	vv.add_child(ov_tombol)


func muat(i: int) -> void:
	indeks = wrapi(i, 0, daftar.size())
	soal = ProtoSoalBank.siapkan(daftar[indeks])
	percobaan = 0
	selesai = false
	overlay.visible = false
	penghalang.visible = false
	if mode:
		mode.queue_free()
	if soal.mode == "blok":
		mode = ProtoModeBlok.new().setup(soal)
	else:
		mode = ProtoModeKartu.new().setup(soal)
	mode.dijawab.connect(_saat_dijawab)
	mode.pesan.connect(tampilkan_pesan)
	mode.kunci.connect(func(aktif): penghalang.visible = aktif)
	wadah_mode.add_child(mode)
	latar.area = soal.area
	label_judul.text = "%s  ·  Soal %d dari %d  ·  %s" % [soal.area, indeks + 1, daftar.size(), soal.judul]
	_perbarui_percobaan()


func _perbarui_percobaan() -> void:
	label_percobaan.text = "Percobaan %d dari 3" % mini(percobaan + 1, 3)


func _saat_dijawab(benar: bool, pesan: String) -> void:
	_hasil_uji = benar
	if selesai:
		return
	if benar:
		selesai = true
		_overlay("Benar, hebat!", pesan, "Soal berikutnya", "lanjut", "senang")
		return
	percobaan += 1
	if percobaan >= 3:
		selesai = true
		mode.tampilkan_jawaban()
		_overlay("Ayo lihat caranya", mode.teks_penjelasan(), "Soal berikutnya", "lanjut", "berpikir")
	else:
		_perbarui_percobaan()
		_overlay("Belum tepat", "%s\n\nKamu masih punya %d kesempatan lagi." % [pesan, 3 - percobaan], "Coba lagi", "tutup", "berpikir")


func _overlay(judul: String, pesan: String, tombol: String, aksi: String, ekspresi: String) -> void:
	ov_judul.text = judul
	ov_judul.add_theme_color_override("font_color", ProtoUiTheme.TOSKA.darkened(0.2) if ekspresi == "senang" else ProtoUiTheme.MAWAR.darkened(0.1))
	ov_pesan.text = pesan
	ov_tombol.text = tombol
	ov_mimo.ekspresi = ekspresi
	_aksi_overlay = aksi
	overlay.visible = true
	overlay.modulate.a = 0.0
	create_tween().tween_property(overlay, "modulate:a", 1.0, 0.2)


func _tombol_overlay() -> void:
	overlay.visible = false
	if _aksi_overlay == "lanjut":
		if indeks == daftar.size() - 1:
			_overlay("Jam Teh berdetik lagi!", "Semua soal prototipe sudah selesai. Mimo mengadakan pesta teh!", "Main lagi", "ulang", "senang")
		else:
			muat(indeks + 1)
	elif _aksi_overlay == "ulang":
		muat(0)


func tampilkan_pesan(teks: String) -> void:
	toast_label.text = teks
	var tw := create_tween()
	tw.tween_property(toast, "modulate:a", 1.0, 0.15)
	tw.tween_interval(2.8)
	tw.tween_property(toast, "modulate:a", 0.0, 0.4)


# ---------------------------------------------------------------- uji otomatis

func _tunggu_hasil() -> Variant:
	for f in 3000:
		if _hasil_uji != null:
			return _hasil_uji
		await get_tree().process_frame
	return "timeout"


func _foto(dir: String, nama: String) -> void:
	if dir == "":
		return
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join(nama + ".png"))


func _autotest() -> void:
	Engine.time_scale = 4.0
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			dir = a.substr(8)
	var gagal := 0
	for i in daftar.size():
		muat(i)
		await get_tree().process_frame
		await get_tree().process_frame
		var id: String = soal.id
		if i == 0 or i == 4:
			await _foto(dir, "%02d_%s_awal" % [i, id])
		# Uji jawaban salah dulu pada beberapa soal
		if i in [0, 3, 4, 8]:
			_hasil_uji = null
			if soal.mode == "blok":
				var b := ProtoBlok.new().setup("tambah", soal)
				b.atur("jumlah", 10)
				mode.zona.tambah_blok(b)
				mode.zona.tambah_blok(ProtoBlok.new().setup("jawab", soal))
				mode.jalankan()
			else:
				var ks: Array = mode.kartu_semua.values()
				for s in mode.slots:
					var salah_k: ProtoKartu = ks.filter(func(k): return k.id != s.jawaban and k.get_parent() is not ProtoSlotKartu)[0]
					s.terima_kartu(salah_k)
				mode.periksa_jawaban()
			var r1 = await _tunggu_hasil()
			print("[AUTOTEST] %s jawaban salah -> %s (harus false)" % [id, r1])
			if r1 != false:
				gagal += 1
			await _foto(dir, "%02d_%s_salah" % [i, id])
			overlay.visible = false
		_hasil_uji = null
		if soal.mode == "blok":
			mode.pasang_solusi()
			await get_tree().process_frame
			mode.jalankan()
		else:
			mode.pasang_jawaban()
			mode.periksa_jawaban()
		var r2 = await _tunggu_hasil()
		print("[AUTOTEST] %s solusi benar -> %s (harus true)  nilai=%s" % [id, r2, soal.get("nilai", {})])
		if r2 != true:
			gagal += 1
		await _foto(dir, "%02d_%s_benar" % [i, id])
	print("[AUTOTEST] SELESAI, gagal = %d" % gagal)
	get_tree().quit(1 if gagal > 0 else 0)
