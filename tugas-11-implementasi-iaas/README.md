# Tugas 11 (Pekan 11) — Implementasi IaaS

**Materi terkait:** Infrastructure as a Service (IaaS).

## Studi Kasus

Sebuah perusahaan butuh **server Linux kustom** untuk menjalankan script otomasi internal (mis. backup rutin, pembersihan log, health check) dengan **biaya minimal**.

## Kenapa Docker, Bukan AWS/Azure Free Tier?

Materi IaaS biasanya diajarkan dengan provisioning VM sungguhan di AWS EC2/Azure Free Tier. Di kelas ini, kita **sengaja mengganti dengan Docker container** sebagai simulasi VM, supaya:
- Tidak ada risiko tidak sengaja kena biaya (VM cloud tetap bisa menagih walau "free tier" jika lupa dimatikan, kena data transfer, dsb).
- Tidak perlu kartu kredit/verifikasi identitas untuk daftar akun cloud.
- Semua bisa dikerjakan offline di laptop, kapan saja, tanpa kuota internet besar.

**Konsekuensi yang harus kalian sadari dan analisis** (bagian penting dari penilaian tugas ini): container Docker **bukan virtualisasi penuh** seperti VM sungguhan — container berbagi kernel dengan host, sedangkan VM (baik on-premise via VirtualBox maupun di cloud) punya kernel sendiri yang terisolasi penuh lewat hypervisor. Ini akan kalian bahas di bagian analisis.

## Tugas Kelompok

1. Buat `Dockerfile` yang mensimulasikan "VM Linux kustom" — mulai dari base image OS penuh (bukan `-slim`/`-alpine`), lalu install tools yang dibutuhkan skrip otomasi kalian (mis. `cron`, `rsync`, `curl`).
2. Tulis `provision.sh` — script Bash otomasi **perusahaan** yang benar-benar berguna, pilih salah satu skenario (atau buat versi kalian sendiri, jelaskan di README):
   - **Backup otomatis**: mem-backup sebuah folder ke folder lain terjadwal (pakai `cron`).
   - **Log rotation & cleanup**: menghapus/mengompres log lebih dari N hari.
   - **Health check**: mengecek periodik apakah sebuah service (mis. port tertentu) masih hidup, dan mencatat ke file log jika mati.
3. `Dockerfile` harus meng-copy `provision.sh` ke dalam image dan menjalankannya sebagai bagian dari startup container (simulasi: begitu "VM" menyala, otomasi langsung aktif — seperti *user data script* di EC2).
4. Buktikan otomasi benar-benar berjalan di dalam container (mis. tunjukkan file backup baru muncul, atau log rotation terjadi, atau health check mendeteksi service mati) — screenshot/log di `bukti/`.

## Cara Menjalankan

```bash
docker build -t foodgo-custom-vm .
docker run --rm -it foodgo-custom-vm
```

## Analisis yang Wajib Ditulis di `README.md`

1. Jelaskan mengapa skenario ini termasuk **IaaS** (bukan PaaS/SaaS) — kaitkan dengan siapa yang bertanggung jawab mengelola apa (OS, runtime, aplikasi) di model IaaS.
2. Jelaskan **perbedaan Docker container vs VM sungguhan** (isolasi kernel, overhead, use case mana yang lebih cocok untuk container vs VM) — dan kapan simulasi Docker ini **tidak cukup** merepresentasikan IaaS asli (mis. jika perusahaan butuh kernel Linux custom atau OS berbeda dari host).
3. Estimasi kasar: jika ini benar-benar di-deploy ke VM cloud (mis. AWS EC2 t2.micro Free Tier), instance seperti apa yang dibutuhkan dan berapa biayanya jika keluar dari batas free tier?

## Struktur Submission

```
tugas-11-implementasi-iaas/
├── README.md      # Analisis IaaS + perbedaan Docker vs VM
├── JURNAL.md
├── Dockerfile
├── provision.sh
└── bukti/          # Bukti otomasi berjalan (log, screenshot)
```

## Rubrik Penilaian (Tugas 11)

