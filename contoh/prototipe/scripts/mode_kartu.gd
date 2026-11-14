class_name ProtoModeKartu
extends HBoxContainer
## Layar soal Bahasa Indonesia: teks bacaan di kiri, pertanyaan + slot + kartu di kanan.

signal dijawab(benar: bool, pesan: String)
signal pesan(teks: String)
signal kunci(aktif: bool)

var soal: Dictionary
var teks_bacaan: RichTextLabel
var slots: Array[ProtoSlotKartu] = []
var kolam: ProtoKolamKartu
var kartu_semua: Dictionary = {}


func setup(p_soal: Dictionary) -> ProtoModeKartu:
	soal = p_soal
	add_theme_constant_override("separation", 14)

	# Teks bacaan
	var pk := PanelContainer.new()
	pk.custom_minimum_size.x = 600
	add_child(pk)
	var vk := VBoxContainer.new()
	vk.add_theme_constant_override("separation", 8)
	pk.add_child(vk)
	vk.add_child(ProtoUiTheme.label("BACAAN", 16, ProtoUiTheme.UNGU_MUDA))
	vk.add_child(ProtoUiTheme.label(soal.bacaan_judul, 26, ProtoUiTheme.UNGU))
	teks_bacaan = RichTextLabel.new()
	teks_bacaan.bbcode_enabled = true
	teks_bacaan.size_flags_vertical = Control.SIZE_EXPAND_FILL
	teks_bacaan.add_theme_font_size_override("normal_font_size", 19)
	teks_bacaan.add_theme_font_size_override("italics_font_size", 19)
	teks_bacaan.add_theme_constant_override("line_separation", 5)
	vk.add_child(teks_bacaan)
	tulis_bacaan([])

	# Pertanyaan, slot, kartu
	var kanan := VBoxContainer.new()
	kanan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kanan.add_theme_constant_override("separation", 10)
	add_child(kanan)

	var pq := PanelContainer.new()
	pq.add_theme_stylebox_override("panel", ProtoUiTheme.kotak(ProtoUiTheme.KUNING, 14, 0, Color.TRANSPARENT, 12))
	var tanya := ProtoUiTheme.label(soal.pertanyaan, 22)
	tanya.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pq.add_child(tanya)
	kanan.add_child(pq)

	kolam = ProtoKolamKartu.new()
	var ps := PanelContainer.new()
	var vs := VBoxContainer.new()
	vs.add_theme_constant_override("separation", 8)
	ps.add_child(vs)
	kanan.add_child(ps)
	for s in soal.slot:
		var baris := HBoxContainer.new()
		baris.add_theme_constant_override("separation", 10)
		var lbl := ProtoUiTheme.label(s.label, 20, ProtoUiTheme.UNGU)
		lbl.custom_minimum_size = Vector2(170, 0)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		baris.add_child(lbl)
		var slot := ProtoSlotKartu.new().setup(s.jawaban, kolam)
		baris.add_child(slot)
		vs.add_child(baris)
		slots.append(slot)

	var baris_bawah := HBoxContainer.new()
	baris_bawah.size_flags_vertical = Control.SIZE_EXPAND_FILL
	baris_bawah.add_theme_constant_override("separation", 12)
	kanan.add_child(baris_bawah)
	var vkolam := VBoxContainer.new()
	vkolam.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	baris_bawah.add_child(vkolam)
	vkolam.add_child(ProtoUiTheme.label("KARTU  (seret ke slot, atau ketuk)", 16, ProtoUiTheme.KREM))
	kolam.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vkolam.add_child(kolam)
	var acak: Array = soal.kartu.duplicate()
	acak.shuffle()
	for d in acak:
		var k := ProtoKartu.new().setup(d)
		k.diketuk.connect(_kartu_diketuk)
		kartu_semua[k.id] = k
		kolam.terima_kartu(k)
	var periksa := ProtoUiTheme.tombol("PERIKSA", ProtoUiTheme.KUNING, 26, ProtoUiTheme.TEKS)
	periksa.custom_minimum_size = Vector2(210, 0)
	periksa.pressed.connect(periksa_jawaban)
	baris_bawah.add_child(periksa)
	return self


func tulis_bacaan(sorot: Array) -> void:
	var teks := ""
	for p in soal.bacaan:
		var t: String = p
		for s in sorot:
			t = t.replace(s, "[bgcolor=#f2c14e]%s[/bgcolor]" % s)
		teks += t + "\n\n"
	teks_bacaan.text = teks.strip_edges()


func _kartu_diketuk(k: ProtoKartu) -> void:
	if k.get_parent() is ProtoSlotKartu:
		kolam.terima_kartu(k)
		return
	for s in slots:
		if s.kartu == null and not s.terkunci:
			s.terima_kartu(k)
			return
	pesan.emit("Semua slot sudah terisi. Ketuk kartu di slot untuk mengembalikannya.")


func periksa_jawaban() -> void:
	for s in slots:
		if s.kartu == null:
			pesan.emit("Isi semua slot dulu, ya!")
			return
	kunci.emit(true)
	var salah: Array[ProtoSlotKartu] = []
	var benar_n := 0
	for s in slots:
		if s.terkunci:
			benar_n += 1
		elif s.kartu.id == s.jawaban:
			s.kunci()
			benar_n += 1
		else:
			salah.append(s)
	var sorot := []
	for s in salah:
		s.kartu.goyang()
		var b: String = kartu_semua[s.jawaban].bukti
		if b != "":
			sorot.append(b)
	await get_tree().create_timer(0.7).timeout
	for s in salah:
		kolam.terima_kartu(s.kartu)
	tulis_bacaan(sorot)
	kunci.emit(false)
	if salah.is_empty():
		dijawab.emit(true, "Semua kartu sudah di tempat yang tepat.")
	else:
		dijawab.emit(false, "%d dari %d kartu sudah tepat dan terkunci. Kalimat yang disorot kuning di bacaan bisa membantumu." % [benar_n, slots.size()])


## Menaruh kartu benar ke setiap slot (tanpa mengunci).
func pasang_jawaban() -> void:
	for s in slots:
		if not s.terkunci:
			s.terima_kartu(kartu_semua[s.jawaban])


func tampilkan_jawaban() -> void:
	pasang_jawaban()
	for s in slots:
		if not s.terkunci:
			s.kunci()
	var semua := []
	for s in slots:
		var b: String = kartu_semua[s.jawaban].bukti
		if b != "":
			semua.append(b)
	tulis_bacaan(semua)


func teks_penjelasan() -> String:
	return soal.penjelasan
