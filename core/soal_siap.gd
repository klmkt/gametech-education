class_name SoalSiap
extends RefCounted
## SoalData yang sudah diberi angka acak dan siap dimainkan. Dibuat oleh SoalDB.siapkan().

var data: SoalData
## nama parameter/turunan -> nilai
var nilai: Dictionary = {}
## Kalimat soal yang sudah diisi angka (tanpa BBCode).
var kalimat: Array[String] = []
## id wadah -> isi awal (int)
var isi_awal: Dictionary = {}
## id wadah -> nama tampilan
var nama_wadah: Dictionary = {}
var id_wadah: Array = []


func _init(p_data: SoalData, p_nilai: Dictionary) -> void:
	data = p_data
	nilai = p_nilai
	if data.mode != "blok":
		return
	for k in Pengecek.pecah_kalimat(data.teks):
		kalimat.append(Pengecek.isi_template(k, nilai, true))
	for w in data.wadah:
		id_wadah.append(w.id)
		nama_wadah[w.id] = w.nama
		var v = data.isi_awal.get(w.id, 0)
		if v is String:
			v = Pengecek.evaluasi(v, nilai)
		isi_awal[w.id] = int(v)


func isi(teks: String) -> String:
	return Pengecek.isi_template(teks, nilai, false)


## Teks soal lengkap; kalimat di `sorot` diberi latar kuning.
func teks_bbcode(sorot: Array = [], aktif: int = -1) -> String:
	var bagian: Array[String] = []
	for i in kalimat.size():
		var k: String = kalimat[i]
		if i == aktif:
			k = "[bgcolor=#2fb5a5][color=#ffffff]%s[/color][/bgcolor]" % k
		elif i in sorot:
			k = "[bgcolor=#f2c14e]%s[/bgcolor]" % k
		bagian.append(k)
	return " ".join(bagian)


func program_solusi() -> Array:
	return Pengecek.solusi_ke_program(data.solusi, nilai, id_wadah)


## Benar bila isi panggung memenuhi ekspresi `cek`.
func cek(isi_akhir: Dictionary) -> bool:
	var vars := nilai.duplicate()
	vars.merge(isi_akhir, true)
	return Pengecek.evaluasi(data.cek, vars) == true


func ringkas_isi(isi_akhir: Dictionary) -> String:
	var bagian := []
	for id in id_wadah:
		bagian.append("%s berisi %d" % [nama_wadah[id], isi_akhir[id]])
	return ", ".join(bagian)


func teks_langkah(d: Dictionary) -> String:
	return Pengecek.teks_blok(d, data.objek, nama_wadah, nilai, id_wadah)
