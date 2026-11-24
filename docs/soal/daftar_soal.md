# Daftar Soal Wonderland: Blok Ajaib

Dibuat otomatis dari `data/soal/*.tres`. Sumber kebenaran tetap file .tres; ubah lewat Inspector Godot.
Kolom **Kompetensi** masih menunggu Koordinator (kode dari PDF Kerangka Asesmen).

## Level 1 (Hutan Angka)

### M-01-01: Wortel Mimo

> Di keranjang ada {a} wortel. Mimo memetik {b} wortel lagi dan memasukkannya ke keranjang. Berapa wortel di keranjang sekarang?

| Bagian | Isi |
|---|---|
| Angka acak | a 2-6, b 2-5; syarat: `true`; 20 kombinasi valid |
| Wadah | Keranjang |
| Palet | tambah, jawab (maks 4 blok) |
| Cek | `keranjang == a + b` |
| Susunan benar | Tambah {b} ke keranjang  >  Jawab |
| Mimo | Halo, aku Mimo! Jam Teh Raksasa berhenti berdetik. Bantu aku memutarnya lagi dengan memecahkan soal, ya! |
| Petunjuk | Berapa wortel yang dimasukkan Mimo ke keranjang? |
| Penjelasan | Wortel di keranjang bertambah {b}. Jadi {a} + {b} = {hasil} wortel. |

### M-01-02: Apel untuk Tupai

> Ada {a} apel di piring. Tupai Kecil memakan {b} apel. Berapa apel yang tersisa di piring?

| Bagian | Isi |
|---|---|
| Angka acak | a 6-10, b 2-5; syarat: `true`; 20 kombinasi valid |
| Wadah | Piring |
| Palet | tambah, ambil, jawab (maks 4 blok) |
| Cek | `piring == a - b` |
| Susunan benar | Ambil {b} dari piring  >  Jawab |
| Mimo | Kalau apel dimakan, apel di piring bertambah atau berkurang? Pilih blok yang cocok. |
| Petunjuk | Apel yang dimakan keluar dari piring. Blok mana yang mengeluarkan objek? |
| Penjelasan | Apel di piring berkurang {b}. Jadi {a} - {b} = {hasil} apel. |

### M-01-03: Wortel di Keranjang

> Di keranjang ada {a} wortel. Mimo memetik {b} wortel lagi dan memasukkannya ke keranjang. Lalu Mimo memberi {c} wortel kepada Tupai Kecil. Berapa wortel di keranjang sekarang?

| Bagian | Isi |
|---|---|
| Angka acak | a 2-6, b 2-6, c 1-4; syarat: `a + b - c > 0 and b != c`; 84 kombinasi valid |
| Wadah | Keranjang |
| Palet | tambah, ambil, jawab (maks 5 blok) |
| Cek | `keranjang == a + b - c` |
| Susunan benar | Tambah {b} ke keranjang  >  Ambil {c} dari keranjang  >  Jawab |
| Mimo | Soal ini punya dua kejadian. Susun blok sesuai urutan ceritanya. |
| Petunjuk | Ada dua kejadian: wortel bertambah, lalu berkurang. Pakai dua blok. |
| Penjelasan | Wortel bertambah {b}, lalu berkurang {c}. Jadi {a} + {b} - {c} = {hasil} wortel. |

## Level 2 (Hutan Angka)

### M-02-01: Panen Apel

> Di Hutan Angka ada {n} pohon apel. Mimo memetik {k} apel dari setiap pohon dan memasukkan semuanya ke keranjang. Berapa apel di keranjang sekarang?

| Bagian | Isi |
|---|---|
| Angka acak | k 2-6, n 3-5; syarat: `true`; 15 kombinasi valid |
| Wadah | Keranjang |
| Palet | tambah, ulangi, jawab (maks 4 blok) |
| Cek | `keranjang == n * k` |
| Susunan benar | Ulangi {n} kali [Tambah {k} ke keranjang]  >  Jawab |
| Mimo | Blok baru: Ulangi! Taruh blok Tambah di dalam kotak Ulangi, lalu atur berapa kali diulang. |
| Petunjuk | Memetik {k} apel dari {n} pohon berarti menambah {k} apel sebanyak {n} kali. |
| Penjelasan | {n} pohon x {k} apel = {hasil} apel. Perkalian adalah penjumlahan yang diulang. |

### M-02-02: Kue Setiap Hari

> Selama {n} hari, Mimo memanggang {k} kue setiap hari. Semua kue ditaruh di meja. Berapa kue di meja sekarang?

