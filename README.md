# Google AI Ultra di akun Indonesia — catatan lapangan

Bagaimana langganan **Google AI Ultra (30 TB)** bisa aktif di akun Google Indonesia
lewat Play Billing item-level replacement, dan kenapa jalur ini gagal kalau negara
akun belum sinkron.

Repo ini adalah **catatan hasil**, bukan alat. Tidak ada skrip, tidak ada perintah,
tidak ada panduan langkah-demi-langkah. Yang dibagikan: apa yang terbukti, berapa
biayanya, dan prinsip teknis di baliknya.

---

## Hasil

Satu run penuh di MuMu Player 12 (Android 12, x86_64, root), akun Indonesia,
4 Desember 2026.

| Tahap | Item di langganan setelah tahap selesai | Dibayar saat itu |
|---|---|---|
| 1 | 30 GB + Gmail Professional add-on | **Rp 46.500 + pajak** |
| 2 | 30 GB + Google AI Ultra | **Rp 0** |
| 3 | Google AI Ultra saja | **Rp 0** |
| Tagihan berikutnya | Ultra | Rp 3.399.000 pada 4 Jan 2027 |

Total uang keluar sampai Ultra aktif: **Rp 46.500 + pajak**. Tagihan penuh baru jatuh
pada siklus berikutnya.

Kondisi akhir terbaca sama di tiga tempat:

```
Google One app
  Paket saat ini: Google AI Ultra

Play — Kelola langganan
  Google AI Ultra (30 TB)
  Pembayaran berikutnya: Rp 3.399.000 pada 4 Jan 2027

Play — basis data langganan
  doc_id        : subs:...:g1.ai.pro
  purchaseState : 0
```

Rantai buktinya ada di [`docs/EVIDENCE.md`](docs/EVIDENCE.md).

| | | |
|---|---|---|
| ![Kasir tahap 2](docs/img/01-cashier-stage2.jpg) | ![Kasir tahap 3](docs/img/02-cashier-stage3.jpg) | ![Google One](docs/img/05-google-one-app.jpg) |
| tahap 2 — add-on diganti Ultra, Rp 0 | tahap 3 — 30 GB dilepas, Rp 0 | tier resolve jadi Ultra |

---

## Kenapa bisa

Play Billing 9.1.0 punya API yang jarang dipakai: **item-level replacement**. Sebuah
item di dalam langganan bisa diganti item lain tanpa membubarkan langganannya.

Yang membuat biayanya nol adalah mode penggantiannya: **ganti sekarang, jangan hitung
selisih, tagih mulai siklus berikutnya.** Play tidak menagih prorasi di hari transaksi.

Bentuknya tiga langkah, dan urutannya tidak bisa ditukar:

1. **Bangun langganan dengan dua item.** Satu item penyimpanan, satu item add-on.
   Dua item dalam satu langganan adalah syarat mutlak — item yang tidak pernah ada
   di langganan tidak bisa dijadikan titik ganti.
2. **Ganti add-on dengan Ultra, penyimpanan dibiarkan.** Ultra masuk tanpa tagihan
   hari itu. Ini yang membuat total biaya tetap seharga add-on.
3. **Lepas item penyimpanan.** Play mencabutnya pada akhir siklus berjalan, bukan
   seketika. Setelah itu barulah paket resolve menjadi Ultra murni.

**Tahap 3 bukan kosmetik.** Tanpa itu, app Google One membaca paketnya sebagai
`Lite + add-on`, dan layanan AI (Gemini, Antigravity) tetap menganggap akun itu free
tier — walaupun Play sudah menulis "Ultra". Ini yang membuat banyak orang mengira
jalurnya gagal padahal langganannya sudah terbentuk.

---

## Gerbang sebenarnya: negara

Parameter billing-nya mudah. Yang menghabiskan waktu justru ini:

> Setiap checkout ditolak dengan `BILLING_UNAVAILABLE`, dan Play meminta setelan
> negara akun disesuaikan dengan negara tempat tinggal.

Penyebabnya: **empat lapis negara harus sepakat**, dan satu saja berbeda — checkout
ditolak.

| Lapis | Nilai target |
|---|---|
| SIM / operator | `id`, MCC-MNC `51010` |
| Negara perangkat (GMS) | `id` |
| Negara akun Play | `ID` |
| Profil pembayaran + IP keluar | Indonesia |

Kunci yang tidak intuitif: **Play menulis cache negara akun pada saat akun ditambahkan
ke perangkat.** Kalau akun dipasang selagi perangkat masih di negara lain, cache-nya
terkunci di sana, dan mengubah properti belakangan tidak memperbaikinya. Akun harus
dilepas dan dipasang ulang setelah keempat lapis beres.

---

## Tabel `responseCode`

| Kode | Nama | Arti di lapangan |
|---|---|---|
| 0 | `OK` | langganan jadi |
| 1 | `USER_CANCELED` | kasir ditutup |
| 2 | `SERVICE_UNAVAILABLE` | jaringan / Play sedang rewel |
| 3 | `BILLING_UNAVAILABLE` | **negara akun tidak cocok** |
| 4 | `ITEM_UNAVAILABLE` | item tidak dijual di negara akun |
| 5 | `DEVELOPER_ERROR` | parameter penggantian tidak valid |
| 6 | `ERROR` | langganan menolak perubahan paket |

Kalau tahap 2 atau 3 balik dengan dialog *"Kami tidak dapat mengubah paket langganan
Anda"*, itu bukan `responseCode` — UI Play menolak lebih awal. Dua penyebab yang
terbukti: titik ganti menunjuk item yang tidak ada di langganan, atau menunjuk item
utama (item utama menentukan tier dan tidak bisa diganti).

---

## Biaya dan pembatalan

- Ultra aktif sejak hari transaksi, tagihan pertama jatuh pada tanggal siklus berikutnya.
- Kalau tidak ingin lanjut, batalkan **sebelum** tanggal itu. Ultra tetap terpakai
  sampai akhir periode, tidak ada tagihan baru.
- Pembatalan: Play → Langganan → Google One → Batalkan langganan.

---

## Yang tidak ada di repo ini

- Skrip, alat, dan panduan langkah-demi-langkah. Repo ini catatan, bukan resep.
- `module_910.apk` dan `FRIDA_JS` — keduanya milik
  [`RX-003/g1-multiline-research`](https://github.com/RX-003/g1-multiline-research).
- Tangkapan kasir tahap 1 — layar itu memuat nomor kartu dan nama pemegang kartu.
- Order ID, token, dan email akun.

---

## Kalau tidak mau repot

Repo ini catatan, bukan layanan. Tapi kalau kamu butuh hasilnya tanpa menjalani
prosesnya:

| | |
|---|---|
| **Akses undangan** | akun Google kamu sendiri, diundang ke keluarga Google One. Password tidak dipegang. Aktif 23–30 hari. |
| **Akun siap pakai** | email + password diserahkan, langsung login. Aktif 23–30 hari. |
| **Joki** | dikerjakan dari nol setelah order, akun diserahkan siap pakai. 30 hari penuh. |

Garansi 1x24 jam sejak akses diterima. Slot terbatas 5 anggota per akun.

Kontak: [WhatsApp](https://wa.me/6285904446460) · format pesan `PAKET / EMAIL`.

---

## Lisensi dan kredit

Teks dan dokumentasi: MIT (lihat [`LICENSE`](LICENSE)).

Mekanisme item-level replacement berasal dari
[`RX-003/g1-multiline-research`](https://github.com/RX-003/g1-multiline-research).
Kontribusi repo ini: penyelarasan empat lapis negara Indonesia dan verifikasi hasil.
