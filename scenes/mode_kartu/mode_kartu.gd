class_name ModeKartu
extends HBoxContainer
## Layar soal Bahasa Indonesia: teks bacaan di kiri (bisa digulir), pertanyaan + slot + kartu di kanan.
## Kartu benar terkunci dengan kilau, kartu salah bergoyang dan kembali ke kolam,
## kalimat bukti tersorot di bacaan saat salah atau saat petunjuk dibuka.

signal dijawab(benar: bool, pesan: String)
signal pesan(teks: String)
signal kunci(aktif: bool)

var siap: SoalSiap
var data: SoalData
var teks_bacaan: RichTextLabel
var slots: Array[SlotKartu] = []
var kolam: KolamKartu
var kartu_semua: Dictionary = {}
var mimo: MimoGambar
var balon: Label


func setup(p_siap: SoalSiap) -> ModeKartu:
	siap = p_siap
	data = siap.data
	add_theme_constant_override("separation", 12)

	# Teks bacaan
	var pk := PanelContainer.new()
	pk.custom_minimum_size.x = 600
	add_child(pk)
	var vk := VBoxContainer.new()
	vk.add_theme_constant_override("separation", 6)
	pk.add_child(vk)
	vk.add_child(Tema.label("BACAAN", 18, Tema.UNGU_MUDA))
	vk.add_child(Tema.label(data.bacaan.judul, 30, Tema.UNGU))
	teks_bacaan = RichTextLabel.new()
	teks_bacaan.bbcode_enabled = true
	teks_bacaan.size_flags_vertical = Control.SIZE_EXPAND_FILL
	teks_bacaan.scroll_active = true
	teks_bacaan.scroll_following = false
	for k in ["normal_font_size", "italics_font_size", "bold_font_size"]:
		teks_bacaan.add_theme_font_size_override(k, Tema.TEKS_BACAAN)
	vk.add_child(teks_bacaan)
	tulis_bacaan([])

	var kanan := VBoxContainer.new()
	kanan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kanan.add_theme_constant_override("separation", 10)
	add_child(kanan)

	# Mimo + pertanyaan
	var atas := HBoxContainer.new()
	atas.add_theme_constant_override("separation", 8)
	kanan.add_child(atas)
	mimo = MimoGambar.new()
	mimo.custom_minimum_size = Vector2(72, 84)
	atas.add_child(mimo)
	var pq := PanelContainer.new()
	pq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pq.add_theme_stylebox_override("panel", Tema.kotak(Tema.KUNING, 16, 0, Color.TRANSPARENT, 12))
	var vq := VBoxContainer.new()
	pq.add_child(vq)
	var tanya := Tema.label(data.pertanyaan, 26)
	tanya.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vq.add_child(tanya)
	balon = Tema.label("", 20, Tema.UNGU)
	balon.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	balon.visible = false
	vq.add_child(balon)
	atas.add_child(pq)

	# Slot (dua kolom bila lebih dari 3)
	kolam = KolamKartu.new()
	var ps := PanelContainer.new()
	var grid := GridContainer.new()
	grid.columns = 2 if data.slot.size() > 3 else 1
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 8)
	ps.add_child(grid)
	kanan.add_child(ps)
	for s in data.slot:
		var baris := HBoxContainer.new()
		baris.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		baris.add_theme_constant_override("separation", 10)
		var lbl := Tema.label(s.label, 22, Tema.UNGU)
		lbl.custom_minimum_size = Vector2(60 if s.label.length() <= 2 else 180, 0)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		baris.add_child(lbl)
		var slot := SlotKartu.new().setup(s.label, s.jawaban, kolam)
		baris.add_child(slot)
		grid.add_child(baris)
		slots.append(slot)

	# Kolam kartu + tombol Periksa
	var bawah := HBoxContainer.new()
	bawah.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bawah.add_theme_constant_override("separation", 12)
	kanan.add_child(bawah)
	var vkolam := VBoxContainer.new()
	vkolam.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bawah.add_child(vkolam)
	var jk := Tema.label("KARTU  (seret ke slot, atau ketuk)", 20, Tema.KREM)
	jk.add_theme_color_override("font_outline_color", Tema.UNGU)
	jk.add_theme_constant_override("outline_size", 6)
	vkolam.add_child(jk)
	kolam.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vkolam.add_child(kolam)
	var acak: Array = data.kartu.duplicate()
	acak.shuffle()
	for d in acak:
		var k := Kartu.new().setup(d)
		k.diketuk.connect(_kartu_diketuk)
		kartu_semua[k.id] = k
		kolam.terima_kartu(k)
	var periksa := Tema.tombol("PERIKSA", Tema.KUNING, 30, Tema.TEKS)
	periksa.custom_minimum_size = Vector2(220, Tema.TINGGI_TOMBOL_UTAMA)
	periksa.size_flags_vertical = Control.SIZE_SHRINK_END
	periksa.pressed.connect(periksa_jawaban)
	bawah.add_child(periksa)
	return self


func tulis_bacaan(sorot: Array) -> void:
	var teks := ""
	var pertama := -1
	for i in data.bacaan.paragraf.size():
		var t: String = data.bacaan.paragraf[i]
		for s in sorot:
			if s in t:
				t = t.replace(s, "[bgcolor=#f2c14e]%s[/bgcolor]" % s)
				if pertama < 0:
					pertama = i
		teks += t + "\n\n"
	teks_bacaan.text = teks.strip_edges()
	if pertama >= 0:
		teks_bacaan.scroll_to_paragraph.call_deferred(pertama * 2)


func _kartu_diketuk(k: Kartu) -> void:
	if k.get_parent() is SlotKartu:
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
	var salah: Array[SlotKartu] = []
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
		mimo.ekspresi = "senang"
		dijawab.emit(true, "Semua kartu sudah di tempat yang tepat.")
	else:
		mimo.ekspresi = "berpikir"
		dijawab.emit(false, "%d dari %d kartu sudah tepat dan terkunci. Kalimat yang disorot kuning di bacaan bisa membantumu." % [benar_n, slots.size()])


func mimo_bilang(teks: String, ekspresi := "netral") -> void:
	balon.text = teks
	balon.visible = true
	mimo.ekspresi = ekspresi


## Tahap 1: arahan. Tahap 2: sorot kalimat bukti untuk slot pertama yang belum terkunci.
func tunjukkan_hint(tahap: int) -> void:
	if tahap == 1:
		mimo_bilang(data.hint[0] if not data.hint.is_empty() else "Baca lagi bacaannya pelan-pelan.", "berpikir")
		return
	for s in slots:
		if not s.terkunci:
			var b: String = kartu_semua[s.jawaban].bukti
			tulis_bacaan([b])
			mimo_bilang("Kalimat yang disorot kuning membantu menjawab slot \"%s\"." % s.label, "senang")
			return


## Menaruh kartu benar ke setiap slot (tanpa mengunci). Dipakai uji otomatis.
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
	return data.penjelasan
