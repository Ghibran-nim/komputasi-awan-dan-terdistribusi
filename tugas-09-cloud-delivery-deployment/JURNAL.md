# Jurnal Proses — Tugas 9

## Diskusi deployment model
- Opsi yang dipertimbangkan dan kenapa akhirnya memilih salah satu:
  1. Opsi 1 — Public Cloud Murni:
Awalnya kami melirik opsi ini karena kemampuannya dalam menyesuaikan kapasitas secara instan (rapid elasticity) serta biaya modal awal (CapEx) yang rendah. Namun, opsi ini terpaksa ditolak karena berbenturan dengan prinsip kedaulatan data dan UU Perlindungan Data Pribadi (UU PDP No. 27/2022). Data biometrik seperti sidik jari, iris mata, dan foto wajah tergolong data pribadi spesifik. Menyimpannya di server pihak ketiga sangat berisiko, baik karena potensi campur tangan hukum luar negeri (US CLOUD Act) maupun celah keamanan side-channel attack pada lingkungan server yang dipakai bersama (multi-tenant).
  2. Opsi 2 — Private Cloud Murni (Pusat Data Nasional / On-Premise):
Opsi ini memang menjamin kendali fisik dan hukum 100% di tangan negara. Meski begitu, kami menolaknya jika harus berdiri sendiri karena sifatnya yang kaku (poor elasticity). Trafik kependudukan punya pola yang sangat timpang; lonjakannya bisa puluhan kali lipat saat musim Pemilu atau PPDB sekolah. Jika hanya mengandalkan server lokal, pemerintah harus menyiagakan server fisik berkapasitas raksasa yang 90% waktunya bakal menganggur (idle). Risiko downtime juga tinggi karena proses pengadaan perangkat keras baru biasanya memakan waktu 3 hingga 6 bulan.
  3. Opsi 3 — Community Cloud:
Model ini sebenarnya cukup pas untuk koordinasi antar-kementerian dan lembaga negara. Sayangnya, arsitekturnya kurang luwes untuk melayani ribuan mitra swasta—seperti perbankan untuk proses KYC nasabah, perusahaan fintech, hingga operator seluler—sekaligus menampung akses jutaan warga.
  4. Pilihan Akhir — Hybrid Cloud:
Kami akhirnya sepakat menggunakan Hybrid Cloud. Arsitektur ini memadukan Sovereign Private Cloud (Pusat Data Nasional / PDN) khusus untuk lapisan data inti (Core Data Tier seperti database master, mesin biometrik ABIS, dan Hardware Security Module) dengan Elastic Public Cloud sebagai lapisan terluar (Integration & Edge Tier berisi Cloud WAF, API Gateway, tokenized cache, dan penampung antrean pesan). Keduanya dihubungkan lewat jalur khusus Dedicated Redundant Leased Line (MPLS) berenkripsi IPsec AES-256 GCM dengan konsep Zero Trust.

- Justifikasi berdasarkan 5 Karakteristik Esensial NIST SP 800-145
  1. On-Demand Self-Service: Ribuan instansi mitra—mulai dari bank, kepolisian, hingga pemda—bisa membuat kredensial API, mendaftarkan sertifikat mTLS, dan mengajukan kuota akses secara mandiri lewat Developer Portal. Admin IT pusat tidak perlu lagi repot turun tangan setiap kali ada mitra baru yang ingin terhubung.
  2. Broad Network Access: Layanan tetap bisa diakses dari berbagai jalur jaringan secara fleksibel. Instansi pemerintah terhubung lewat Jaringan Intra Pemerintah (JIP) atau VPN privat, sektor swasta mengakses lewat secure RESTful API berbasis mTLS (HTTPS), sedangkan masyarakat umum cukup membuka peramban di ponsel untuk mengecek status KTP-el mereka.
  3. Resource Pooling: Sumber daya komputasi dan database di PDN digabungkan (pooled) untuk melayani banyak instansi sekaligus. Keamanannya tetap terjaga lewat pemisahan logis yang ketat menggunakan VLAN micro-segmentation, tenant namespaces, dan pembatasan hak akses (RBAC). Sementara di sisi public cloud, kapasitas server penyedia dimanfaatkan secara dinamis untuk meredam lonjakan trafik masuk.
  4. Rapid Elasticity: Saat terjadi serbuan akses secara bersamaan—misalnya ketika pendaftaran PPDB dibuka atau saat pencoblosan Pemilu—klaster API Gateway dan worker kontainer di public cloud bisa langsung menggandakan diri (auto-scaling horizontal) dalam hitungan detik. Begitu trafik kembali normal, kapasitasnya otomatis menyusut demi menghemat biaya operasional.
  5. Measured Service: Setiap permintaan verifikasi data dicatat metriknya secara otomatis, mulai dari jumlah query, sisa kuota tiap instansi, waktu respons, hingga kode statusnya. Data telemetri ini sangat berguna untuk audit kepatuhan UU PDP, mendeteksi potensi kecurangan (fraud), hingga menghitung tagihan PNBP bagi mitra komersial.
     
