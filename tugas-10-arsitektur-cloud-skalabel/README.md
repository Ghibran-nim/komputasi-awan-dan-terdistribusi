# Tugas 10 (Pekan 10) — Arsitektur Cloud yang Skalabel

**Materi terkait:** Workload Distribution, Resource Pooling, Dynamic/Horizontal/Vertical Scalability, Load Balancing.

## Studi Kasus

Situs web tiket konser "TicketGo" **mogok total** karena tidak mampu menangani lonjakan **1 juta pengguna dalam 1 menit** saat penjualan tiket dibuka (fenomena *thundering herd*). Server tunggal mereka kehabisan koneksi dan CPU 100% dalam hitungan detik.

## Tugas Kelompok

Simulasikan (di laptop, memakai Docker Compose) sebuah arsitektur dengan **Load Balancer** di depan **beberapa instance aplikasi identik**, lalu buktikan dengan load test sederhana bahwa distribusi beban benar-benar terjadi.

### Yang Sudah Disediakan

- `app/app.py` — skeleton server HTTP super sederhana yang mengembalikan ID instance-nya sendiri (supaya kalian bisa melihat request mana ditangani instance mana).
- `nginx/nginx.conf` — skeleton konfigurasi Nginx sebagai Load Balancer, dengan 3 backend (`app1`, `app2`, `app3`).
- `docker-compose.yml` — skeleton yang menjalankan 3 instance `app` + 1 `nginx` sebagai LB.
- `load_test.py` — skeleton script pengirim request konkuren untuk menguji distribusi beban.

### Langkah Kerja

1. Lengkapi `# TODO` di `app/app.py` (kembalikan `INSTANCE_ID` dari environment variable di response).
2. Lengkapi `# TODO` di `nginx/nginx.conf` (buat `upstream` block berisi 3 backend, gunakan di `proxy_pass`).
3. Jalankan:

   ```bash
   docker compose up --build
   ```

4. Lengkapi `load_test.py` untuk mengirim **N request konkuren** (mis. 300 request, 30 thread) ke `http://localhost:8080/`, lalu hitung berapa kali masing-masing instance (`app1`/`app2`/`app3`) menangani request — buktikan beban **terdistribusi**, bukan selalu ke satu instance saja.
5. **Simulasikan scale-up manual**: tambah 1 instance lagi (`app4`) di `docker-compose.yml` + `nginx.conf`, restart, ulangi load test, bandingkan distribusi beban.
6. **Simulasikan Vertical Scaling** untuk perbandingan: jalankan **1 instance saja** tapi beri batas resource lebih besar (`docker run --cpus=2 --memory=1g ...` atau field `deploy.resources` di compose), lakukan load test yang sama, catat latensi/kegagalan dibanding skenario horizontal 3 instance.

## Analisis yang Wajib Ditulis di `README.md`

1. Bukti distribusi beban (angka request per instance) dari load test horizontal.
2. Perbandingan hasil **Horizontal Scaling (3-4 instance kecil)** vs **Vertical Scaling (1 instance besar)** — mana yang lebih tangguh untuk skenario *thundering herd* seperti TicketGo, dan kenapa.
3. Jelaskan **keterbatasan simulasi ini** dibanding *auto-scaling* cloud sungguhan (mis. AWS Auto Scaling Group): di sini kalian menambah instance **manual**, sedangkan cloud asli menambah/mengurangi instance **otomatis berdasarkan metrik** (CPU, jumlah request) tanpa campur tangan manusia. Jelaskan komponen apa yang dibutuhkan agar proses manual kalian bisa jadi otomatis (mis. metric collector + auto-scaler + health check).

## Hasil Eksperimen

### 1. Horizontal Scaling — 3 Instance

Pengujian dilakukan menggunakan 3 instance aplikasi (`app1`, `app2`, dan `app3`) di belakang Nginx sebagai Load Balancer.

Load test menggunakan:

