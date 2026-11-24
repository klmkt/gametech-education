class_name ModeBlok
extends VBoxContainer
## Layar soal Matematika: panel soal kiri, panggung tengah, palet kanan, ruang susun bawah,
## tombol Jalankan di kanan bawah dekat ibu jari (GDD).

signal dijawab(benar: bool, pesan: String)
signal pesan(teks: String)
signal kunci(aktif: bool)

const PANGGUNG_SCENE := preload("res://scenes/panggung/Panggung.tscn")
const URUTAN_PALET := ["tambah", "ambil", "pindahkan", "bagi_rata", "ulangi", "jawab"]

var siap: SoalSiap
var panggung: Panggung
var zona: ZonaBlok
var mimo: MimoGambar
var teks_soal: RichTextLabel
var balon: Label
var label_jumlah: Label
var tombol_urungkan: Button
var tombol_jalankan: Button
var item_palet: Dictionary = {}
var berjalan := false
var _sorot_kalimat: Array = []
var _blok_disorot: Blok = null


func setup(p_siap: SoalSiap) -> ModeBlok:
	siap = p_siap
	add_theme_constant_override("separation", 8)
	zona = ZonaBlok.new(false)
	zona.siap = siap
	zona.pesan.connect(func(t): pesan.emit(t))
	zona.berubah.connect(_perbarui_tombol)

	var atas := HBoxContainer.new()
	atas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	atas.add_theme_constant_override("separation", 10)
	add_child(atas)
	atas.add_child(_panel_soal())

	panggung = PANGGUNG_SCENE.instantiate()
	panggung.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panggung.size_flags_vertical = Control.SIZE_EXPAND_FILL
	atas.add_child(panggung)
	panggung.siapkan(siap)

	atas.add_child(_panel_palet())
	add_child(_baris_bawah())
	_perbarui_tombol()
	return self


func _panel_soal() -> Control:
	var ps := PanelContainer.new()
	ps.custom_minimum_size.x = 470
	var vs := VBoxContainer.new()
	vs.add_theme_constant_override("separation", 6)
	ps.add_child(vs)
	vs.add_child(Tema.label("SOAL", 18, Tema.UNGU_MUDA))
	teks_soal = RichTextLabel.new()
	teks_soal.bbcode_enabled = true
	teks_soal.size_flags_vertical = Control.SIZE_EXPAND_FILL
	teks_soal.scroll_active = true
	for k in ["normal_font_size", "bold_font_size"]:
		teks_soal.add_theme_font_size_override(k, Tema.TEKS_SOAL)
	vs.add_child(teks_soal)
	_tulis_soal()
	var baris := HBoxContainer.new()
	baris.add_theme_constant_override("separation", 6)
	vs.add_child(baris)
	mimo = MimoGambar.new()
	mimo.custom_minimum_size = Vector2(60, 70)
	mimo.size_flags_vertical = Control.SIZE_SHRINK_END
	baris.add_child(mimo)
	var pb := PanelContainer.new()
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.add_theme_stylebox_override("panel", Tema.kotak(Color("f6e7c8"), 14, 0, Color.TRANSPARENT, 8))
	balon = Tema.label(siap.isi(siap.data.tip), 18)
	balon.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	balon.custom_minimum_size.x = 300
	pb.add_child(balon)
	baris.add_child(pb)
	return ps


func _panel_palet() -> Control:
	var pp := PanelPalet.new()
	pp.custom_minimum_size.x = 268
	pp.add_theme_stylebox_override("panel", Tema.panel_gelap(10))
	pp.tooltip_text = "Seret blok dari ruang susun ke sini untuk membuangnya."
	var vp := VBoxContainer.new()
	vp.add_theme_constant_override("separation", 6)
	pp.add_child(vp)
	vp.add_child(Tema.label("PALET BLOK", 18, Tema.KREM))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	vp.add_child(grid)
	for t in URUTAN_PALET:
		if t in siap.data.palet:
			var it := ItemPalet.new().setup(t, zona)
			grid.add_child(it)
			item_palet[t] = it
	return pp


func _baris_bawah() -> Control:
	var bawah := HBoxContainer.new()
	bawah.custom_minimum_size.y = 244
	bawah.add_theme_constant_override("separation", 10)
	var pr := PanelContainer.new()
	pr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bawah.add_child(pr)
	var vr := VBoxContainer.new()
	pr.add_child(vr)
	var kepala := HBoxContainer.new()
	vr.add_child(kepala)
	var judul := Tema.label("RUANG SUSUN", 18, Tema.UNGU_MUDA)
	judul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kepala.add_child(judul)
	label_jumlah = Tema.label("", 18, Tema.UNGU_MUDA)
	kepala.add_child(label_jumlah)
	var gulir := ScrollContainer.new()
	gulir.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gulir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vr.add_child(gulir)
	gulir.add_child(zona)

	var vt := VBoxContainer.new()
	vt.custom_minimum_size.x = 268
	vt.add_theme_constant_override("separation", 10)
	bawah.add_child(vt)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	vt.add_child(h)
	tombol_urungkan = Tema.tombol("Urungkan", Tema.UNGU_MUDA, 22)
	tombol_urungkan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tombol_urungkan.pressed.connect(zona.urungkan)
	h.add_child(tombol_urungkan)
	var reset := Tema.tombol("Reset", Tema.MAWAR, 22)
	reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset.pressed.connect(_reset)
	h.add_child(reset)
	tombol_jalankan = Tema.tombol("> JALANKAN", Tema.KUNING, 32, Tema.TEKS)
	tombol_jalankan.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tombol_jalankan.pressed.connect(jalankan)
	vt.add_child(tombol_jalankan)
	return bawah


