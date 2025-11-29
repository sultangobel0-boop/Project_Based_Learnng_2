#!/bin/bash

SOURCE_DIR="company"
EXTENSIONS=("pdf" "png" "xlsx")
BACKUP_DIR="backup"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_FILE="backup/backup.log"

mkdir -p "$BACKUP_DIR"
echo "Backup dijalankan: $TIMESTAMP" | tee -a "$LOG_FILE"
echo "Mencari file berdasarkan ekstensi: ${EXTENSIONS[*]}" | tee -a "$LOG_FILE"

FILE_LIST="company/filelist_$TIMESTAMP.txt"
touch "$FILE_LIST"

for EXT in "${EXTENSIONS[@]}"; do
	echo "Mencari *.$EXT ..." | tee -a "$LOG_FILE"
	find "$SOURCE_DIR" -type f -name "*.$EXT" -mtime -7 2>/dev/null >> "$FILE_LIST"
done

if [ ! -s "$FILE_LIST" ]; then
	echo "Tidak ada file yang ditemukan. Backup dibatalkan." | tee -a "$LOG_FILE"
	rm "$FILE_LIST"
	exit 1
fi

BACKUP_FILE="$BACKUP_DIR/backup_$TIMESTAMP.tar.gz"
echo "Membuat arsip backup..." | tee -a "$LOG_FILE"
tar -czf "$BACKUP_FILE" -T "$FILE_LIST" 2>>"$LOG_FILE"

if [ $? -eq 0 ]; then
	echo "Backup berhasil dibuat: $BACKUP_FILE" | tee -a "$LOG_FILE"
	echo "Status: BERHASIL" | tee -a "$LOG_FILE"
else
	echo "Backup GAGAL!" | tee -a "$LOG_FILE"
	rm "$FILE_LIST"	
	exit 1
fi
rm "$FILE_LIST"
echo "Backup selesai." | tee -a "$LOG_FILE" 
