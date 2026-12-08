# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi
- Skenario dipilih & alasan:
  
Skenario yang dipilih adalah backup otomatis terjadwal (Scheduled Automatic Backup) menggunakan cron pada lingkungan Linux berbasis Docker Ubuntu 22.04. Skenario ini dipilih karena backup merupakan kebutuhan penting bagi perusahaan untuk menjaga keamanan dan ketersediaan data, khususnya data pesanan FoodGo agar tidak hilang. Selain itu, skenario ini dapat menunjukkan penerapan otomasi pada server Linux melalui cron sebagai penjadwal backup secara otomatis tanpa memerlukan campur tangan pengguna setiap kali proses dijalankan.

Implementasi ini tidak hanya menggunakan proses penyalinan file biasa, tetapi juga menerapkan backup inkremental menggunakan rsync --link-dest agar penggunaan penyimpanan lebih efisien, retensi otomatis untuk membatasi jumlah snapshot yang disimpan, serta flock untuk mencegah proses backup berjalan secara bersamaan. Dengan demikian, skenario ini dipilih karena dapat menggambarkan penerapan otomasi server pada konsep Infrastructure as a Service (IaaS).

## Kendala saat build/run
- Kendala 1 – File lock (flock) tidak terlepas: Pada versi awal script, penggunaan exec 9>lockfile menyebabkan file descriptor lock ikut diwarisi oleh proses cron dan tail. Akibatnya, proses backup berikutnya selalu dilewati karena lock dianggap masih digunakan. Kendala ini diatasi dengan membatasi penggunaan lock pada blok { ... } 9>lockfile, sehingga lock otomatis dilepaskan setelah blok selesai.

- Kendala 2 – Environment variable tidak terbaca oleh cron: Variabel seperti SOURCE_DIR tidak otomatis diwariskan ke proses cron. Solusinya adalah menuliskan variabel environment secara eksplisit ke dalam file konfigurasi /etc/cron.d/backup-job.

- Kendala 3 – Container tidak memiliki init system (systemd): Docker container yang digunakan tidak menjalankan systemd seperti VM Linux pada umumnya. Oleh karena itu, daemon cron dijalankan secara manual melalui script provisioning, sedangkan proses utama container dijaga tetap aktif menggunakan tail -F untuk memantau sekaligus menampilkan log secara langsung.

## Bukti otomasi berjalan
- Ringkasan hasil (detail lengkap di folder bukti/):

Proses implementasi berhasil dijalankan menggunakan Docker dengan base image Ubuntu 22.04. Proses docker build berhasil diselesaikan tanpa error. Setelah container dijalankan, script provisioning otomatis melakukan konfigurasi lingkungan Linux, membuat data contoh pada direktori /data/penting, serta mengaktifkan daemon cron dengan jadwal backup setiap satu menit.

Proses backup awal berhasil dilakukan dengan menghasilkan snapshot yang berisi 2 file dengan ukuran sekitar 12 KB. Selanjutnya, backup berjalan secara otomatis setiap menit tanpa perlu menjalankan perintah secara manual. Mekanisme retensi juga berhasil dibuktikan dengan menghapus snapshot lama ketika jumlah backup melebihi batas penyimpanan sebanyak 5 snapshot. Pemeriksaan direktori /data/backup menunjukkan bahwa hanya 5 snapshot terbaru yang tersimpan. Pengujian juga dilakukan dengan menambahkan file baru ke direktori sumber sebagai simulasi perubahan data yang perlu di-backup.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 08-12-2026 | claude.ai | Bantu mengidentifikasi hasil pengujian dari screenshot Docker build, proses provisioning, log backup, dan direktori snapshot. | AI memberikan arahan mengenai bukti keberhasilan build, aktivasi cron, backup otomatis setiap menit, serta penerapan retensi lima snapshot. | Hasil pengujian disesuaikan dengan screenshot dan log aktual yang diperoleh kelompok, kemudian digunakan sebagai dasar penyusunan ringkasan bukti otomasi. |
