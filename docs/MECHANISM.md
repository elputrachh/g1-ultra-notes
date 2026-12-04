# Mekanisme — catatan konsep

Bukan panduan. Ini penjelasan mengapa rantainya bekerja, supaya orang yang membaca
tidak menyimpulkan hal yang salah dari tangkapan layar.

---

## 1. Apa yang diganti

Langganan Google One di Play terdiri dari **item**, bukan satu produk tunggal.
Sebuah langganan bisa memuat beberapa item sekaligus: item utama yang menentukan
tier, ditambah item tambahan.

Play Billing punya operasi **item-level replacement**: satu item di dalam langganan
diganti item lain, langganan tetap hidup, item lain tidak tersentuh.

Yang tidak bisa: mengganti **item utama**. Item utama yang menentukan tier, jadi
operasi ini hanya berlaku untuk item tambahan.

---

## 2. Kenapa tagihannya nol

Operasi penggantian punya mode perhitungan biaya. Mode yang dipakai di sini:
**ganti sekarang, jangan hitung prorasi, mulai tagih pada siklus berikutnya.**

Artinya Play tidak menghitung selisih harga antara item lama dan item baru di hari
transaksi. Item baru langsung aktif, tagihan pertama jatuh pada tanggal perpanjangan
berikutnya.

Itu sebabnya total biaya satu run sama dengan harga item termurah di tahap pertama,
bukan harga Ultra.

---

## 3. Kenapa harus dua item dulu

Titik ganti harus berupa item yang **benar-benar ada** di langganan saat operasi
dijalankan. Item yang belum pernah dibeli tidak bisa dijadikan titik ganti.

Karena itu tahap pertama membeli dua item dalam satu transaksi: satu item
penyimpanan, satu item tambahan. Item tambahan itulah yang nanti diganti.

Kalau tahap pertama hanya membeli satu item, tidak ada yang bisa diganti, dan
operasi berikutnya gagal sebelum billing dipanggil.

---

## 4. Kenapa item penyimpanan harus dilepas

Setelah penggantian, langganan memuat dua item: penyimpanan dan Ultra. Play sudah
menulis "Ultra", tapi pembaca tier di sisi layanan belum.

Pembaca tier melihat **komposisi** item, bukan nama item terbesar. Selama masih ada
item penyimpanan kecil di dalam set, komposisinya dibaca sebagai paket dasar
ditambah tambahan — dan layanan AI memperlakukan akun itu sebagai free tier.

Melepas item penyimpanan mengubah komposisi menjadi satu item saja, dan barulah
tier resolve ke Ultra.

Pelepasan item di Play tidak seketika: item dicabut pada **akhir siklus berjalan**.
Karena itu basis data langganan di perangkat masih memuat item lama sampai tanggal
perpanjangan, walaupun app sudah menampilkan tier yang benar.

---

## 5. Kenapa app dan Play bisa berbeda

App Google One membaca cache lokal. Play membaca server. Selama siklus berjalan,
keduanya bisa menampilkan hal berbeda tanpa ada yang salah:

- Play: Ultra aktif, tagihan berikutnya tanggal sekian.
- App: masih `Lite (30 GB)` dengan tombol `Upgrade`.

Yang menentukan adalah server. Cache app selesai sendiri setelah siklus berganti
atau setelah akun login ulang.

---

## 6. Kenapa negara harus empat lapis

Play menentukan katalog dan kelayakan pembayaran dari negara akun. Negara akun
sendiri tidak satu nilai — ia dirangkai dari beberapa sumber:

| Sumber | Peran |
|---|---|
| Operator SIM | memberi kode negara ke framework |
| Negara perangkat (GMS) | dipakai Play untuk klasifikasi perangkat |
| Negara akun Play | nilai yang tersimpan per akun |
| Profil pembayaran | divalidasi saat checkout |

Kalau salah satu berbeda, checkout ditolak dengan `BILLING_UNAVAILABLE` sebelum
layar pembayaran terbuka.

Bagian yang tidak intuitif: **nilai negara akun ditulis saat akun ditambahkan ke
perangkat.** Memasang akun di perangkat yang negaranya belum benar akan mengunci
nilai itu. Mengubah properti perangkat setelahnya tidak menulis ulang nilai akun —
akun harus dilepas dan dipasang ulang.

---

## 7. Yang tidak dijelaskan di sini

Tidak ada nama paket, urutan perintah, potongan kode, atau nilai parameter. Itu
bukan karena disembunyikan untuk dijual — tapi karena repo ini catatan hasil, dan
resep yang bisa dijalankan siapa saja bukan bagian dari catatan.

Yang bisa diverifikasi publik: biaya, tanggal, dan tampilan akhir di tiga tempat.
Itu ada di [`EVIDENCE.md`](EVIDENCE.md).