| Komponen | Bobot | Kriteria |
|---|---|---|
| `Dockerfile` valid & ter-build | 20% | Image berhasil dibangun dari base OS penuh |
| Script otomasi benar-benar berfungsi | 35% | Bukti nyata (log/screenshot) otomasi berjalan sesuai skenario dipilih |
| Analisis IaaS & keterbatasan simulasi Docker | 30% | Paham perbedaan container vs VM, bukan sekadar definisi |
| Proses & kontribusi kelompok | 15% | `JURNAL.md`, commit history |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya opsi skenario otomasi apa saja yang umum dipakai; **tidak boleh** meminta AI menuliskan isi `provision.sh` atau `Dockerfile` secara lengkap. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- `JURNAL.md` wajib menjelaskan fungsi tiap bagian `provision.sh` yang kalian tulis, termasuk apa yang terjadi jika salah satu baris dihapus (coba sendiri dan catat hasilnya).

# JAWABAN
## 1. Pada skenario ini perusahaan mendapat **server Linux mentah** dan harus mengurus sendiri semua yang ada di atasnya:
memilih distro, meng-install `cron`/`rsync`, menulis script, menjadwalkan, mengatur retensi, memantau log, dan
memperbarui paket. Itu ciri IaaS: penyedia hanya menyediakan infrastruktur (komputasi, penyimpanan, jaringan) dan
pelanggan mengelola dari OS ke atas.

| Lapisan | On-premise | **IaaS (kasus ini)** | PaaS | SaaS |
|---|---|---|---|---|
| Aplikasi / script otomasi | Perusahaan | **Perusahaan** (`provision.sh`) | Perusahaan | Penyedia |
| Data (file yang di-backup) | Perusahaan | **Perusahaan** | Perusahaan | Perusahaan/Penyedia |
| Runtime & middleware (bash, cron, rsync) | Perusahaan | **Perusahaan** | Penyedia | Penyedia |
| Sistem operasi (Ubuntu, patch, user) | Perusahaan | **Perusahaan** | Penyedia | Penyedia |
| Virtualisasi / hypervisor | Perusahaan | Penyedia | Penyedia | Penyedia |
| Server fisik, storage, jaringan, data center | Perusahaan | Penyedia | Penyedia | Penyedia |

* **Bukan PaaS**: di PaaS (mis. Heroku, Elastic Beanstalk) OS dan runtime sudah dikelola penyedia; kita hanya mengunggah kode.
  Di sini kita yang memilih dan mengonfigurasi OS serta menginstal tool sendiri.
* **Bukan SaaS**: di SaaS (mis. layanan backup siap pakai seperti Google Drive/Backblaze) pengguna hanya memakai
  aplikasinya, tanpa mengurus server maupun script.
* **Dalam simulasi ini**: `Dockerfile` + `provision.sh` memerankan tanggung jawab pelanggan (OS, tool, aplikasi),
  sedangkan Docker Engine dan laptop host memerankan penyedia (hypervisor + hardware). Fungsi `ENTRYPOINT` setara
  *user data script* EC2 yang berjalan otomatis saat instance pertama menyala.


## 2.
| Aspek | Docker container | VM sungguhan (VirtualBox, EC2, Azure VM) |
|---|---|---|
| Kernel | **Berbagi kernel host** (terlihat di log: `uname -r` menampilkan kernel host, bukan kernel Ubuntu 22.04) | Punya **kernel sendiri**, boot penuh |
| Isolasi | Level proses (namespace + cgroup); permukaan serangan lebih besar karena kernel dipakai bersama | Level hardware lewat **hypervisor**; isolasi jauh lebih kuat |
| Overhead | Sangat ringan: start hitungan detik, RAM/disk kecil | Lebih berat: boot OS penuh, RAM dialokasikan tetap, image GB |
| OS tamu | Harus **kompatibel dengan kernel host** (container Linux di host Linux) | Bebas: Linux, Windows, BSD, dll. |
| Init system | Biasanya tanpa systemd; satu proses utama | Init system lengkap (systemd), banyak service sekaligus |
| Persistensi | Efemeral secara default (`--rm` menghapus semuanya) | Disk persisten (EBS/VHD) |
| Cocok untuk | Microservice, CI/CD, lingkungan dev/test, aplikasi stateless, deployment padat | Workload yang butuh isolasi kuat, kernel/OS khusus, multi-tenant tidak tepercaya, aplikasi *legacy*, server jangka panjang |

**Kapan simulasi Docker ini tidak cukup merepresentasikan IaaS asli?**