| Bagian | Isi |
|---|---|
| Angka acak | k 2-5, n 3-6; syarat: `true`; 16 kombinasi valid |
| Wadah | Meja |
| Palet | tambah, ulangi, jawab (maks 4 blok) |
| Cek | `meja == n * k` |
| Susunan benar | Ulangi {n} kali [Tambah {k} ke meja]  >  Jawab |
| Mimo | Memanggang setiap hari selama beberapa hari? Itu tugas blok Ulangi. |
| Petunjuk | Berapa hari Mimo memanggang, dan berapa kue setiap harinya? |
| Penjelasan | {n} hari x {k} kue = {hasil} kue. |

### M-02-03: Wortel dari Kelinci Kecil

> Di keranjang sudah ada {a} wortel. Lalu {n} kelinci kecil datang. Setiap kelinci membawa {k} wortel ke keranjang. Berapa wortel di keranjang sekarang?

| Bagian | Isi |
|---|---|
| Angka acak | a 2-5, k 2-5, n 2-4; syarat: `true`; 48 kombinasi valid |
| Wadah | Keranjang |
| Palet | tambah, ambil, ulangi, jawab (maks 5 blok) |
| Cek | `keranjang == a + n * k` |
| Susunan benar | Ulangi {n} kali [Tambah {k} ke keranjang]  >  Jawab |
| Mimo | Ingat, di keranjang sudah ada wortel sejak awal. |
| Petunjuk | Ada {n} kelinci, masing-masing membawa {k} wortel. Wortel awal sudah ada di keranjang. |
| Penjelasan | {n} x {k} = {bawa} wortel dibawa kelinci. {a} + {bawa} = {hasil} wortel. |

## Level 3 (Hutan Angka)

### M-03-01: Cangkir untuk Tamu

> Ada {total} cangkir teh di meja. Mimo membagi rata semua cangkir ke 3 nampan untuk para tamu. Berapa cangkir di setiap nampan?

| Bagian | Isi |
|---|---|
| Angka acak | x 2-6; syarat: `true`; 5 kombinasi valid |
| Wadah | Meja, Nampan 1, Nampan 2, Nampan 3 |
| Palet | tambah, bagi_rata, jawab (maks 4 blok) |
| Cek | `meja == 0 and nampan_1 == x and nampan_2 == x and nampan_3 == x` |
| Susunan benar | Bagi rata meja ke 3 wadah  >  Jawab |
| Mimo | Blok baru: Bagi rata! Blok ini membagi isi satu wadah sama banyak ke wadah lain. |
| Petunjuk | Cangkir dibagi ke berapa nampan? |
| Penjelasan | {total} cangkir dibagi rata ke 3 nampan = {x} cangkir di setiap nampan. |

### M-03-02: Wortel untuk Dua Sahabat

> Mimo memetik {total} wortel dan menaruhnya di meja. Wortel itu dibagi rata ke keranjang Tupai dan keranjang Landak. Berapa wortel di setiap keranjang?

| Bagian | Isi |
|---|---|
| Angka acak | x 3-9; syarat: `true`; 7 kombinasi valid |
| Wadah | Meja, Keranjang Tupai, Keranjang Landak |
| Palet | tambah, ambil, bagi_rata, jawab (maks 4 blok) |
| Cek | `meja == 0 and keranjang_tupai == x and keranjang_landak == x` |
| Susunan benar | Bagi rata meja ke 2 wadah  >  Jawab |
| Mimo | Dua sahabat harus mendapat wortel sama banyak. |
| Petunjuk | Ada berapa keranjang yang menerima wortel? |
| Penjelasan | {total} wortel dibagi rata ke 2 keranjang = {x} wortel di setiap keranjang. |

### M-03-03: Kue untuk Empat Piring

> Di meja ada {a} kue. Mimo memanggang {b} kue lagi dan menaruhnya di meja. Lalu semua kue dibagi rata ke 4 piring. Berapa kue di setiap piring?

| Bagian | Isi |
|---|---|
| Angka acak | a 4-10, b 2-10; syarat: `(a + b) % 4 == 0`; 16 kombinasi valid |
| Wadah | Meja, Piring 1, Piring 2, Piring 3, Piring 4 |
| Palet | tambah, ambil, bagi_rata, ulangi, jawab (maks 5 blok) |
| Cek | `meja == 0 and piring_1 == per and piring_2 == per and piring_3 == per and piring_4 == per` |
| Susunan benar | Tambah {b} ke meja  >  Bagi rata meja ke 4 wadah  >  Jawab |
| Mimo | Kumpulkan dulu semua kue di meja, baru dibagi. |
| Petunjuk | Langkah 1: kue bertambah. Langkah 2: kue dibagi ke 4 piring. |
| Penjelasan | {a} + {b} = {total} kue. {total} dibagi 4 = {per} kue di setiap piring. |

## Level 4 (Hutan Angka)

### M-04-01: Apel Mimo dan Tupai

