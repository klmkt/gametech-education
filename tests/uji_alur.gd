extends Node
## Uji alur: memainkan game dari Menu sampai Tamat secara otomatis.
## - Setiap soal Matematika dijawab dengan susunan contoh (solusi), sebagian dicoba salah dulu.
## - Setiap soal kartu dijawab dengan kartu benar, sebagian dicoba salah dulu.
## - Satu soal sengaja salah 3 kali untuk menguji penjelasan dan 0 bintang.
## - Menguji juga petunjuk 2 tahap, Urungkan, batas blok, simpan-muat, dan layar Peta/Hasil/Tamat.
##
## Jalankan (dengan jendela, bisa menyimpan tangkapan layar):
##   godot --path . res://tests/UjiAlur.tscn -- --shots=C:/folder/foto
## Tanpa jendela:
##   godot --headless --path . res://tests/UjiAlur.tscn

var gagal := 0
var dir_foto := ""
var _foto_n := 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			dir_foto = a.substr(8)
	GameState.BERKAS = "user://uji_progres.cfg"
	GameState.reset()
	Sfx.aktif = false
	Engine.time_scale = 6.0
	_lepas_dari_scene.call_deferred()


## Runner tes tidak boleh menjadi current_scene, karena change_scene menghapusnya.
func _lepas_dari_scene() -> void:
	var pengganti := Node.new()
	get_tree().root.add_child(pengganti)
	get_tree().current_scene = pengganti
	_jalan()


func cek(kondisi: bool, pesan: String) -> void:
	if kondisi:
		print("  ok     " + pesan)
	else:
		gagal += 1
		print("  GAGAL  " + pesan)


func tunggu(detik: float) -> void:
	await get_tree().create_timer(detik).timeout


func foto(nama: String) -> void:
	if dir_foto == "" or DisplayServer.get_name() == "headless":
		return
	await tunggu(0.6)
	await RenderingServer.frame_post_draw
	_foto_n += 1
	get_viewport().get_texture().get_image().save_png(dir_foto.path_join("%02d_%s.png" % [_foto_n, nama]))


func layar() -> Node:
	return get_tree().current_scene


func ke_layar(path: String) -> Node:
	await GameState.ganti_layar(path)
	await tunggu(0.3)
	return layar()


## Menunggu dialog umpan balik muncul; mengembalikan judulnya.
func tunggu_dialog(ls) -> String:
	for i in 2000:
		if ls.dialog.visible:
			return ls.dialog._judul.text
		await get_tree().process_frame
	return "timeout"


func _jalan() -> void:
	print("== Menu")
	var menu = await ke_layar("res://scenes/layar/Menu.tscn")
	cek(menu.name == "Menu", "Menu terbuka")
	await foto("menu")
	print("== Peta")
	var peta = await ke_layar("res://scenes/layar/Peta.tscn")
	cek(peta.tombol_level[1].disabled == false and peta.tombol_level[2].disabled, "Hanya level 1 terbuka di awal")
	await foto("peta_awal")

	for lv in range(1, 7):
		print("== Level %d" % lv)
		GameState.mulai_level(lv)
		var ls = await ke_layar("res://scenes/layar_soal/LayarSoal.tscn")
		if lv == 1:
			await tunggu(0.5)
			var tut := ls.get_children().filter(func(c): return c is Tutorial)
			cek(tut.size() == 1, "Tutorial Mimo muncul di soal pertama level 1")
			await foto("tutorial")
			for t in tut:
				for i in 3:
					t.lanjut()
			cek(GameState.tutorial_selesai, "Tutorial tercatat selesai")
		for i in ls.daftar.size():
			var lanjut := await _main_soal(ls, lv, i)
			if not lanjut:
				break
			if i < ls.daftar.size() - 1:
				await tunggu(0.3)
		await tunggu(1.0)
		var hasil = layar()
		cek(hasil.name == "Hasil", "Layar Hasil muncul setelah level %d" % lv)
		await tunggu(2.5)
		await foto("hasil_level%d" % lv)
		cek(GameState.level_terbuka == lv + 1, "Level %d terbuka" % (lv + 1))

	print("== Tamat")
	var hasil_akhir = layar()
	var tombol: Button = hasil_akhir.find_child("Lanjut", true, false)
	tombol.pressed.emit()
	await tunggu(1.5)
	cek(layar().name == "Tamat", "Layar Tamat muncul setelah level 6")
	cek(GameState.tamat(), "GameState tamat")
	await foto("tamat")
	print("   total bintang %d / %d" % [GameState.total_bintang(), GameState.maks_bintang()])
	cek(GameState.total_bintang() > 0 and GameState.total_bintang() < GameState.maks_bintang(), "Total bintang masuk akal (ada soal yang sengaja salah)")

	print("== Simpan dan muat")
	var sebelum := GameState.total_bintang()
	GameState.bintang.clear()
	GameState.level_terbuka = 1
	GameState.muat()
	cek(GameState.total_bintang() == sebelum and GameState.level_terbuka == 7, "Progres terbaca lagi dari berkas")
	var peta2 = await ke_layar("res://scenes/layar/Peta.tscn")
	cek(not peta2.tombol_level[6].disabled, "Semua level terbuka di peta")
	await foto("peta_akhir")

	print("== Putar HP")
	var putar: CanvasLayer = get_node("/root/PutarHp")
	get_tree().root.size_changed.emit()
	cek(not putar._tutup.visible, "Layar Putar HP tersembunyi saat landscape")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.BERKAS))
	print("")
	print("HASIL UJI ALUR: %s (gagal %d)" % ["LULUS" if gagal == 0 else "GAGAL", gagal])
	get_tree().quit(0 if gagal == 0 else 1)


