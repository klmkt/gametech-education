class_name ProtoModeBlok
extends VBoxContainer
## Layar soal Matematika: panel soal kiri, panggung tengah, palet kanan, ruang susun bawah.

signal dijawab(benar: bool, pesan: String)
signal pesan(teks: String)
signal kunci(aktif: bool)

const URUTAN_PALET := ["tambah", "ambil", "pindahkan", "bagi_rata", "ulangi", "jawab"]

var soal: Dictionary
var panggung: ProtoPanggung
var zona: ProtoZonaBlok
var mimo: ProtoMimoGambar
var berjalan := false
var _blok_disorot: ProtoBlok = null


func setup(p_soal: Dictionary) -> ProtoModeBlok:
	soal = p_soal
	add_theme_constant_override("separation", 12)
	zona = ProtoZonaBlok.new(false)
	zona.soal = soal

	var atas := HBoxContainer.new()
	atas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	atas.add_theme_constant_override("separation", 12)
	add_child(atas)

	# Panel soal
	var ps := PanelContainer.new()
	ps.custom_minimum_size.x = 410
	atas.add_child(ps)
	var vs := VBoxContainer.new()
	vs.add_theme_constant_override("separation", 8)
	ps.add_child(vs)
	vs.add_child(ProtoUiTheme.label("SOAL", 16, ProtoUiTheme.UNGU_MUDA))
	var teks := RichTextLabel.new()
	teks.bbcode_enabled = true
	teks.size_flags_vertical = Control.SIZE_EXPAND_FILL
	teks.add_theme_font_size_override("normal_font_size", 21)
	teks.add_theme_font_size_override("bold_font_size", 21)
	teks.add_theme_color_override("font_outline_color", ProtoUiTheme.KREM)
	teks.add_theme_constant_override("line_separation", 6)
	teks.text = soal.teks_jadi
	vs.add_child(teks)
	var baris_mimo := HBoxContainer.new()
	vs.add_child(baris_mimo)
	mimo = ProtoMimoGambar.new()
	baris_mimo.add_child(mimo)
	var balon := PanelContainer.new()
	balon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	balon.add_theme_stylebox_override("panel", ProtoUiTheme.kotak(Color("f6e7c8"), 12, 0, Color.TRANSPARENT, 8))
	var tip := ProtoUiTheme.label(soal.tip_jadi, 16)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.custom_minimum_size.x = 240
	balon.add_child(tip)
	baris_mimo.add_child(balon)

	# Panggung
	panggung = ProtoPanggung.new()
	panggung.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panggung.size_flags_vertical = Control.SIZE_EXPAND_FILL
	atas.add_child(panggung)
	panggung.siapkan(soal)

	# Palet
	var pp := ProtoPanelPalet.new()
	pp.custom_minimum_size.x = 240
	pp.add_theme_stylebox_override("panel", ProtoUiTheme.kotak(Color(0.12, 0.08, 0.22, 0.7), 16, 0, Color.TRANSPARENT, 12))
	atas.add_child(pp)
	var vp := VBoxContainer.new()
	vp.add_theme_constant_override("separation", 7)
	pp.add_child(vp)
	vp.add_child(ProtoUiTheme.label("PALET BLOK", 16, ProtoUiTheme.KREM))
	for t in URUTAN_PALET:
		if t in soal.palet:
			vp.add_child(ProtoItemPalet.new().setup(t, zona))
	var buang := ProtoUiTheme.label("Seret blok ke sini untuk membuangnya.", 14, Color(ProtoUiTheme.KREM, 0.7))
	buang.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	buang.custom_minimum_size.x = 200
	if soal.palet.size() <= 4:
		vp.add_child(buang)
	else:
		pp.tooltip_text = buang.text

	# Ruang susun
	var bawah := HBoxContainer.new()
	bawah.custom_minimum_size.y = 200
	bawah.add_theme_constant_override("separation", 12)
	add_child(bawah)
	var pr := PanelContainer.new()
	pr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bawah.add_child(pr)
	var vr := VBoxContainer.new()
	pr.add_child(vr)
	vr.add_child(ProtoUiTheme.label("RUANG SUSUN", 16, ProtoUiTheme.UNGU_MUDA))
	var gulir := ScrollContainer.new()
	gulir.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gulir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vr.add_child(gulir)
	gulir.add_child(zona)

	var vt := VBoxContainer.new()
	vt.custom_minimum_size.x = 230
	vt.add_theme_constant_override("separation", 12)
	bawah.add_child(vt)
	var reset := ProtoUiTheme.tombol("Reset", ProtoUiTheme.MAWAR, 20)
	reset.pressed.connect(_reset)
	vt.add_child(reset)
	var jalan := ProtoUiTheme.tombol("> JALANKAN", ProtoUiTheme.KUNING, 28, ProtoUiTheme.TEKS)
	jalan.size_flags_vertical = Control.SIZE_EXPAND_FILL
	jalan.pressed.connect(jalankan)
	vt.add_child(jalan)
	return self


