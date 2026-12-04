# Bukti

Tangkapan layar dari satu run berurutan di MuMu Player 12, akun Google Indonesia,
4 Desember 2026.

Nama akun, avatar, empat digit terakhir metode bayar, dan order ID sudah disensor.
Skrip sensor ada di [`../tools/sensor.ps1`](../tools/sensor.ps1).

---

## 1. Kasir tahap 2 — item tambahan diganti Ultra, tagihan hari ini nol

![Kasir tahap 2](img/01-cashier-stage2.jpg)

```
30 GB + Google AI Ultra (30 TB)
Tagihan mendatang
  Dimulai pada 4 Jan 2027        Rp 3.413.500/bulan + pajak
    30 GB                        Rp 14.500
    Google AI Ultra (30 TB)      Rp 3.399.000
Berlangganan di Play
  • Anda menghapus Gmail Professional Add On dari langganan Anda
```

Tiga hal yang dibuktikan gambar ini:

- Set item-nya **dua** — penyimpanan tetap, Ultra masuk menggantikan add-on.
- Tidak ada baris tagihan hari ini. Play menghitung ulang mulai siklus berikutnya.
- Baris "menghapus Gmail Professional Add On" adalah konfirmasi bahwa titik ganti
  yang dipakai memang item add-on, bukan item utama.

---

## 2. Kasir tahap 3 — penyimpanan dilepas, Ultra jadi item tunggal

![Kasir tahap 3](img/02-cashier-stage3.jpg)

```
Google AI Ultra (30 TB)
  Dimulai pada 4 Jan 2027        Rp 3.399.000/bulan + pajak
  • Tagihan pertama akan dilakukan pada 4 Jan 2027
  • Anda menghapus 30 GB dari langganan Anda
```

Perhatikan latar belakangnya: app Google One masih menampilkan `Lite (30 GB)` dan
tombol `Upgrade` walaupun kasir Play sudah menulis Ultra. App membaca cache, Play
membaca server. Ini yang bikin banyak orang mengira jalurnya gagal.

---

## 3. Play → Langganan

![Play langganan](img/03-play-subscriptions.jpg)

```
Aktif
Google One
Perubahan paket
30 GB + Google AI Ultra (30 TB)
Pembayaran berikutnya: Rp 3.399.000 pada 4 Jan 2027
```

Halaman ini membaca server. Status `Aktif` dengan Ultra tercantum berarti
langganan benar-benar terbentuk di sisi Google, bukan sekadar cache perangkat.

---

## 4. App Google One — tier resolve jadi Ultra

![Google One app](img/05-google-one-app.jpg)

```
Paket saat ini
Google AI Ultra
Menjadi pelanggan sejak 4 Desember 2026
[ Kelola ]        ← sebelumnya tombol ini "Upgrade"
```

Ini bukti penutup bahwa tahap 3 memang perlu. Dengan set item yang masih memuat
penyimpanan, kartu ini menulis `Lite (30 GB)` + `Upgrade`. Setelah penyimpanan
dilepas, barulah berubah jadi `Google AI Ultra` + `Kelola`.

Kotak `Storage` yang menampilkan `Unable to load` adalah cache app untuk angka
kuota, bukan status langganan.

---

## Rangkuman uang

| Tahap | Item setelah selesai | Dibayar saat itu |
|---|---|---|
| 1 | penyimpanan + add-on | **Rp 46.500 + pajak** |
| 2 | penyimpanan + Ultra | Rp 0 |
| 3 | Ultra saja | Rp 0 |

Tagihan penuh pertama: **4 Jan 2027, Rp 3.399.000**. Tidak ada tagihan lain di
antaranya.

---

## Yang sengaja tidak disertakan

- Tangkapan kasir tahap 1 — layar itu memuat nomor kartu dan nama pemegang kartu.
- Order ID, purchase token, dan email akun.
- Berkas basis data langganan yang ditarik dari perangkat.

Bukti tahap 1 tersedia dalam bentuk angka saja:

```
tahap 1 → purchaseState 0, autoRenewing true, dua item dalam satu langganan
```
