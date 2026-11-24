class_name ZonaBlok
extends PanelContainer
## Tempat menaruh blok: ruang susun (dalam = false) atau isi blok Ulangi (dalam = true).
## Blok Ulangi tidak boleh masuk ke Ulangi lain (satu tingkat saja).
## Zona akar (ruang susun) menyimpan riwayat untuk Urungkan dan membatasi jumlah blok.

signal berubah
signal pesan(teks: String)

const MAKS_RIWAYAT := 30

var dalam := false
var siap: SoalSiap
var box: Container
var _riwayat: Array = []


func _init(p_dalam: bool = false) -> void:
	dalam = p_dalam
	if dalam:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		box = h
		add_theme_stylebox_override("panel", Tema.kotak(Color(1, 1, 1, 0.3), 12, 2, Color(1, 1, 1, 0.8), 6))
		custom_minimum_size = Vector2(160, 64)
	else:
		var f := HFlowContainer.new()
		f.add_theme_constant_override("h_separation", 12)
		f.add_theme_constant_override("v_separation", 12)
		box = f
		add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(box)
	mouse_filter = Control.MOUSE_FILTER_STOP
	box.child_entered_tree.connect(func(_n): queue_redraw())
	box.child_exiting_tree.connect(func(_n): queue_redraw.call_deferred())


func akar() -> ZonaBlok:
	var z: ZonaBlok = self
	var p := get_parent()
	while p != null:
		if p is ZonaBlok:
			z = p
		p = p.get_parent()
	return z


func daftar_blok() -> Array:
	return box.get_children().filter(func(c): return c is Blok and not c.is_queued_for_deletion())


func ke_program(dengan_ref := true) -> Array:
	return daftar_blok().map(func(b): return b.ke_program(dengan_ref))


func jumlah_blok() -> int:
	var n := 0
	for b in daftar_blok():
		n += b.jumlah_blok()
	return n


func boleh(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	match data.get("jenis_drag", ""):
		"palet":
			return not (dalam and data.tipe == "ulangi")
		"blok":
			var b: Blok = data.blok
			return not (dalam and b.tipe == "ulangi")
	return false


func _can_drop_data(_p: Vector2, data: Variant) -> bool:
	return boleh(data)


func _drop_data(_p: Vector2, data: Variant) -> void:
	sisipkan(data, -1)


func sisipkan(data: Dictionary, indeks: int) -> void:
	var a := akar()
	var b: Blok
	if data.jenis_drag == "palet":
		if a.penuh():
			a.pesan.emit("Ruang susun sudah penuh (paling banyak %d blok). Buang blok yang tidak perlu dulu." % siap.data.maks_blok)
			return
		a.catat()
		b = Blok.new().setup(data.tipe, siap)
	else:
		b = data.blok
		if b == null or not is_instance_valid(b):
			return
		a.catat()
		if b.get_parent() == box and indeks > b.get_index():
			indeks -= 1
		b.get_parent().remove_child(b)
	tambah_blok(b, indeks)
	Sfx.putar("pasang")
	_pop(b)


## Ketuk blok di palet: taruh di akhir. Jika blok terakhir adalah Ulangi yang masih kosong,
## blok baru masuk ke dalamnya (supaya Ulangi bisa dipakai tanpa menyeret).
func tambah_dari_palet(tipe: String) -> void:
	var semua := daftar_blok()
	if tipe != "ulangi" and not semua.is_empty():
		var akhir: Blok = semua[-1]
		if akhir.tipe == "ulangi" and akhir.zona_dalam.daftar_blok().is_empty():
			akhir.zona_dalam.sisipkan({"jenis_drag": "palet", "tipe": tipe}, -1)
			return
	sisipkan({"jenis_drag": "palet", "tipe": tipe}, -1)


func penuh() -> bool:
	return siap != null and jumlah_blok() >= siap.data.maks_blok


func tambah_blok(b: Blok, indeks: int = -1) -> void:
	box.add_child(b)
	if indeks >= 0:
		box.move_child(b, mini(indeks, box.get_child_count() - 1))


func _pop(b: Blok) -> void:
	b.pivot_offset = b.size / 2.0
	b.scale = Vector2(0.85, 0.85)
	var tw := b.create_tween()
	tw.tween_property(b, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func kosongkan() -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	queue_redraw()
	_beri_tahu.call_deferred()


# ---------------------------------------------------------------- urungkan

## Dipanggil SEBELUM susunan berubah (hanya bermakna di zona akar).
func catat() -> void:
	_riwayat.append(ke_program(false))
	if _riwayat.size() > MAKS_RIWAYAT:
		_riwayat.pop_front()
	_beri_tahu.call_deferred()


func bisa_urungkan() -> bool:
	return not _riwayat.is_empty()


func urungkan() -> void:
	if _riwayat.is_empty():
		return
	muat(_riwayat.pop_back())


## Mengganti seluruh isi dengan program (tanpa mencatat riwayat).
func muat(program: Array) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	for d in program:
		tambah_blok(Blok.dari_data(d, siap))
	queue_redraw()
	_beri_tahu.call_deferred()


func _beri_tahu() -> void:
	berubah.emit()


func _draw() -> void:
	if not daftar_blok().is_empty():
		return
	var f := ThemeDB.fallback_font
	if dalam:
		draw_string(f, Vector2(12, size.y / 2.0 + 7), "taruh blok di sini", HORIZONTAL_ALIGNMENT_LEFT, size.x - 20, 19, Color(1, 1, 1, 0.9))
	else:
		draw_string(f, Vector2(14, 44), "Seret blok dari palet ke sini, atau ketuk bloknya. Blok dijalankan dari kiri ke kanan.", HORIZONTAL_ALIGNMENT_LEFT, size.x - 28, 22, Color(Tema.TEKS, 0.45))
