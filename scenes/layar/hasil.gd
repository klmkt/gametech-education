extends Control
## Hasil level: bintang tiap soal, jarum Jam Teh maju satu langkah, lanjut ke level berikutnya.

var dialog_baris: VBoxContainer


func _ready() -> void:
	theme = Tema.buat()
	var lv := GameState.level_aktif
	var latar := Latar.new()
	latar.area = SoalDB.area_level(lv)
	add_child(latar)

	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(tengah)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Tema.kotak(Tema.KREM, 28, 6, Tema.KUNING, 30))
	tengah.add_child(panel)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 40)
	panel.add_child(h)

	var kiri := VBoxContainer.new()
	kiri.add_theme_constant_override("separation", 12)
	h.add_child(kiri)
	kiri.add_child(Tema.label("Level %d selesai!" % lv, 46, Tema.TOSKA.darkened(0.25)))
	kiri.add_child(Tema.label(SoalDB.area_level(lv), 24, Tema.UNGU_MUDA))
	var soal := SoalDB.soal_level(lv)
	var baris_bintang: Array[BarisBintang] = []
	for i in soal.size():
		var b := HBoxContainer.new()
		b.add_theme_constant_override("separation", 16)
		var l := Tema.label("%d. %s" % [i + 1, soal[i].judul], 26)
		l.custom_minimum_size.x = 400
		b.add_child(l)
		var bt := BarisBintang.new()
		bt.ukuran = 20
		bt.latar_terang = true
		b.add_child(bt)
		baris_bintang.append(bt)
		kiri.add_child(b)
	var total := 0
	for n in GameState.hasil_level:
		total += n
	kiri.add_child(Tema.label("Bintang di level ini: %d dari %d" % [total, soal.size() * 3], 26, Tema.UNGU))
	var tombol := HBoxContainer.new()
	tombol.add_theme_constant_override("separation", 14)
	kiri.add_child(tombol)
	var peta := Tema.tombol("Peta", Tema.UNGU_MUDA, 26)
	peta.custom_minimum_size = Vector2(180, Tema.TINGGI_TOMBOL)
	peta.pressed.connect(func(): GameState.ganti_layar("res://scenes/layar/Peta.tscn"))
	tombol.add_child(peta)
	var lanjut: Button
	if lv >= SoalDB.JUMLAH_LEVEL:
		lanjut = Tema.tombol("Pesta teh!", Tema.KUNING, 28, Tema.TEKS)
		lanjut.pressed.connect(func(): GameState.ganti_layar("res://scenes/layar/Tamat.tscn"))
	else:
		lanjut = Tema.tombol("Level berikutnya >", Tema.KUNING, 28, Tema.TEKS)
		lanjut.pressed.connect(_level_berikutnya.bind(lv + 1))
	lanjut.name = "Lanjut"
	lanjut.custom_minimum_size = Vector2(320, Tema.TINGGI_TOMBOL_UTAMA)
	tombol.add_child(lanjut)

	var kanan := VBoxContainer.new()
	kanan.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(kanan)
	var jam := JamTeh.new()
	jam.custom_minimum_size = Vector2(300, 290)
	kanan.add_child(jam)
	var ket := Tema.label("", 22, Tema.UNGU)
	ket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kanan.add_child(ket)
	var mimo := MimoGambar.new()
	mimo.custom_minimum_size = Vector2(110, 130)
	mimo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mimo.ekspresi = "senang"
	kanan.add_child(mimo)

	var akhir := GameState.langkah_jam()
	if GameState.level_baru_selesai:
		jam.langkah = akhir - 1
		ket.text = "Jarum Jam Teh maju satu langkah!"
	else:
		jam.langkah = akhir
		ket.text = "Jam Teh: %d dari 6 langkah" % akhir
	_animasi(baris_bintang, jam, akhir)


func _animasi(baris_bintang: Array[BarisBintang], jam: JamTeh, akhir: int) -> void:
	await get_tree().create_timer(0.5).timeout
	for i in baris_bintang.size():
		var n: int = GameState.hasil_level[i] if i < GameState.hasil_level.size() else 0
		await baris_bintang[i].muncul(n)
		await get_tree().create_timer(0.15).timeout
	if GameState.level_baru_selesai:
		Sfx.putar("benar")
		await jam.maju_ke(akhir, 1.2).finished
		GameState.level_baru_selesai = false


func _level_berikutnya(lv: int) -> void:
	GameState.mulai_level(lv)
	GameState.ganti_layar("res://scenes/layar_soal/LayarSoal.tscn")