- Analisis Keseimbangan Kerahasiaan (UU PDP) vs Skalabilitas
  - Kerahasiaan: Database master dan arsip biometrik 100% dikunci di dalam Private Cloud Pusat Data Nasional (PDN) dengan enkripsi Hardware Security Module (HSM) berstandar FIPS 140-2 Level 3. Dengan cara ini, kedaulatan data tetap utuh di bawah hukum Indonesia.
  - Skalabilitas: Ketika trafik membeludak, lapisan Public Cloud Edge (WAF, API Gateway, Redis Cache, dan Kafka) yang akan pasang badan lebih dulu. Karena public cloud hanya memproses data berbasis token atau hash—dan tidak pernah menyimpan data biometrik mentah maupun NIK asli—sistem tetap bisa melar secara ekstrem tanpa mengorbankan privasi warga.

- Analisis Risiko Spesifik & Mitigasinya
  1. Risiko Kebocoran Data di Batas Jaringan Hybrid (Boundary Breach / Egress Leak): Selalu ada celah penyadapan saat data lalu-lalang melintasi area public dan private cloud.
     - Mitigasi: Kami menerapkan metode Data Tokenization & Blind Matching, sehingga public cloud hanya mengolah kode hash acak. Jalurnya juga dilindungi enkripsi berlapis (double encryption: IPsec VPN AES-256 GCM pada Layer 3 dan mTLS 1.3 pada Layer 7) serta dibatasi Zero-Trust Boundary Gateway, di mana kunci enkripsinya hanya disimpan di perangkat fisik HSM di dalam PDN.
  2. Risiko Connection Exhaustion & Cascading Crash pada Database Inti: Jutaan permintaan query yang masuk bersamaan dari luar berpotensi membuat database master di private cloud kewalahan hingga lumpuh (thundering herd).
     - Mitigasi: Semua permintaan ditampung dulu secara asinkron di Apache Kafka Message Queue Buffer agar tidak langsung menghantam database. Untuk pengecekan status yang berulang, Tokenized In-Memory Caching (Redis Cluster) akan menanganinya lebih awal sehingga mampu meredam 70–80% beban. Kami juga memasang Adaptive Rate Limiting yang memprioritaskan akses untuk instansi darurat dan penegak hukum.

- Skenario Tandingan (Dukcapil Daerah 3T Tanpa Private Cloud Lokal & Minim SDM)
  - Masalah: Ratusan kantor Dukcapil di wilayah terluar dan terpencil (3T) tidak punya anggaran untuk membangun server lokal, sering terkendala koneksi internet yang putus-nyambung, serta kekurangan tenaga ahli keamanan siber.
  - Solusi Arsitektur:
    1. Kantor daerah diposisikan murni sebagai pengguna akhir lewat model SaaS (Software as a Service). Petugas cukup membuka aplikasi melalui peramban web tanpa perlu pusing merawat server fisik.
    2. Lalu lintas datanya dilewatkan melalui Jaringan Intra Pemerintah (JIP / SD-WAN) memakai protokol gRPC / Protobuf yang ukurannya ringkas, sehingga sanggup menghemat penggunaan bandwidth hingga 80%.
    3. Jika wilayah tersebut mengalami mati internet total, petugas dibekali alat baca mandiri (Secure KTP-el Reader dengan modul SAM standar nasional). Alat ini bisa memverifikasi chip KTP secara luring (match-on-card), lalu otomatis menyinkronkan data perubahan (batch delta) secara terenkripsi begitu sinyal internet kembali pulih.
       
