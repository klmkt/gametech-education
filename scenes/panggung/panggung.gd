class_name Panggung
extends Control
## Menata wadah dan memutar peristiwa dari Interpreter menjadi animasi Tween.
## Tata letak: jika wadah pertama adalah meja, meja di atas dan wadah lain berjajar di bawah;
## selain itu semua wadah berjajar satu baris.

var wadah: Dictionary = {}
var urutan: Array = []
var objek := "kue"


func _ready() -> void:
	resized.connect(_atur_letak)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func siapkan(siap: SoalSiap) -> void:
	for c in get_children():
		c.queue_free()
	wadah.clear()
	urutan.clear()
	objek = siap.data.objek
	for w in siap.data.wadah:
		var n := Wadah.new()
		n.id = w.id
		n.nama = w.nama
		n.jenis = w.jenis
		n.objek = objek
		add_child(n)
		wadah[w.id] = n
		urutan.append(w.id)
	atur_isi(siap.isi_awal)
	_atur_letak.call_deferred()


func atur_isi(isi: Dictionary) -> void:
	for c in get_children():
		if c is TokenTerbang:
			c.queue_free()
	for id in wadah:
		var w: Wadah = wadah[id]
		w.jumlah = int(isi.get(id, 0))
		w.cadang = 0
		w.sorot = Color.TRANSPARENT
		w.queue_redraw()


func _draw() -> void:
	draw_style_box(Tema.kotak(Color(1, 1, 1, 0.1), 22, 2, Color(1, 1, 1, 0.25)), Rect2(Vector2.ZERO, size))


func _atur_letak() -> void:
	if urutan.is_empty() or size.x < 10:
		return
	var m := 18.0
	var lebar := size.x - m * 2
	var tinggi := size.y - m * 2
	if urutan.size() == 1:
		var s := Vector2(minf(460, lebar), minf(340, tinggi))
		_letak(wadah[urutan[0]], (size - s) / 2.0, s)
		return
	var pertama: Wadah = wadah[urutan[0]]
	if pertama.jenis == "meja":
		var atas_h := tinggi * 0.46
		var w0 := Vector2(minf(620, lebar), atas_h)
		_letak(pertama, Vector2((size.x - w0.x) / 2.0, m), w0)
		_baris(urutan.slice(1), m + atas_h + 20, tinggi - atas_h - 20, lebar)
	else:
		_baris(urutan, m + tinggi * 0.15, tinggi * 0.85, lebar)


func _baris(ids: Array, y: float, h: float, lebar: float) -> void:
	var jarak := 24.0
	var n := ids.size()
	var lw := minf(300.0, (lebar - jarak * (n - 1)) / n)
	var x := (size.x - (lw * n + jarak * (n - 1))) / 2.0
	for id in ids:
		_letak(wadah[id], Vector2(x, y), Vector2(lw, h))
		x += lw + jarak


func _letak(w: Wadah, p: Vector2, s: Vector2) -> void:
	w.position = p
	w.size = s
	w.pivot_offset = s / 2.0
	w.queue_redraw()


# ---------------------------------------------------------------- pemutaran

func putar(ev: Dictionary) -> void:
	match ev.op:
		"tambah":
			await _tambah(ev.wadah, ev.jumlah)
		"ambil":
			await _ambil(ev.wadah, ev.jumlah)
		"pindah":
			await _pindah_banyak([[ev.dari, ev.ke]], ev.jumlah)
		"bagi":
			var pasangan := []
			for w in ev.tujuan:
				pasangan.append([ev.dari, w])
			await _pindah_banyak(pasangan, ev.per)
		"galat":
			await _goyang(ev.wadah)
		"jawab":
			for id in wadah:
				wadah[id].sorot = Color(1, 0.85, 0.3, 0.3)
				wadah[id].queue_redraw()
			await get_tree().create_timer(0.35).timeout
		_:
			await get_tree().create_timer(0.25).timeout


func _jeda(n: int) -> float:
	return clampf(1.2 / maxf(1.0, n), 0.04, 0.14)


