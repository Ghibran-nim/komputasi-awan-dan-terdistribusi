# Jurnal Proses — Tugas 10

## Hasil Load Test Horizontal (3 instance)

- Distribusi request per instance:
  - `app1`: 100 request (33.33%)
  - `app2`: 100 request (33.33%)
  - `app3`: 100 request (33.33%)
- Total request: 300
- Total sukses: 300/300
- Total error: 0
- Durasi: 1.25 detik

## Hasil Setelah Scale-up (4 instance)

- Distribusi request per instance:
  - `app1`: 75 request (25.00%)
  - `app2`: 75 request (25.00%)
  - `app3`: 75 request (25.00%)
  - `app4`: 75 request (25.00%)
- Total request: 300
- Total sukses: 300/300
- Total error: 0
- Durasi: 1.45 detik

## Hasil Vertical Scaling (1 instance besar)

- Resource instance:
  - CPU: 2 CPU
  - Memory: 1 GB
- Distribusi request:
  - `single_large_app`: 300 request (100.0%)
- Total request: 300
- Total sukses: 300/300
- Total error: 0
- Durasi: 0.78 detik
- Latensi/kegagalan dibanding horizontal:
  - Vertical Scaling menghasilkan durasi lebih cepat pada pengujian ini, yaitu 0.78 detik.
  - Horizontal Scaling 3 instance membutuhkan 1.25 detik.
  - Horizontal Scaling 4 instance membutuhkan 1.45 detik.
  - Ketiga skenario tidak mengalami error pada pengujian normal 300 request.
  - Perbedaan ini merupakan hasil eksperimen pada workload yang digunakan dan tidak dapat langsung dianggap sebagai hasil untuk beban 1 juta pengguna.

## Skenario Uji Kegagalan — `app2` Down

- Total request: 300
- Concurrency: 30
- Durasi: 11.44 detik
- Distribusi request:
  - `app1`: 80 request
  - `app3`: 80 request
  - `app4`: 80 request
  - `ERROR`: 60 request
- Total sukses: 240/300 (80%)
- Total error: 60/300 (20%)

Pada pengujian ini, `app2` dimatikan ketika sistem menggunakan 4 instance. Instance `app1`, `app3`, dan `app4` tetap dapat melayani request. Namun, 60 request mengalami error karena konfigurasi Nginx pada simulasi masih dapat mengarahkan request ke `app2` yang sudah tidak aktif. Hal ini menunjukkan bahwa simulasi belum menggunakan health check otomatis untuk segera mengeluarkan instance yang gagal dari pool.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|01/12/2026|gemini|Membantu mengerjakan tugas arsitektur cloud yang skalabel dan memahami langkah pengujian horizontal/vertical scaling|Memberikan arahan mengenai struktur eksperimen, load balancing, perbandingan horizontal dan vertical scaling, serta cara membaca hasil pengujian|Digunakan sebagai bahan pemahaman dan penyusunan dokumentasi. Hasil load test dijalankan sendiri menggunakan project dan lingkungan Docker|
| ... | ... | ... | ... | ... |