## Diskusi service model per komponen
- Pemetaan komponen sistem ke service model (IaaS / PaaS / SaaS)
  1. Database Inti Kependudukan (Master DB) — IaaS (Sovereign Private Cloud - PDN):
     - Alasan: Kami butuh kendali penuh hingga ke tingkat kernel sistem operasi, enkripsi penuh pada partisi penyimpanan (Full Disk Encryption LUKS AES-256), serta pengaturan replikasi database active-active. Selain itu, aturan audit UU PDP mewajibkan perangkat penyimpanan fisik dikuasai sepenuhnya oleh negara tanpa campur tangan pihak luar.
  2. Mesin Verifikasi Biometrik (ABIS 1:1 & 1:N) — IaaS Bare-Metal (Sovereign Private Cloud - PDN):
     - Alasan: Pencocokan sidik jari, iris, dan wajah membutuhkan tenaga komputasi tinggi (GPU/AVX) dengan kecepatan respons yang stabil tanpa gangguan lapisan virtualisasi (noisy neighbor). Mengingat data biometrik sifatnya permanen dan tidak bisa diganti jika bocor (irrevocable), prosesnya wajib berjalan di ruang komputasi fisik yang terisolasi (isolated hardware compute enclave).
  3. Hardware Security Module (HSM) — Dedicated Hardware Appliance (PDN):
     - Alasan: Perangkat khusus ini bertugas menjaga kunci enkripsi utama (root keys) dan sertifikat digital nasional dengan standar keamanan fisik FIPS 140-2 Level 3, sehingga kuncinya mustahil dicuri baik lewat jaringan maupun dibongkar secara fisik.
  4. Public API Gateway & Auth Service — PaaS (Public Cloud Elastic Edge):
     - Alasan: Memakai layanan kontainer terkelola (seperti Managed Kubernetes) membuat tim pengembang bisa fokus pada logika validasi token (OAuth2/JWT), keamanan mTLS, dan pembatasan kuota (rate limit) tanpa direpotkan urusan update OS atau perawatan load balancer. Layanan ini juga mendukung penambahan kapasitas otomatis (HPA) saat trafik melonjak.
  5. Tokenized In-Memory Cache (Redis Cluster) — PaaS (Public Cloud Elastic Edge):
     - Alasan: Bertugas menyimpan status hash NIK dan token sesi berumur pendek (TTL) untuk menahan gempuran query berulang dari sektor perbankan. Pengelolaannya diserahkan ke platform PaaS agar fitur pemulihan otomatis (failover multi-zona) berjalan mulus, dengan aturan mutlak: dilarang menyimpan NIK asli maupun data biometrik.
  6. Asynchronous Message Queue (Kafka Buffer) — PaaS (Public Cloud Elastic Edge):
     - Alasan: Berperan sebagai peredam kejut (shock absorber) yang menampung jutaan antrean verifikasi saat beban puncak. Kafka menjamin tidak ada transaksi yang hilang (zero message loss) dan menyalurkan beban kerja ke database pusat secara bertahap.
  7. Core Ingress & Integration Bus (ESB) — Private PaaS (Sovereign Private Cloud):
     - Alasan: Kumpulan microservices internal ini menerima permintaan yang sudah lolos seleksi dari gateway publik, mengecek ulang hak aksesnya (RBAC), lalu meneruskannya ke database master atau mesin biometrik.
  8. ortal Layanan Mandiri Warga Negara — SaaS (Public Cloud Web Application):
     - Alasan: Masyarakat bisa langsung mengecek status KTP-el lewat peramban web biasa tanpa perlu menginstal aplikasi tambahan. Tampilannya sudah dilengkapi sensor data otomatis (data masking), misalnya menyamarkan digit NIK menjadi 3201************ dan memotong sebagian nama lengkap.
  9. Dashboard Pemantauan Kuota Instansi — SaaS (Public Cloud Web Application):
      - Alasan: Antarmuka web praktis bagi admin bank, kepolisian, dan Dukcapil daerah untuk memantau sisa kuota API harian, riwayat transaksi, serta kecepatan akses secara real-time.
  10. Immutable Audit Trail & Compliance Log — IaaS (WORM Storage di PDN):
      - Alasan: Media penyimpanan berbasis Write Once, Read Many (WORM) memastikan setiap catatan akses data tidak bisa diubah atau dihapus oleh siapa pun (tamper-proof), sehingga siap digunakan sebagai bukti forensik jika terjadi audit hukum UU PDP.