- Total request: **300 request**
- Concurrency: **30**
- Target: `http://localhost:8080/`

Hasil pengujian:

```text
Selesai dalam 1.25 detik

Distribusi beban per instance:
app1: 100 request (33.33%)
app2: 100 request (33.33%)
app3: 100 request (33.33%)

Total sukses: 300/300
Total error: 0
```

Hasil tersebut menunjukkan bahwa Nginx berhasil mendistribusikan request ke ketiga instance secara merata. Tidak terdapat request yang gagal pada pengujian ini.

**Kesimpulan pengujian 3 instance:**  
Load balancing berhasil karena ketiga instance menerima request dengan jumlah yang sama, yaitu masing-masing 100 request.

### 2. Horizontal Scaling — 4 Instance

Selanjutnya dilakukan simulasi **scale-up manual** dengan menambahkan `app4` ke `docker-compose.yml` dan menambahkan `app4:8000` ke konfigurasi `upstream` Nginx.

Load test tetap menggunakan:

- Total request: **300 request**
- Concurrency: **30**
- Target: `http://localhost:8080/`

Hasil pengujian:

```text
Selesai dalam 1.45 detik

Distribusi beban per instance:
app1: 75 request (25.00%)
app2: 75 request (25.00%)
app3: 75 request (25.00%)
app4: 75 request (25.00%)

Total sukses: 300/300
Total error: 0
```

Hasil tersebut menunjukkan bahwa setelah jumlah instance ditambah dari 3 menjadi 4, Nginx kembali mendistribusikan request ke seluruh instance. Setiap instance menerima 75 request atau sekitar 25% dari total request.

**Kesimpulan pengujian 4 instance:**  
Penambahan instance berhasil memperluas resource pool aplikasi dan request dapat didistribusikan ke 4 node yang tersedia.

### 3. Skenario Uji Kegagalan — 1 Instance Dimatikan (`app2` Down)

Untuk menguji ketahanan arsitektur terhadap kegagalan instance, `app2` dimatikan ketika sistem menggunakan 4 instance.

Load test tetap menggunakan:

- Total request: **300 request**
- Concurrency: **30**
- Target: `http://localhost:8080/`

Hasil pengujian:

```text
Selesai dalam 11.44 detik

Distribusi request:
app1: 80 request
app3: 80 request
app4: 80 request
ERROR: 60 request

Total sukses: 240/300
Total error: 60/300
```

Dengan demikian, sebanyak **240 dari 300 request atau 80%** tetap berhasil dilayani oleh instance yang masih aktif.

Sementara itu, **60 request atau 20%** mengalami error karena sebagian request masih diarahkan ke `app2` yang sudah tidak aktif dan Nginx menunggu hingga batas waktu koneksi sebelum request tersebut gagal.

**Analisis:**  
Sistem tidak mengalami *total blackout* ketika satu instance dimatikan. Instance `app1`, `app3`, dan `app4` tetap berjalan dan mampu melayani sebagian besar request. Namun, konfigurasi Nginx pada simulasi ini belum menggunakan mekanisme health check yang secara otomatis mengeluarkan backend yang gagal dari pool. Akibatnya, sebagian request masih dapat diarahkan ke `app2` yang sudah mati.

Hal ini menunjukkan salah satu keterbatasan simulasi dibanding sistem cloud production yang biasanya memiliki health check dan mekanisme otomatis untuk mendeteksi instance yang tidak sehat.

### 4. Vertical Scaling — 1 Instance Besar

Untuk membandingkan Horizontal Scaling dengan Vertical Scaling, dilakukan pengujian menggunakan **1 instance saja** dengan resource yang lebih besar, yaitu:

- CPU: **2 CPU**
- Memory: **1 GB**
- Total request: **300 request**
- Concurrency: **30**

Hasil pengujian:

```text
Selesai dalam 0.78 detik

Distribusi beban per instance:
single_large_app: 300 request (100.0%)

Total sukses: 300/300
Total error: 0
```

