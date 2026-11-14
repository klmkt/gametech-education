class_name ProtoInterpreter
extends RefCounted
## Menjalankan susunan blok terhadap isi panggung dan menghasilkan daftar peristiwa
## yang nanti diputar Panggung sebagai animasi. Batas 200 langkah per eksekusi.

const BATAS_LANGKAH := 200


## program: Array of Dictionary {tipe, jumlah, wadah, dari, ke, n, isi, ref}
## nama: id wadah -> nama tampilan (untuk pesan galat)
static func jalankan(program: Array, isi_awal: Dictionary, urutan_wadah: Array, nama: Dictionary = {}) -> Dictionary:
	var isi := isi_awal.duplicate()
	for id in urutan_wadah:
		isi[id] = int(isi.get(id, 0))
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
				isi[blok.wadah] += blok.jumlah
				peristiwa.append({"op": "tambah", "wadah": blok.wadah, "jumlah": blok.jumlah, "ref": ref})
			"ambil":
				if isi[blok.wadah] < blok.jumlah:
					_galat(ctx, peristiwa, ref, blok.wadah, "%s hanya berisi %d, jadi tidak bisa diambil %d." % [nama.get(blok.wadah, blok.wadah), isi[blok.wadah], blok.jumlah])
					return
				isi[blok.wadah] -= blok.jumlah
				peristiwa.append({"op": "ambil", "wadah": blok.wadah, "jumlah": blok.jumlah, "ref": ref})
			"pindahkan":
				if isi[blok.dari] < blok.jumlah:
					_galat(ctx, peristiwa, ref, blok.dari, "%s hanya berisi %d, jadi tidak bisa dipindahkan %d." % [nama.get(blok.dari, blok.dari), isi[blok.dari], blok.jumlah])
					return
				isi[blok.dari] -= blok.jumlah
				isi[blok.ke] += blok.jumlah
				peristiwa.append({"op": "pindah", "dari": blok.dari, "ke": blok.ke, "jumlah": blok.jumlah, "ref": ref})
			"bagi_rata":
				var tujuan: Array = urutan.filter(func(w): return w != blok.dari).slice(0, blok.n)
				if tujuan.is_empty():
					continue
				var per: int = isi[blok.dari] / tujuan.size()
				for w in tujuan:
					isi[blok.dari] -= per
					isi[w] += per
				peristiwa.append({"op": "bagi", "dari": blok.dari, "tujuan": tujuan, "per": per, "ref": ref})
			"ulangi":
				peristiwa.append({"op": "sorot", "ref": ref})
				for i in int(blok.n):
					_jalankan_daftar(blok.get("isi", []), isi, urutan, nama, peristiwa, ctx)
					if ctx.selesai or ctx.galat != "":
						return
			"jawab":
				peristiwa.append({"op": "jawab", "ref": ref})
				ctx.selesai = true


static func _galat(ctx: Dictionary, peristiwa: Array, ref, wadah: String, pesan: String) -> void:
	ctx.galat = pesan
	peristiwa.append({"op": "galat", "wadah": wadah, "ref": ref})
