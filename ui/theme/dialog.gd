class_name Dialog
extends Control
## Kotak dialog dengan Mimo, judul, pesan (BBCode), bintang opsional, dan 1-2 tombol.
## Pakai: dialog.tampilkan("Judul", "pesan", "senang", [["OK", Tema.TOSKA, func(): ...]], 3)

var _judul: Label
var _pesan: RichTextLabel
var _mimo: MimoGambar
var _bintang: BarisBintang
var _baris_tombol: HBoxContainer
var _panel: PanelContainer


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	var redup := ColorRect.new()
	redup.color = Color(0.05, 0.02, 0.1, 0.6)
	redup.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(redup)
	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(tengah)
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", Tema.kotak(Tema.KREM, 26, 6, Tema.KUNING, 26))
	tengah.add_child(_panel)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 22)
	_panel.add_child(h)
	_mimo = MimoGambar.new()
	_mimo.custom_minimum_size = Vector2(140, 165)
	_mimo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_mimo)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	h.add_child(v)
	_judul = Tema.label("", 40, Tema.UNGU)
	v.add_child(_judul)
	_bintang = BarisBintang.new()
	_bintang.ukuran = 30
	_bintang.latar_terang = true
	_bintang.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(_bintang)
	_pesan = RichTextLabel.new()
	_pesan.bbcode_enabled = true
	_pesan.fit_content = true
	_pesan.custom_minimum_size.x = 720
	for k in ["normal_font_size", "bold_font_size", "italics_font_size"]:
		_pesan.add_theme_font_size_override(k, 25)
	v.add_child(_pesan)
	_baris_tombol = HBoxContainer.new()
	_baris_tombol.alignment = BoxContainer.ALIGNMENT_END
	_baris_tombol.add_theme_constant_override("separation", 14)
	v.add_child(_baris_tombol)


## tombol: [[teks, warna, Callable], ...]. bintang < 0 berarti tidak ditampilkan.
func tampilkan(judul: String, pesan: String, ekspresi: String, tombol: Array, bintang := -1) -> void:
	_judul.text = judul
	_judul.add_theme_color_override("font_color", Tema.TOSKA.darkened(0.25) if ekspresi == "senang" else Tema.UNGU)
	_pesan.text = pesan
	_mimo.ekspresi = ekspresi
	for c in _baris_tombol.get_children():
		c.queue_free()
	for t in tombol:
		var b := Tema.tombol(t[0], t[1], 26, Tema.TEKS if t[1] == Tema.KUNING else Tema.KREM)
		b.custom_minimum_size = Vector2(240, Tema.TINGGI_TOMBOL)
		var aksi: Callable = t[2]
		b.pressed.connect(func(): tutup(); aksi.call())
		_baris_tombol.add_child(b)
	_bintang.visible = bintang >= 0
	_bintang.jumlah = 0
	visible = true
	modulate.a = 0.0
	_panel.pivot_offset = _panel.size / 2.0
	_panel.scale = Vector2(0.9, 0.9)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "modulate:a", 1.0, 0.18)
	tw.tween_property(_panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if bintang > 0:
		_bintang.muncul(bintang)


func tutup() -> void:
	visible = false


## Untuk uji otomatis: menekan tombol ke-i.
func tekan(i: int) -> void:
	var tombol := _baris_tombol.get_children().filter(func(c): return not c.is_queued_for_deletion())
	if i < 0:
		i = tombol.size() + i
	if i >= 0 and i < tombol.size():
		tombol[i].pressed.emit()