## Memainkan satu soal. Mengembalikan false bila level sudah selesai.
func _main_soal(ls, lv: int, i: int) -> bool:
	await tunggu(0.4)
	var data: SoalData = ls.daftar[i]
	var mode = ls.mode
	var id := data.id
	var coba_salah := (i == 0)          # soal pertama tiap level: salah sekali dulu
	var gagal_total := (lv == 3 and i == 1)  # satu soal: salah 3 kali
	if lv == 1 and i == 0:
		await foto("soal_awal_%s" % id)
	if coba_salah or gagal_total:
		for k in (3 if gagal_total else 1):
			_jawab_salah(mode, data)
			var j := await tunggu_dialog(ls)
			var harap := "Ayo lihat caranya" if (gagal_total and k == 2) else "Belum tepat"
			cek(j == harap, "%s jawaban salah ke-%d -> '%s'" % [id, k + 1, j])
			if k == 0:
				await foto("salah_%s" % id)
			if j != "Ayo lihat caranya":
				ls.dialog.tekan(-1)  # "Coba lagi"
				await tunggu(0.2)
		if gagal_total:
			await foto("penjelasan_%s" % id)
			var sebelum := GameState.hasil_level.size()
			ls.dialog.tekan(0)
			cek(GameState.hasil_level.size() == sebelum + 1 and GameState.hasil_level[-1] == 0, "%s selesai dengan 0 bintang setelah 3x salah" % id)
			return i < ls.daftar.size() - 1
	# Petunjuk dua tahap (diuji di soal ke-2 setiap level)
	if i == 1:
		ls.buka_hint()
		ls.buka_hint()
		cek(ls.tahap_hint == 2 and ls.tombol_hint.disabled, "%s petunjuk 2 tahap terbuka" % id)
		await foto("hint_%s" % id)
	if id == "M-01-02":
		await uji_input_blok(mode, id)
	if id == "B-06-02":
		await uji_input_kartu(mode, id)
	if data.mode == "blok":
		_uji_urungkan(mode, id)
		mode.pasang_solusi()
		await get_tree().process_frame
		if lv == 4 and i == 2:
			await foto("susunan_%s" % id)
		mode.jalankan()
	else:
		mode.pasang_jawaban()
		if i == 0:
			await foto("kartu_%s" % id)
		mode.periksa_jawaban()
	var judul := await tunggu_dialog(ls)
	cek(judul == "Benar, hebat!", "%s solusi benar -> '%s'  %s" % [id, judul, ls.siap.nilai])
	var harap_bintang := 2 if coba_salah else 3
	await tunggu(1.0)
	if (lv == 2 and i == 0) or (lv == 5 and i == 0):
		await foto("benar_%s" % id)
	var sebelum := GameState.hasil_level.size()
	ls.dialog.tekan(0)
	cek(GameState.hasil_level.size() == sebelum + 1 and GameState.hasil_level[-1] == harap_bintang, "%s dapat %d bintang" % [id, harap_bintang])
	return true