func _reset() -> void:
	zona.kosongkan()
	panggung.atur_isi(soal.isi_awal_jadi)


func jalankan() -> void:
	if berjalan:
		return
	var program := zona.ke_program()
	if program.is_empty():
		pesan.emit("Ruang susun masih kosong. Seret blok dari palet dulu, ya!")
		return
	berjalan = true
	kunci.emit(true)
	mimo.ekspresi = "netral"
	panggung.atur_isi(soal.isi_awal_jadi)
	await get_tree().create_timer(0.25).timeout
	var ids: Array = soal.wadah.map(func(w): return w.id)
	var nama := {}
	for w in soal.wadah:
		nama[w.id] = w.nama
	var hasil := ProtoInterpreter.jalankan(program, soal.isi_awal_jadi, ids, nama)
	for ev in hasil.peristiwa:
		_sorot(ev.get("ref"))
		await panggung.putar(ev)
	_sorot(null)
	berjalan = false
	kunci.emit(false)
	if hasil.galat != "":
		mimo.ekspresi = "berpikir"
		dijawab.emit(false, hasil.galat)
		return
	if not hasil.dijawab:
		pesan.emit("Programnya sudah jalan, tapi belum ada blok Jawab. Taruh Jawab di akhir untuk mengunci jawabanmu.")
		return
	var vars: Dictionary = soal.nilai.duplicate()
	vars.merge(hasil.isi, true)
	if ProtoSoalBank.evaluasi(soal.cek, vars) == true:
		mimo.ekspresi = "senang"
		dijawab.emit(true, "Isi panggung sudah sesuai soal: %s." % _ringkas(hasil.isi))
	else:
		mimo.ekspresi = "berpikir"
		dijawab.emit(false, "Hasil susunanmu: %s.\nBaca lagi soalnya, lalu lihat di langkah mana hasilnya meleset." % _ringkas(hasil.isi))


func _ringkas(isi: Dictionary) -> String:
	var bagian := []
	for w in soal.wadah:
		bagian.append("%s berisi %d %s" % [w.nama, isi[w.id], soal.objek])
	return ", ".join(bagian)


func _sorot(ref) -> void:
	if _blok_disorot != null and is_instance_valid(_blok_disorot):
		_blok_disorot.sorot(false)
	_blok_disorot = ref if ref is ProtoBlok and is_instance_valid(ref) else null
	if _blok_disorot:
		_blok_disorot.sorot(true)


# ---------------------------------------------------------------- contoh susunan

func pasang_solusi() -> void:
	zona.kosongkan()
	for d in soal.solusi:
		zona.tambah_blok(_blok_dari(d))


func _nilai_solusi(v):
	var ids: Array = soal.wadah.map(func(w): return w.id)
	if v is String and not (v in ids):
		return int(ProtoSoalBank.evaluasi(v, soal.nilai))
	return v


func _blok_dari(d: Dictionary) -> ProtoBlok:
	var b := ProtoBlok.new().setup(d.tipe, soal)
	for k in d:
		if k != "tipe" and k != "isi":
			b.atur(k, _nilai_solusi(d[k]))
	for c in d.get("isi", []):
		b.zona_dalam.tambah_blok(_blok_dari(c))
	return b


func _teks_blok(d: Dictionary) -> String:
	var nama := {}
	for w in soal.wadah:
		nama[w.id] = w.nama
	match d.tipe:
		"tambah":
			return "Tambah %d %s ke %s" % [_nilai_solusi(d.jumlah), soal.objek, nama[d.wadah]]
		"ambil":
			return "Ambil %d dari %s" % [_nilai_solusi(d.jumlah), nama[d.wadah]]
		"pindahkan":
			return "Pindahkan %d dari %s ke %s" % [_nilai_solusi(d.jumlah), nama[d.dari], nama[d.ke]]
		"bagi_rata":
			return "Bagi rata %s ke %d wadah" % [nama[d.dari], _nilai_solusi(d.n)]
		"ulangi":
			var dalam: Array = d.isi.map(func(c): return _teks_blok(c))
			return "Ulangi %d kali [ %s ]" % [_nilai_solusi(d.n), ", ".join(dalam)]
	return "Jawab"


func tampilkan_jawaban() -> void:
	pasang_solusi()


func teks_penjelasan() -> String:
	var langkah: Array = soal.solusi.map(func(d): return _teks_blok(d))
	return "%s\n\n[b]Contoh susunan:[/b] %s\n(Sudah dipasang di ruang susun. Tekan JALANKAN untuk melihatnya.)" % [soal.penjelasan_jadi, "  >  ".join(langkah)]
