class_name Interpreter
extends RefCounted
## Menjalankan susunan blok terhadap isi panggung dan menghasilkan daftar peristiwa
## yang diputar Panggung sebagai animasi. Tidak menyentuh node apa pun, jadi bisa
## diuji tanpa UI. Batas 200 langkah per eksekusi.
##
## Blok (Dictionary):
##   {"tipe": "tambah", "jumlah": int, "wadah": id}
##   {"tipe": "ambil", "jumlah": int, "wadah": id}
##   {"tipe": "pindahkan", "jumlah": int, "dari": id, "ke": id}
##   {"tipe": "bagi_rata", "dari": id, "n": int}    -> ke n wadah pertama selain asal
##   {"tipe": "ulangi", "n": int, "isi": [blok...]}
##   {"tipe": "jawab"}
## Kunci "ref" (opsional) diteruskan ke peristiwa, dipakai UI untuk menyorot blok.

const BATAS_LANGKAH := 200


## Mengembalikan {isi, peristiwa, dijawab, galat}.
static func jalankan(program: Array, isi_awal: Dictionary, urutan_wadah: Array, nama: Dictionary = {}) -> Dictionary:
	var isi := {}
	for id in urutan_wadah:
		isi[id] = int(isi_awal.get(id, 0))
	var peristiwa: Array = []
	var ctx := {"langkah": 0, "selesai": false, "galat": ""}
	_jalankan_daftar(program, isi, urutan_wadah, nama, peristiwa, ctx)
	return {"isi": isi, "peristiwa": peristiwa, "dijawab": ctx.selesai, "galat": ctx.galat}


static func _jalankan_daftar(daftar: Array, isi: Dictionary, urutan: Array, nama: Dictionary, peristiwa: Array, ctx: Dictionary) -> void:
	for blok in daftar:
		if ctx.selesai or ctx.galat != "":
			return
		ctx.langkah += 1
		if ctx.langkah > BATAS_LANGKAH:
			ctx.galat = "Programnya terlalu panjang (lebih dari %d langkah)." % BATAS_LANGKAH
			return
		var ref = blok.get("ref")
		match blok.tipe:
			"tambah":
				isi[blok.wadah] += int(blok.jumlah)
				peristiwa.append({"op": "tambah", "tipe": "tambah", "wadah": blok.wadah, "jumlah": int(blok.jumlah), "ref": ref})
			"ambil":
				if isi[blok.wadah] < int(blok.jumlah):
					_galat(ctx, peristiwa, ref, blok.wadah, "%s hanya berisi %d, jadi tidak bisa diambil %d." % [nama.get(blok.wadah, blok.wadah), isi[blok.wadah], blok.jumlah])
					return
				isi[blok.wadah] -= int(blok.jumlah)
				peristiwa.append({"op": "ambil", "tipe": "ambil", "wadah": blok.wadah, "jumlah": int(blok.jumlah), "ref": ref})
			"pindahkan":
				if blok.dari == blok.ke:
					_galat(ctx, peristiwa, ref, blok.dari, "Wadah asal dan tujuan sama-sama %s. Pilih wadah tujuan yang lain." % nama.get(blok.dari, blok.dari))
					return
				if isi[blok.dari] < int(blok.jumlah):
					_galat(ctx, peristiwa, ref, blok.dari, "%s hanya berisi %d, jadi tidak bisa dipindahkan %d." % [nama.get(blok.dari, blok.dari), isi[blok.dari], blok.jumlah])
					return
				isi[blok.dari] -= int(blok.jumlah)
				isi[blok.ke] += int(blok.jumlah)
				peristiwa.append({"op": "pindah", "tipe": "pindahkan", "dari": blok.dari, "ke": blok.ke, "jumlah": int(blok.jumlah), "ref": ref})
			"bagi_rata":
				var tujuan: Array = urutan.filter(func(w): return w != blok.dari).slice(0, int(blok.n))
				if tujuan.is_empty():
					continue
				var per: int = isi[blok.dari] / tujuan.size()
				var sisa: int = isi[blok.dari] - per * tujuan.size()
				for w in tujuan:
					isi[blok.dari] -= per
					isi[w] += per
				peristiwa.append({"op": "bagi", "tipe": "bagi_rata", "dari": blok.dari, "tujuan": tujuan, "per": per, "sisa": sisa, "ref": ref})
			"ulangi":
				peristiwa.append({"op": "sorot", "tipe": "ulangi", "ref": ref})
				for i in int(blok.n):
					_jalankan_daftar(blok.get("isi", []), isi, urutan, nama, peristiwa, ctx)
					if ctx.selesai or ctx.galat != "":
						return
			"jawab":
				peristiwa.append({"op": "jawab", "tipe": "jawab", "ref": ref})
				ctx.selesai = true


static func _galat(ctx: Dictionary, peristiwa: Array, ref, wadah: String, pesan: String) -> void:
	ctx.galat = pesan
	peristiwa.append({"op": "galat", "tipe": "galat", "wadah": wadah, "ref": ref})
