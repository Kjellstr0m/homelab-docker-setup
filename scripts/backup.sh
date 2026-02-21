#!/bin/bash

DATE=$(date +%F)

BACKUP_DIR=/mnt/nas/docker1/backups/$DATE
mkdir -p $BACKUP_DIR

CONFIGS=(
"/home/<username>/docker/plex"
"/home/<username>/docker/netdata"
"/home/<username>/docker/npm"
"/home/<username>/docker/pihole"
"/home/<username>/docker/portainer"
)

for DIR in "${CONFIGS[@]}"; do
    NAME=$(basename $DIR)
    rsync -avh $DIR/ $BACKUP_DIR/$NAME/
done

find /mnt/nas/docker1/backups/ -maxdepth 1 -type d -mtime +28 -exec rm -rf {} \;

echo "Backup klar: $DATE"