> Keranjang Mimo berisi {a} apel, sedangkan keranjang Tupai masih kosong. Mimo memberikan {b} apel kepada Tupai. Lalu Tupai memetik {c} apel lagi untuk keranjangnya sendiri. Berapa apel di setiap keranjang sekarang?

| Bagian | Isi |
|---|---|
| Angka acak | a 6-10, b 2-5, c 1-4; syarat: `true`; 80 kombinasi valid |
| Wadah | Keranjang Mimo, Keranjang Tupai |
| Palet | tambah, ambil, pindahkan, bagi_rata, ulangi, jawab (maks 6 blok) |
| Cek | `keranjang_mimo == a - b and keranjang_tupai == b + c` |
| Susunan benar | Pindahkan {b} dari keranjang_mimo ke keranjang_tupai  >  Tambah {c} ke keranjang_tupai  >  Jawab |
| Mimo | Blok baru: Pindahkan! Blok ini memindahkan objek dari satu wadah ke wadah lain. |
| Petunjuk | Apel yang diberikan berpindah dari keranjang Mimo ke keranjang Tupai. |
| Penjelasan | Keranjang Mimo: {a} - {b} = {sisa} apel. Keranjang Tupai: {b} + {c} = {tupai} apel. |

### M-04-02: Cangkir untuk Ratu

> Mimo menata cangkir di meja dalam {n} baris. Setiap baris berisi {k} cangkir. Lalu {p} cangkir dipindahkan ke nampan untuk Ratu. Berapa cangkir di meja dan berapa di nampan sekarang?

| Bagian | Isi |
|---|---|
| Angka acak | k 3-6, n 2-4, p 2-6; syarat: `n * k - p > 0`; 59 kombinasi valid |
| Wadah | Meja, Nampan Ratu |
| Palet | tambah, ambil, pindahkan, bagi_rata, ulangi, jawab (maks 6 blok) |
| Cek | `meja == n * k - p and nampan == p` |
| Susunan benar | Ulangi {n} kali [Tambah {k} ke meja]  >  Pindahkan {p} dari meja ke nampan  >  Jawab |
| Mimo | Susun cangkir baris demi baris dengan Ulangi, lalu pindahkan sebagian ke nampan. |
| Petunjuk | {n} baris berisi {k} cangkir: pakai Ulangi. Lalu pindahkan {p} cangkir ke nampan. |
| Penjelasan | {n} x {k} = {total} cangkir. {p} dipindahkan, jadi meja berisi {total} - {p} = {sisa} cangkir dan nampan berisi {p} cangkir. |

### M-04-03: Kue Pesta Teh

> Mimo memanggang {nampan} nampan kue. Setiap nampan berisi {per_nampan} kue. Sebanyak {dimakan} kue dimakan tamu pesta teh. Sisa kue dibagi rata ke dalam 3 keranjang. Berapa kue di setiap keranjang?

| Bagian | Isi |
|---|---|
| Angka acak | dimakan 2-9, nampan 3-5, per_nampan 4-8; syarat: `(nampan * per_nampan - dimakan) % 3 == 0 and nampan * per_nampan - dimakan > 0`; 41 kombinasi valid |
| Wadah | Meja, Keranjang 1, Keranjang 2, Keranjang 3 |
| Palet | tambah, ambil, pindahkan, bagi_rata, ulangi, jawab (maks 6 blok) |
| Cek | `meja == 0 and keranjang_1 == per and keranjang_2 == per and keranjang_3 == per` |
| Susunan benar | Ulangi {nampan} kali [Tambah {per_nampan} ke meja]  >  Ambil {dimakan} dari meja  >  Bagi rata meja ke 3 wadah  >  Jawab |
| Mimo | Soal ini punya tiga langkah: memanggang, dimakan, lalu dibagi. Kerjakan satu per satu, ya! |
| Petunjuk | Berapa kue di setiap nampan? Mulai dengan Ulangi {nampan} kali. |
| Penjelasan | {nampan} x {per_nampan} = {total} kue. {total} - {dimakan} = {sisa} kue. {sisa} dibagi 3 = {per} kue di setiap keranjang. |

## Level 5 (Taman Kata)

### B-05-01: Urutan Kejadian

Bacaan: *Teko Biru Nenek*. Susun urutan kejadian dalam cerita! Seret kartu ke slot 1 sampai 4.

| Slot | Jawaban | Kalimat bukti |
|---|---|---|
| 1 | Mimo menyuruhku mengambil teko biru. | Mimo menyuruhku mengambil teko biru. |
| 2 | Kakiku tergelincir dan teko jatuh. | Kakiku tergelincir. |
| 3 | Aku mengaku kepada Mimo. | Aku membawa teko itu kepada Mimo. |
| 4 | Kami merekatkan tutup teko bersama. | Kami merekatkan tutup teko dengan lem khusus. |

