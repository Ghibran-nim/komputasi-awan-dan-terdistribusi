#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan: BACKUP OTOMATIS TERJADWAL (cron + rsync)
#
# Mode pemakaian:
#   ./provision.sh           -> mode PROVISION (dijalankan ENTRYPOINT saat VM menyala)
#   ./provision.sh backup    -> mode BACKUP    (dipanggil oleh cron sesuai jadwal)
#
# Semua parameter bisa diubah lewat environment variable (docker run -e ...).

set -euo pipefail

SCRIPT_PATH="/opt/provision/provision.sh"
LOG_FILE="${LOG_FILE:-/opt/provision/provision.log}"
SOURCE_DIR="${SOURCE_DIR:-/data/penting}"
BACKUP_DIR="${BACKUP_DIR:-/data/backup}"
KEEP_BACKUPS="${KEEP_BACKUPS:-5}"                 # jumlah snapshot terakhir yang disimpan
BACKUP_SCHEDULE="${BACKUP_SCHEDULE:-* * * * *}"   # demo: tiap menit. Produksi: "0 2 * * *" (02:00)
CRON_FILE="${CRON_FILE:-/etc/cron.d/backup-job}"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

# ---------------------------------------------------------------- BACKUP
do_backup() {
    mkdir -p "$SOURCE_DIR" "$BACKUP_DIR"

    # Cegah dua backup berjalan bersamaan. Lock hanya berlaku di dalam blok { ... } 9>file,
    # lalu otomatis dilepas begitu blok selesai (tidak "menempel" ke proses lain).
    {
        if ! flock -n 9; then
            log "BACKUP dilewati: proses backup sebelumnya masih berjalan"
            return 0
        fi

        local ts dest latest
        ts="$(date +%Y%m%d-%H%M%S)"
        dest="${BACKUP_DIR}/backup-${ts}"
        latest="$(find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d -name 'backup-*' | sort | tail -n 1)"

        # --link-dest: file yang tidak berubah di-hardlink ke snapshot sebelumnya,
        # jadi tiap snapshot tampak penuh tetapi hemat disk (backup inkremental).
        if [ -n "$latest" ]; then
            rsync -a --link-dest="$latest" "${SOURCE_DIR}/" "${dest}/"
        else
            rsync -a "${SOURCE_DIR}/" "${dest}/"
        fi

        local n_files size
        n_files="$(find "$dest" -type f | wc -l)"
        size="$(du -sh "$dest" | cut -f1)"
        log "BACKUP OK: ${dest} (${n_files} file, ${size})"

        # Retensi: hapus snapshot lama, sisakan KEEP_BACKUPS terbaru
        find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d -name 'backup-*' | sort \
            | head -n "-${KEEP_BACKUPS}" | while read -r old; do
                rm -rf "$old"
                log "RETENSI: snapshot lama dihapus -> ${old}"
            done
    } 9>"${BACKUP_DIR}/.backup.lock"
}

# ------------------------------------------------------------- PROVISION
do_provision() {
    mkdir -p "$(dirname "$LOG_FILE")" "$SOURCE_DIR" "$BACKUP_DIR"
    touch "$LOG_FILE"

    log "Provisioning dimulai - simulasi VM baru menyala"
    log "OS     : $(. /etc/os-release && echo "$PRETTY_NAME")"
    log "Kernel : $(uname -r)  (catatan: kernel ini milik HOST, bukan milik container)"
    log "Sumber : ${SOURCE_DIR} | Tujuan: ${BACKUP_DIR} | Simpan ${KEEP_BACKUPS} snapshot"

    # Data contoh agar backup ada isinya
    if [ -z "$(ls -A "$SOURCE_DIR" 2>/dev/null)" ]; then
        echo "Data pesanan FoodGo - dibuat saat provisioning $(date)" > "${SOURCE_DIR}/pesanan.txt"
        echo "id,menu,jumlah"            >  "${SOURCE_DIR}/laporan.csv"
        echo "1,Nasi Goreng,2"           >> "${SOURCE_DIR}/laporan.csv"
        echo "2,Es Teh,3"                >> "${SOURCE_DIR}/laporan.csv"
        log "Data contoh dibuat di ${SOURCE_DIR}"
    fi

    # Pasang jadwal cron. Cron tidak mewarisi environment, jadi variabel ditulis eksplisit.
    cat > "$CRON_FILE" <<CRON
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
SOURCE_DIR=${SOURCE_DIR}
BACKUP_DIR=${BACKUP_DIR}
KEEP_BACKUPS=${KEEP_BACKUPS}
LOG_FILE=${LOG_FILE}
${BACKUP_SCHEDULE} root ${SCRIPT_PATH} backup >/dev/null 2>&1
CRON
    chmod 0644 "$CRON_FILE"
    log "Jadwal cron terpasang: '${BACKUP_SCHEDULE}' -> ${SCRIPT_PATH} backup"

    # Backup pertama langsung dijalankan, tanpa menunggu cron
    do_backup

    cron
    log "Daemon cron aktif (PID $(pgrep -x cron | head -n 1))"
    log "Provisioning selesai - otomasi backup aktif"

    # Jaga container tetap hidup, tampilkan log live, dan shutdown rapi saat docker stop / Ctrl+C
    tail -n 0 -F "$LOG_FILE" &
    local tail_pid=$!
    trap 'log "Menerima sinyal stop - VM dimatikan"; kill "$tail_pid" 2>/dev/null; exit 0' TERM INT
    wait "$tail_pid"
}

# ------------------------------------------------------------------ MAIN
trap 'log "ERROR: skrip gagal di baris $LINENO"' ERR

case "${1:-provision}" in
    backup)    do_backup ;;
    provision) do_provision ;;
    *) echo "Pemakaian: $0 [provision|backup]" >&2; exit 1 ;;
esac