- Alur Interaksi End-to-End (Skenario KYC Bank)
  1. Bank mengirimkan permintaan verifikasi data nasabah melalui jalur aman mTLS menuju Public API Gateway.
  2. Gateway langsung mengecek ketersediaan data di Redis Cache. Jika status hash NIK tersebut sudah tersimpan dan masih valid (cache hit), sistem seketika membalasnya tanpa perlu mengganggu database pusat.
  3. Jika data belum ada di cache (cache miss) atau butuh pencocokan foto wajah baru, permintaan dimasukkan ke antrean Kafka Queue lalu diteruskan lewat jalur khusus terenkripsi (Dedicated Interconnect IPsec) menuju Core Ingress Bus di PDN.
  4. Core Bus meminta validasi kunci keamanan ke HSM, menginstruksikan Mesin Biometrik (ABIS) untuk mencocokkan wajah, sekaligus memverifikasi keabsahan NIK di Master Database.
  5. Seluruh proses ini direkam ke dalam Immutable Audit Trail. Setelah selesai, sistem hanya mengirimkan jawaban ringkas berupa status boolean (VERIFIED: TRUE/FALSE) kembali ke pihak bank tanpa membocorkan rincian data kependudukan nasabah.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 1 Desember 2026 | Gemini | Bagaimana memetakan karakteristik esensial NIST SP 800-145 dan trade-off kerahasiaan vs skalabilitas pada Sistem Data Kependudukan Nasional?   | Menyarankan konsep arsitektur Hybrid Cloud: memisahkan Core Data Store di Private Cloud dan API Gateway / Caching di Public Cloud untuk elastisitas, serta menguraikan 5 karakteristik NIST. | Konsep dasarnya kami sesuaikan dengan regulasi di Indonesia (seperti UU PDP No. 27/2022, Perpres SPBE No. 95/2018, dan PDN). Kami juga menambahkan studi kasus lonjakan trafik musiman saat PPDB dan Pemilu, lalu merancang alur tokenisasi di batas jaringan. |
| 1 Desember 2026 | Gemini | Rekomendasikan pemetaan service model IaaS vs PaaS vs SaaS untuk komponen-komponen sistem kependudukan: Master DB, Biometric ABIS, API Gateway, Redis, dan Web Warga.   | Memberikan saran pembagian tier: database inti dan mesin komputasi biometrik masuk IaaS, gateway dan messaging queue masuk PaaS, serta antarmuka web warga masuk SaaS. | Kami merinci alasan teknis untuk masing-masing komponen, menambahkan kebutuhan Hardware Security Module (HSM) FIPS 140-2 Level 3 serta penyimpanan WORM untuk keperluan audit, lalu menetapkan aturan ketat supaya data biometrik mentah tidak pernah bocor ke public cloud. |
| 1 Desember 2026 | Gemini | Apa skenario tandingan yang relevan untuk sistem kependudukan nasional dan bagaimana solusinya jika instansi daerah tidak punya infrastruktur private cloud sendiri?   | Menyarankan skenario disparitas infrastruktur daerah 3T dengan solusi model SaaS terpusat, kompresi protokol jaringan, dan verifikasi offline berbasis kriptografi kartu pintar. | Ide tersebut kami kembangkan menjadi satu studi kasus tandingan yang lengkap, mulai dari pemanfaatan JIP/SATRIA-1, efisiensi protokol Protobuf/gRPC, alat baca KTP-el dengan modul SAM nasional, sampai mekanisme sinkronisasi data perubahan (delta) secara terenkripsi saat internet kembali nyala. |
