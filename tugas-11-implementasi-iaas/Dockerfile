# Simulasi "VM Linux kustom" - base image OS penuh (BUKAN slim/alpine),
# supaya mendekati pengalaman provisioning VM (banyak tool tersedia).
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Jakarta

# Tool yang dibutuhkan otomasi backup:
#   cron     -> penjadwal tugas berkala
#   rsync    -> salin file efisien (inkremental + hardlink snapshot)
#   curl     -> utilitas jaringan (untuk health check / notifikasi di pengembangan lanjutan)
#   procps   -> ps/top untuk debugging proses di dalam "VM"
#   tzdata   -> zona waktu agar jadwal cron & log sesuai WIB
RUN apt-get update \
    && apt-get install -y --no-install-recommends cron rsync curl procps tzdata \
    && ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/provision

COPY provision.sh .
RUN chmod +x provision.sh

# Seperti "user data script" EC2: dijalankan otomatis saat "VM" (container) menyala.
ENTRYPOINT ["./provision.sh"]