Pada skenario ini seluruh request ditangani oleh satu instance karena hanya terdapat satu server aplikasi.

Berdasarkan hasil eksperimen, Vertical Scaling memiliki durasi paling cepat pada workload yang diuji, yaitu **0.78 detik**, dibandingkan Horizontal Scaling 3 instance sebesar **1.25 detik** dan Horizontal Scaling 4 instance sebesar **1.45 detik**.

Namun, hasil ini tidak berarti bahwa Vertical Scaling selalu lebih baik. Pengujian hanya menggunakan 300 request dan dilakukan pada lingkungan laptop. Keunggulan Vertical Scaling pada pengujian ini adalah peningkatan kapasitas satu server, sedangkan Horizontal Scaling memberikan keuntungan berupa distribusi beban dan tidak bergantung pada satu instance saja.

### 5. Perbandingan Hasil Eksperimen

| Skenario | Instance | Request | Sukses | Error | Durasi |
|---|---:|---:|---:|---:|---:|
| Horizontal Scaling | 3 | 300 | 300 | 0 | 1.25 detik |
| Horizontal Scaling | 4 | 300 | 300 | 0 | 1.45 detik |
| Vertical Scaling | 1 besar | 300 | 300 | 0 | 0.78 detik |
| `app2` Down | 3 instance sehat + 1 down | 300 | 240 | 60 | 11.44 detik |

Berdasarkan hasil eksperimen tersebut, Vertical Scaling menghasilkan waktu penyelesaian tercepat untuk 300 request. Namun, Horizontal Scaling memiliki keunggulan arsitektural karena beban dapat dibagi ke beberapa instance dan sistem masih dapat melayani request ketika sebagian instance mengalami kegagalan.

Untuk kasus TicketGo dengan fenomena *thundering herd*, Horizontal Scaling lebih sesuai sebagai dasar arsitektur karena sistem tidak hanya mengandalkan satu server besar. Beberapa instance dapat digunakan secara bersamaan di belakang Load Balancer sehingga kapasitas layanan dapat ditingkatkan dengan menambahkan instance baru.

### Analisis Horizontal Scaling vs Vertical Scaling

Pada **Vertical Scaling**, kapasitas satu server ditingkatkan dengan menambahkan CPU dan memory. Berdasarkan eksperimen, satu instance dengan 2 CPU dan 1 GB RAM mampu menangani 300 request dengan durasi 0.78 detik dan tanpa error.

Namun, pendekatan ini tetap memiliki keterbatasan karena seluruh layanan bergantung pada satu instance. Jika instance tersebut mengalami crash, Out-of-Memory (OOM), kegagalan proses, atau masalah lainnya, seluruh layanan dapat terdampak.

Pada **Horizontal Scaling**, workload dibagi ke beberapa instance. Pada pengujian 3 instance, masing-masing instance menerima 100 request. Setelah scale-up menjadi 4 instance, masing-masing instance menerima 75 request. Hal tersebut membuktikan bahwa workload dapat didistribusikan melalui Load Balancer.

Keuntungan lain Horizontal Scaling terlihat pada skenario `app2` down. Meskipun 60 request mengalami error karena konfigurasi health check belum diterapkan, 240 request tetap berhasil dilayani oleh instance lain. Artinya, kegagalan satu instance tidak langsung menyebabkan seluruh sistem berhenti.

Dengan demikian, untuk skenario *thundering herd* seperti TicketGo, **Horizontal Scaling lebih tangguh dari sisi fault tolerance dan distribusi workload**, sedangkan **Vertical Scaling lebih cepat pada eksperimen 300 request yang dilakukan**.

Pendekatan yang lebih ideal untuk sistem TicketGo adalah menggabungkan beberapa instance secara horizontal, Load Balancer, health check, dan auto-scaling. Vertical Scaling dapat digunakan untuk meningkatkan kapasitas masing-masing instance jika diperlukan.