Pengecoh: Aku menyembunyikan teko di lemari.

Petunjuk: Cari kalimat yang menceritakan setiap kejadian. Kejadian di paragraf awal terjadi lebih dulu.  
Penjelasan: Urutannya: Mimo menyuruh mengambil teko, kaki tergelincir, aku mengaku, lalu tutup teko direkatkan. Kartu 'menyembunyikan teko' salah karena tokoh hanya [i]ingin[/i] menyembunyikan, tidak melakukannya.

### B-05-02: Perasaan Tokoh

Bacaan: *Teko Biru Nenek*. Bagaimana perasaan "aku" berubah? Taruh kartu perasaan di slot yang tepat.

| Slot | Jawaban | Kalimat bukti |
|---|---|---|
| Saat teko jatuh | Takut | Aku takut Mimo marah. |
| Di akhir cerita | Lega | Hatiku terasa ringan. |

Pengecoh: Marah, Bosan

Petunjuk: Cari kata perasaan di paragraf 3 dan di paragraf terakhir.  
Penjelasan: Saat teko jatuh: takut ("Aku takut Mimo marah."). Di akhir cerita: lega ("Hatiku terasa ringan.").

### B-05-03: Amanat Cerita

Bacaan: *Teko Biru Nenek*. Apa amanat cerita ini? Taruh kartu yang tepat di slot Amanat.

| Slot | Jawaban | Kalimat bukti |
|---|---|---|
| Amanat | Berkata jujur meskipun takut dimarahi. | Aku senang telah berkata jujur. |

Pengecoh: Jangan berjalan di lantai yang licin., Teko tua sebaiknya disimpan di lemari.

Petunjuk: Amanat adalah pesan untuk pembaca. Apa yang dipilih tokoh aku walau ia takut?  
Penjelasan: Amanat adalah pesan untuk pembaca. Tokoh aku memilih jujur walau takut, dan hatinya menjadi ringan.

## Level 6 (Taman Kata)

### B-06-01: Yang Dipetik Petani

Bacaan: *Dari Kebun ke Cangkir*. Bagian tanaman apa yang dipetik petani?

| Slot | Jawaban | Kalimat bukti |
|---|---|---|
| Yang dipetik | Pucuk muda dan dua helai daun di bawahnya | Biasanya pucuk dipetik bersama dua helai daun di bawahnya. |

Pengecoh: Semua daun, Batang muda, Akar

Petunjuk: Baca paragraf 2. Apakah petani memetik semua daun?  
Penjelasan: Informasinya tertulis di paragraf 2: pucuk dipetik bersama dua helai daun di bawahnya.

### B-06-02: Ide Pokok

Bacaan: *Dari Kebun ke Cangkir*. Tentukan ide pokok paragraf 1, 2, dan 3!

| Slot | Jawaban | Kalimat bukti |
|---|---|---|
| Paragraf 1 | Tanaman teh tumbuh baik di dataran tinggi. | Tanaman ini tumbuh baik di dataran tinggi. |
| Paragraf 2 | Petani hanya memetik pucuk teh yang muda. | Mereka hanya memetik pucuk yang masih muda. |
| Paragraf 3 | Daun teh diolah di pabrik sebelum diseduh. | Setelah dipetik, daun teh dibawa ke pabrik. |

Pengecoh: Teh adalah minuman hangat yang disukai banyak orang.

Petunjuk: Ide pokok adalah gagasan utama satu paragraf. Kalimat pembuka belum tentu ide pokok.  
Penjelasan: Ide pokok adalah gagasan utama satu paragraf. Kartu 'Teh adalah minuman hangat' hanya kalimat pembuka, bukan ide pokok.

### B-06-03: Bagan Perjalanan Teh

Bacaan: *Dari Kebun ke Cangkir*. Lengkapi bagan perjalanan teh dari kebun ke cangkir!

| Slot | Jawaban | Kalimat bukti |
|---|---|---|
| 1 | Dipetik pucuknya | Petani memetik daun teh dengan teliti. |
| 2 | Dilayukan | Di sana daun dilayukan agar lemas. |
| 3 | Digulung | Kemudian daun digulung dengan mesin. |
| 4 | Dikeringkan | Setelah itu daun dikeringkan sampai renyah. |
| 5 | Diseduh | Di rumah, kita menyeduhnya dengan air panas. |

Pengecoh: -

Petunjuk: Baca paragraf 2 dan 3. Perhatikan kata penanda urutan: Setelah, Kemudian, Setelah itu.  
Penjelasan: Urutannya: dipetik, dilayukan, digulung, dikeringkan, lalu diseduh di rumah.

