class_name Pengecek
extends RefCounted
## Fungsi bantu tanpa state: evaluasi ekspresi, isi template, pecah kalimat,
## mengubah `solusi` menjadi program Interpreter.

static func evaluasi(ekspr: String, vars: Dictionary):
	var e := Expression.new()
	if e.parse(ekspr, PackedStringArray(vars.keys())) != OK:
		push_error("Ekspresi tidak valid: %s (%s)" % [ekspr, e.get_error_text()])
		return null
	var hasil = e.execute(vars.values(), null, false)
	if e.has_execute_failed():
		push_error("Ekspresi gagal: %s" % ekspr)
		return null
	return hasil


static func isi_template(teks: String, nilai: Dictionary, tebal: bool) -> String:
	for k in nilai:
		teks = teks.replace("{%s}" % k, ("[b]%s[/b]" if tebal else "%s") % str(nilai[k]))
	return teks


## Memecah teks menjadi kalimat (akhir . ? ! diikuti spasi). Tanda baca ikut.
static func pecah_kalimat(teks: String) -> Array[String]:
	var hasil: Array[String] = []
	var awal := 0
	var i := 0
	while i < teks.length():
		var c := teks[i]
		if c in [".", "?", "!"] and (i + 1 >= teks.length() or teks[i + 1] == " "):
			hasil.append(teks.substr(awal, i - awal + 1).strip_edges())
			awal = i + 1
		i += 1
	var sisa := teks.substr(awal).strip_edges()
	if sisa != "":
		hasil.append(sisa)
	return hasil


## Nilai di `solusi`: id wadah dibiarkan, angka/ekspresi dihitung jadi int.
static func nilai_solusi(v, nilai: Dictionary, ids: Array):
	if v is String and not (v in ids):
		return int(evaluasi(v, nilai))
	return v


static func solusi_ke_program(solusi: Array, nilai: Dictionary, ids: Array) -> Array:
	var program := []
	for d in solusi:
		var b := {}
		for k in d:
			if k == "isi":
				b[k] = solusi_ke_program(d[k], nilai, ids)
			elif k == "tipe":
				b[k] = d[k]
			else:
				b[k] = nilai_solusi(d[k], nilai, ids)
		program.append(b)
	return program


static func teks_blok(d: Dictionary, objek: String, nama: Dictionary, nilai: Dictionary, ids: Array) -> String:
	var v := func(k): return nilai_solusi(d[k], nilai, ids)
	match d.tipe:
		"tambah":
			return "Tambah %d %s ke %s" % [v.call("jumlah"), objek, nama[d.wadah]]
		"ambil":
			return "Ambil %d dari %s" % [v.call("jumlah"), nama[d.wadah]]
		"pindahkan":
			return "Pindahkan %d dari %s ke %s" % [v.call("jumlah"), nama[d.dari], nama[d.ke]]
		"bagi_rata":
			return "Bagi rata %s ke %d wadah" % [nama[d.dari], v.call("n")]
		"ulangi":
			var dalam: Array = d.isi.map(func(c): return teks_blok(c, objek, nama, nilai, ids))
			return "Ulangi %d kali [%s]" % [v.call("n"), ", ".join(dalam)]
	return "Jawab"


## Semua kombinasi parameter yang memenuhi `syarat`, lengkap dengan turunan.
static func semua_kombinasi(soal: SoalData) -> Array:
	var kunci: Array = soal.parameter.keys()
	var hasil := []
	_kombinasi(soal, kunci, 0, {}, hasil)
	return hasil


static func _kombinasi(soal: SoalData, kunci: Array, i: int, kini: Dictionary, hasil: Array) -> void:
	if i == kunci.size():
		if evaluasi(soal.syarat, kini) == true:
			var n := kini.duplicate()
			for k in soal.turunan:
				n[k] = evaluasi(soal.turunan[k], n)
			hasil.append(n)
		return
	var r: Array = soal.parameter[kunci[i]]
	for x in range(int(r[0]), int(r[1]) + 1):
		kini[kunci[i]] = x
		_kombinasi(soal, kunci, i + 1, kini, hasil)
	kini.erase(kunci[i])