* Perusahaan butuh **kernel Linux custom** atau modul kernel tertentu (mis. driver, tuning `sysctl` kernel-level, eBPF khusus) —
  container tidak bisa mengganti kernel karena memakai milik host.
* Perusahaan butuh **OS berbeda dari host** (mis. Windows Server atau FreeBSD di atas host Linux; container Linux tidak
  bisa berjalan native di kernel lain tanpa VM tersembunyi, seperti pada Docker Desktop yang sebenarnya menjalankan VM Linux ringan).
* Butuh **isolasi keamanan/kepatuhan tingkat hypervisor** antar-tenant.
* Butuh perilaku **boot, systemd, jaringan virtual, dan disk persisten** yang utuh (reboot, snapshot disk, resize volume).
* Container ini **tidak punya systemd**: `cron` dijalankan manual dan data hilang saat container dihapus
  (kecuali memakai volume). Di VM asli, `cron` aktif otomatis dan disk tetap ada setelah reboot.
* Simulasi ini juga tidak memodelkan aspek IaaS lain: biaya per jam, security group/firewall, IP publik, AMI, dan *scaling*.


## 3.
**Kebutuhan sumber daya.** Beban kerjanya ringan (cron + rsync jalan beberapa detik sekali waktu), sehingga:

* Instance **burstable 1–2 vCPU, 1 GiB RAM** cukup: `t2.micro` / `t3.micro` (Free Tier) — bahkan `t3.nano` (0,5 GiB) bisa untuk
  backup murni.
* Storage: **EBS gp3 8–30 GB**, tergantung ukuran data × jumlah snapshot (berkat `--link-dest`, snapshot tidak
  menggandakan file yang tidak berubah). Untuk backup yang benar-benar aman, salinan sebaiknya juga dikirim ke luar
  instance (mis. S3 atau EBS snapshot), karena backup di disk yang sama ikut hilang bila instance rusak.
* OS: Ubuntu 22.04/24.04 LTS (Linux, tanpa biaya lisensi). Jadwal diubah dari tiap menit menjadi harian (`0 2 * * *`).

**Biaya.** Angka di bawah *perkiraan kasar* (tarif On-Demand Linux, bergantung region dan dapat berubah — verifikasi di
[AWS Pricing Calculator](https://calculator.aws/)). Salah satu sumber agregator mencatat `t3.micro` sekitar
**US$0,0132/jam di Singapore (ap-southeast-1)**; `t2.micro` di us-east-1 sekitar US$0,0116/jam.

| Komponen (jalan 24/7, 730 jam/bulan) | Perhitungan | Perkiraan/bulan |
|---|---|---|
| EC2 `t3.micro` (Singapore) | 0,0132 × 730 | ≈ US$9,6 |
| EBS gp3 20 GB | ≈ US$0,08–0,10/GB-bulan | ≈ US$1,6–2,0 |
| Public IPv4 | ≈ US$0,005/jam | ≈ US$3,7 |
| Transfer data keluar | beberapa GB, 100 GB pertama/bulan gratis | ≈ US$0 |
| **Total** | | **≈ US$15/bulan (± Rp 250 ribuan, tergantung kurs)** |

* **Di dalam Free Tier lama**: akun dibuat sebelum 15 Juli 2025 mendapat 750 jam/bulan instance micro selama
  12 bulan, sehingga EC2-nya gratis dan yang tersisa hanya biaya kecil seperti EBS di atas kuota dan IPv4. Akun baru
  mengikuti skema berbasis kredit AWS (cek halaman Free Tier terbaru).
* **Setelah keluar dari Free Tier / kuota habis**: biaya sekitar **US$10–15 per bulan** untuk 1 instance 24/7.
* **Penghematan**: `t3.nano` (≈ US$4,8/bulan untuk komputenya), Savings Plan/Reserved Instance, atau mematikan instance
  di luar jam backup. Tanpa instance 24/7, layanan terkelola seperti AWS Backup + S3 atau EventBridge + Lambda mungkin lebih
  murah, tetapi itu sudah bergeser dari IaaS ke PaaS/serverless.
* Risiko biaya: instance yang lupa dimatikan, IPv4 publik, EBS dan snapshot yang tertinggal setelah instance dihapus
  tetap ditagih — alasan kelas ini memakai Docker.