### Keterbatasan Simulasi dibanding Auto-Scaling Cloud

Simulasi ini masih memiliki beberapa keterbatasan dibandingkan sistem cloud sungguhan seperti AWS Auto Scaling Group.

Pertama, proses scale-up pada tugas ini dilakukan **secara manual**. Untuk menambahkan `app4`, konfigurasi `docker-compose.yml` dan `nginx.conf` harus diubah terlebih dahulu kemudian sistem harus dijalankan kembali.

Pada sistem cloud sebenarnya, penambahan atau pengurangan instance dapat dilakukan secara otomatis berdasarkan metrik tertentu. Contohnya:

- CPU utilization
- jumlah request
- request per second
- latency
- jumlah koneksi aktif
- memory utilization

Agar proses manual pada simulasi ini dapat menjadi otomatis, diperlukan beberapa komponen tambahan:

1. **Metric Collector**  
   Mengumpulkan metrik seperti CPU, memory, jumlah request, latency, dan koneksi.

2. **Auto-Scaler**  
   Mengambil keputusan kapan instance perlu ditambah atau dikurangi berdasarkan threshold atau kebijakan scaling.

3. **Health Check**  
   Memeriksa apakah instance masih sehat dan dapat menerima request. Instance yang gagal dapat dikeluarkan sementara dari pool.

4. **Load Balancer**  
   Mengarahkan request hanya kepada instance yang tersedia dan sehat.

5. **Orchestrator / Container Platform**  
   Menjalankan, menghentikan, dan mengatur instance secara otomatis sesuai keputusan auto-scaler.

Dengan kombinasi komponen tersebut, sistem dapat melakukan scaling secara otomatis tanpa perlu campur tangan manusia.

## Struktur Submission

```text
tugas-10-arsitektur-cloud-skalabel/
├── README.md
├── JURNAL.md
├── docker-compose.yml
├── app/
│   └── app.py
├── nginx/
│   └── nginx.conf
├── load_test.py
└── bukti/          # Output load test (horizontal vs vertical), screenshot docker compose ps
```

## Bukti Eksperimen

Bukti eksperimen disimpan pada folder `bukti/`.

Bukti yang digunakan meliputi:

1. Hasil load test Horizontal Scaling 3 instance.
2. Hasil load test Horizontal Scaling 4 instance.
3. Hasil skenario kegagalan ketika `app2` dimatikan.
4. Hasil load test Vertical Scaling dengan 1 instance besar.
5. Screenshot `docker compose ps` untuk menunjukkan instance yang sedang berjalan.

Salah satu bukti Vertical Scaling menunjukkan hasil:

```text
Selesai dalam 0.78 detik

single_large_app: 300 request (100.0%)

Total sukses: 300/300
Total error: 0
```

## Rubrik Penilaian (Tugas 10)

| Komponen | Bobot | Kriteria |
|---|---|---|
| LB & multi-instance berjalan | 30% | Nginx berhasil mendistribusikan request ke ≥3 instance berbeda |
| Load test & bukti distribusi | 25% | Angka konkret request per instance, bukan klaim tanpa data |
| Analisis Horizontal vs Vertical | 25% | Perbandingan berbasis hasil eksperimen sendiri, bukan teori generik |
| Analisis keterbatasan vs auto-scaling nyata | 10% | Paham perbedaan simulasi manual vs mekanisme otomatis di cloud asli |
| Proses & kontribusi kelompok | 10% | `JURNAL.md`, commit history |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya konsep umum load balancing ke AI; **tidak boleh** meminta AI menuliskan isi `# TODO` di `app/app.py`, `nginx/nginx.conf`, atau `load_test.py`. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- `JURNAL.md` wajib mencatat apa yang terjadi jika satu instance `app` dimatikan saat load test berjalan (jalankan skenario ini dan catat hasilnya, jangan cuma diklaim tanpa data).
