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
## Diskusi service model per komponen
- ...

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