func _token_baru(pusat: Vector2, s: float) -> TokenTerbang:
	var t := TokenTerbang.new()
	t.objek = objek
	t.size = Vector2(s, s)
	t.pivot_offset = t.size / 2.0
	t.position = pusat - t.size / 2.0
	add_child(t)
	return t


func _tiba(w: Wadah, t: TokenTerbang) -> void:
	w.cadang -= 1
	w.jumlah += 1
	w.queue_redraw()
	t.queue_free()
	_denyut(w)


func _denyut(w: Wadah) -> void:
	var tw := w.create_tween()
	tw.tween_property(w, "scale", Vector2(1.03, 0.97), 0.06)
	tw.tween_property(w, "scale", Vector2.ONE, 0.08)


func _tunggu(tw: Tween) -> void:
	if tw != null and tw.is_valid() and tw.is_running():
		await tw.finished


func _tambah(id: String, n: int) -> void:
	var w: Wadah = wadah[id]
	var tw: Tween = null
	for i in n:
		var idx := w.jumlah + w.cadang
		w.cadang += 1
		var ke := w.position + w.pos_token(idx)
		var t := _token_baru(ke - Vector2(0, 100), w.ukuran_token())
		t.scale = Vector2.ZERO
		tw = create_tween().set_parallel(true)
		tw.tween_property(t, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(t, "position", ke - t.size / 2.0, 0.35).set_delay(0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.chain().tween_callback(_tiba.bind(w, t))
		await get_tree().create_timer(_jeda(n)).timeout
	await _tunggu(tw)


func _ambil(id: String, n: int) -> void:
	var w: Wadah = wadah[id]
	var tw: Tween = null
	for i in n:
		if w.jumlah <= 0:
			break
		var t := _token_baru(w.position + w.pos_token(w.jumlah - 1), w.ukuran_token())
		w.jumlah -= 1
		w.queue_redraw()
		tw = create_tween().set_parallel(true)
		tw.tween_property(t, "position:y", t.position.y - 120, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(t, "modulate:a", 0.0, 0.5)
		tw.tween_property(t, "scale", Vector2(0.4, 0.4), 0.5)
		tw.chain().tween_callback(t.queue_free)
		await get_tree().create_timer(_jeda(n)).timeout
	await _tunggu(tw)


## pasangan: [[dari, ke], ...]; memindahkan n objek per pasangan secara bergiliran
## (seperti membagikan kartu), sehingga Bagi rata terlihat adil.
func _pindah_banyak(pasangan: Array, n: int) -> void:
	var tw: Tween = null
	var total := n * pasangan.size()
	for i in n:
		for p in pasangan:
			var a: Wadah = wadah[p[0]]
			var b: Wadah = wadah[p[1]]
			if a.jumlah <= 0:
				continue
			var p0 := a.position + a.pos_token(a.jumlah - 1)
			var t := _token_baru(p0, a.ukuran_token())
			a.jumlah -= 1
			a.queue_redraw()
			var idx := b.jumlah + b.cadang
			b.cadang += 1
			var p1 := b.position + b.pos_token(idx)
			tw = create_tween()
			tw.tween_method(_lengkung.bind(t, p0, p1), 0.0, 1.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tw.tween_callback(_tiba.bind(b, t))
			await get_tree().create_timer(_jeda(total)).timeout
	await _tunggu(tw)


func _lengkung(p: float, t: TokenTerbang, p0: Vector2, p1: Vector2) -> void:
	t.position = p0.lerp(p1, p) + Vector2(0, -sin(p * PI) * 90.0) - t.size / 2.0


func _goyang(id: String) -> void:
	if not wadah.has(id):
		return
	var w: Wadah = wadah[id]
	w.sorot = Color(0.88, 0.34, 0.42, 0.45)
	w.queue_redraw()
	var x := w.position.x
	var tw := create_tween()
	for d in [-12.0, 12.0, -8.0, 8.0, 0.0]:
		tw.tween_property(w, "position:x", x + d, 0.06)
	await tw.finished
