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







## Diskusi service model per komponen
- ...

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