func _perbarui_tombol() -> void:
	if not is_instance_valid(zona):
		return
	tombol_urungkan.disabled = not zona.bisa_urungkan()
	label_jumlah.text = "%d / %d blok" % [zona.jumlah_blok(), siap.data.maks_blok]


func _tulis_soal(aktif: int = -1) -> void:
	teks_soal.text = siap.teks_bbcode(_sorot_kalimat, aktif)


func mimo_bilang(teks: String, ekspresi := "netral") -> void:
	balon.text = teks
	mimo.ekspresi = ekspresi
	var pb := balon.get_parent() as Control
	pb.pivot_offset = Vector2(0, pb.size.y)
	pb.scale = Vector2(0.9, 0.9)
	pb.create_tween().tween_property(pb, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _reset() -> void:
	if zona.jumlah_blok() > 0:
		zona.catat()
	zona.kosongkan()
	panggung.atur_isi(siap.isi_awal)


func jalankan() -> void:
	if berjalan:
		return
	var program := zona.ke_program()
	if program.is_empty():
		pesan.emit("Ruang susun masih kosong. Seret atau ketuk blok dari palet dulu, ya!")
		return
	berjalan = true
	kunci.emit(true)
	Sfx.putar("jalankan")
	mimo.ekspresi = "netral"
	_sorot_kalimat = []
	panggung.atur_isi(siap.isi_awal)
	await get_tree().create_timer(0.25).timeout
	var hasil := Interpreter.jalankan(program, siap.isi_awal, siap.id_wadah, siap.nama_wadah)
	for ev in hasil.peristiwa:
		_sorot_blok(ev.get("ref"))
		_tulis_soal(int(siap.data.kalimat_blok.get(ev.tipe, -1)))
		await panggung.putar(ev)
	_sorot_blok(null)
	berjalan = false
	kunci.emit(false)
	if hasil.galat != "":
		_salah()
		dijawab.emit(false, hasil.galat)
		return
	if not hasil.dijawab:
		_tulis_soal()
		pesan.emit("Programnya sudah jalan, tapi belum ada blok Jawab. Taruh Jawab di akhir untuk mengunci jawabanmu.")
		return
	if siap.cek(hasil.isi):
		_tulis_soal()
		mimo.ekspresi = "senang"
		dijawab.emit(true, "Isi panggung sudah sesuai soal: %s." % siap.ringkas_isi(hasil.isi))
	else:
		_salah()
		dijawab.emit(false, "Hasil susunanmu: %s.\nBaca lagi kalimat yang disorot, lalu lihat di langkah mana hasilnya meleset." % siap.ringkas_isi(hasil.isi))


func _salah() -> void:
	mimo.ekspresi = "berpikir"
	_sorot_kalimat = siap.data.kalimat_penting.duplicate()
	_tulis_soal()


func _sorot_blok(ref) -> void:
	if _blok_disorot != null and is_instance_valid(_blok_disorot):
		_blok_disorot.sorot(false)
	_blok_disorot = ref if ref is Blok and is_instance_valid(ref) else null
	if _blok_disorot:
		_blok_disorot.sorot(true)


## Hint tahap 1: arahan + sorot kalimat penting. Tahap 2: tunjukkan langkah pertama yang benar.
func tunjukkan_hint(tahap: int) -> void:
	if tahap == 1:
		_sorot_kalimat = siap.data.kalimat_penting.duplicate()
		_tulis_soal()
		mimo_bilang(siap.isi(siap.data.hint[0]) if not siap.data.hint.is_empty() else "Baca kalimat yang disorot kuning.", "berpikir")
	else:
		var pertama: Dictionary = siap.data.solusi[0]
		mimo_bilang("Langkah pertama: %s." % siap.teks_langkah(pertama), "senang")
		if item_palet.has(pertama.tipe):
			item_palet[pertama.tipe].kedip()


# ---------------------------------------------------------------- contoh susunan

func pasang_solusi() -> void:
	zona.catat()
	zona.muat(siap.program_solusi())


func tampilkan_jawaban() -> void:
	pasang_solusi()


func teks_penjelasan() -> String:
	var langkah: Array = siap.data.solusi.map(func(d): return siap.teks_langkah(d))
	return "%s\n\n[b]Contoh susunan:[/b] %s\n[i](Sudah dipasang di ruang susun.)[/i]" % [siap.isi(siap.data.penjelasan), "  >  ".join(langkah)]
