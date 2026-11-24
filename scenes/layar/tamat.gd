extends Control
## Layar tamat: Jam Teh berdetik lagi, Mimo mengadakan pesta teh, total bintang, Main lagi.


func _ready() -> void:
	theme = Tema.buat()
	var latar := Latar.new()
	latar.area = "Hutan Angka"
	add_child(latar)

	var konfeti := CPUParticles2D.new()
	konfeti.position = Vector2(800, -20)
	konfeti.amount = 90
	konfeti.lifetime = 5.0
	konfeti.preprocess = 2.0
	konfeti.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	konfeti.emission_rect_extents = Vector2(900, 10)
	konfeti.direction = Vector2(0, 1)
	konfeti.spread = 25
	konfeti.gravity = Vector2(0, 60)
	konfeti.initial_velocity_min = 60
	konfeti.initial_velocity_max = 140
	konfeti.angular_velocity_min = -200
	konfeti.angular_velocity_max = 200
	konfeti.scale_amount_min = 6
	konfeti.scale_amount_max = 12
	var warna := Gradient.new()
	warna.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
	warna.colors = PackedColorArray([Tema.KUNING, Tema.TOSKA, Tema.MAWAR, Tema.KREM])
	konfeti.color_initial_ramp = warna
	add_child(konfeti)

	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(tengah)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 40)
	tengah.add_child(h)
	var jam := JamTeh.new()
	jam.custom_minimum_size = Vector2(380, 380)
	jam.langkah = 6
	jam.semua_menyala = true
	h.add_child(jam)
	var tw := jam.create_tween().set_loops()
	tw.tween_property(jam, "langkah", 7.0, 1.0).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): jam.langkah = 1.0)
	tw.tween_property(jam, "langkah", 2.0, 1.0).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): jam.langkah = 6.0)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Tema.kotak(Tema.KREM, 28, 6, Tema.KUNING, 30))
	h.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	v.add_child(Tema.label("Jam Teh berdetik lagi!", 52, Tema.TOSKA.darkened(0.25)))
	var pesan := Tema.label("Terima kasih sudah membantu Mimo.\nAyo ikut pesta teh di Wonderland!", 28)
	v.add_child(pesan)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	v.add_child(hb)
	var bt := BarisBintang.new()
	bt.maks = 1
	bt.ukuran = 30
	hb.add_child(bt)
	hb.add_child(Tema.label("%d dari %d bintang" % [GameState.total_bintang(), GameState.maks_bintang()], 36, Tema.UNGU))
	var saran := "Kejar 3 bintang di setiap soal! Angka soal Matematika akan diacak ulang." if GameState.total_bintang() < GameState.maks_bintang() else "Sempurna! Semua bintang sudah kamu kumpulkan."
	var ls := Tema.label(saran, 22, Tema.UNGU_MUDA)
	ls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ls.custom_minimum_size.x = 560
	v.add_child(ls)
	var tombol := HBoxContainer.new()
	tombol.add_theme_constant_override("separation", 14)
	v.add_child(tombol)
	var menu := Tema.tombol("Menu", Tema.UNGU_MUDA, 26)
	menu.custom_minimum_size = Vector2(180, Tema.TINGGI_TOMBOL)
	menu.pressed.connect(func(): GameState.ganti_layar("res://scenes/layar/Menu.tscn"))
	tombol.add_child(menu)
	var lagi := Tema.tombol("Main lagi", Tema.KUNING, 30, Tema.TEKS)
	lagi.custom_minimum_size = Vector2(300, Tema.TINGGI_TOMBOL_UTAMA)
	lagi.pressed.connect(func(): GameState.ganti_layar("res://scenes/layar/Peta.tscn"))
	tombol.add_child(lagi)

	var mimo := MimoGambar.new()
	mimo.custom_minimum_size = Vector2(170, 200)
	mimo.ekspresi = "senang"
	mimo.position = Vector2(-30, 200)
	jam.add_child(mimo)
	Sfx.putar("benar")
	bt.muncul(1)
