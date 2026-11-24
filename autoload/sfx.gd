extends Node
## Autoload Sfx: 6 efek suara (pasang, jalankan, benar, salah, bintang, klik).
## Jika ada file assets/audio/sfx/<nama>.ogg atau .wav, file itu dipakai.
## Jika belum ada, suara pengganti dibuat dari kode (nada sederhana).

const NAMA := ["pasang", "jalankan", "benar", "salah", "bintang", "klik"]
const LAJU := 22050

var _suara: Dictionary = {}
var _pemutar: Array[AudioStreamPlayer] = []
var _giliran := 0
var aktif := true


func _ready() -> void:
	for i in 4:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pemutar.append(p)
	for n in NAMA:
		_suara[n] = _muat_atau_buat(n)


func putar(nama: String) -> void:
	if not aktif or not _suara.has(nama):
		return
	var p := _pemutar[_giliran]
	_giliran = (_giliran + 1) % _pemutar.size()
	p.stream = _suara[nama]
	p.play()


func _muat_atau_buat(n: String) -> AudioStream:
	for ext in ["ogg", "wav"]:
		var path := "res://assets/audio/sfx/%s.%s" % [n, ext]
		if ResourceLoader.exists(path):
			return load(path)
	match n:
		"pasang":
			return _nada([[660.0, 0.05], [880.0, 0.06]], 0.35)
		"jalankan":
			return _nada([[523.0, 0.07], [659.0, 0.07], [784.0, 0.1]], 0.35)
		"benar":
			return _nada([[523.0, 0.09], [659.0, 0.09], [784.0, 0.09], [1047.0, 0.22]], 0.4)
		"salah":
			return _nada([[330.0, 0.14], [247.0, 0.24]], 0.4, true)
		"bintang":
			return _nada([[1319.0, 0.06], [1568.0, 0.06], [2093.0, 0.16]], 0.3)
	return _nada([[1000.0, 0.03]], 0.25)


## daftar: [[frekuensi, detik], ...] diputar berurutan; segitiga = suara lebih lembut.
func _nada(daftar: Array, volume: float, segitiga := false) -> AudioStreamWAV:
	var data := PackedByteArray()
	for d in daftar:
		var f: float = d[0]
		var n := int(LAJU * float(d[1]))
		for i in n:
			var t := float(i) / LAJU
			var fase := fmod(t * f, 1.0)
			var g: float
			if segitiga:
				g = 4.0 * absf(fase - 0.5) - 1.0
			else:
				g = sin(TAU * fase) * 0.8 + sin(TAU * fase * 2.0) * 0.2
			var amplop := minf(1.0, i / 120.0) * (1.0 - float(i) / n)
			var s := int(clampf(g * amplop * volume, -1.0, 1.0) * 32767.0)
			data.append(s & 0xFF)
			data.append((s >> 8) & 0xFF)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = LAJU
	w.stereo = false
	w.data = data
	return w