func _jawab_salah(mode, data: SoalData) -> void:
	if data.mode == "blok":
		mode.zona.muat([{"tipe": "jawab"}])
		mode.jalankan()
	else:
		var ks: Array = mode.kartu_semua.values()
		for s in mode.slots:
			if s.terkunci or s.kartu != null:
				continue
			var salah_k = ks.filter(func(k): return k.id != s.jawaban and not k.terkunci and k.get_parent() is not SlotKartu)
			if salah_k.is_empty():
				salah_k = ks.filter(func(k): return not k.terkunci and k.get_parent() is not SlotKartu)
			s.terima_kartu(salah_k[0])
		mode.periksa_jawaban()


# ---------------------------------------------------------------- input sungguhan

func _klik(p: Vector2, tekan: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = tekan
	e.position = p
	e.global_position = p
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if tekan else 0
	get_viewport().push_input(e, true)


func _gerak(p: Vector2, sebelum: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	e.relative = p - sebelum
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(e, true)


func ketuk(c: Control) -> void:
	var p := c.get_global_rect().get_center()
	_klik(p, true)
	await get_tree().process_frame
	_klik(p, false)
	await get_tree().process_frame


func seret(dari: Control, ke: Control) -> void:
	var a := dari.get_global_rect().get_center()
	var b := ke.get_global_rect().get_center()
	_klik(a, true)
	await get_tree().process_frame
	var sebelum := a
	for i in range(1, 13):
		var p := a.lerp(b, i / 12.0)
		_gerak(p, sebelum)
		sebelum = p
		await get_tree().process_frame
	_klik(b, false)
	await get_tree().process_frame
	await get_tree().process_frame


## Dipanggil di soal M-01-02: ketuk palet, seret palet ke ruang susun, seret blok ke palet (buang).
func uji_input_blok(mode: ModeBlok, id: String) -> void:
	mode.zona.muat([])
	await get_tree().process_frame
	await ketuk(mode.item_palet["ambil"])
	cek(mode.zona.jumlah_blok() == 1, "%s ketuk palet menambah blok" % id)
	await seret(mode.item_palet["jawab"], mode.zona)
	cek(mode.zona.jumlah_blok() == 2 and mode.zona.daftar_blok()[-1].tipe == "jawab", "%s seret blok dari palet ke ruang susun" % id)
	var blok: Blok = mode.zona.daftar_blok()[0]
	var plus: Button = blok._widget["jumlah"].get_parent().get_child(blok._widget["jumlah"].get_index() + 1)
	await ketuk(plus)
	await ketuk(plus)
	cek(blok.nilai.jumlah == 3, "%s tombol + mengubah angka blok" % id)
	await seret(mode.zona.daftar_blok()[1], mode.item_palet["tambah"].get_parent())
	await get_tree().process_frame
	cek(mode.zona.jumlah_blok() == 1, "%s seret blok ke palet membuangnya" % id)


## Dipanggil di soal B-06-01: seret kartu ke slot, lalu ketuk kartu di slot untuk mengembalikannya.
func uji_input_kartu(mode: ModeKartu, id: String) -> void:
	var slot: SlotKartu = mode.slots[0]
	var k: Kartu = mode.kartu_semua[slot.jawaban]
	await seret(k, slot)
	cek(slot.kartu == k, "%s seret kartu ke slot" % id)
	await ketuk(k)
	cek(slot.kartu == null and k.get_parent() == mode.kolam.box, "%s ketuk kartu di slot mengembalikannya ke kolam" % id)


func _uji_urungkan(mode: ModeBlok, id: String) -> void:
	mode.zona.muat([])
	var maks := mode.siap.data.maks_blok
	for k in maks + 2:
		mode.zona.tambah_dari_palet("jawab")
	cek(mode.zona.jumlah_blok() == maks, "%s batas %d blok berlaku" % [id, maks])
	mode.zona.urungkan()
	cek(mode.zona.jumlah_blok() == maks - 1, "%s Urungkan menghapus blok terakhir" % id)
