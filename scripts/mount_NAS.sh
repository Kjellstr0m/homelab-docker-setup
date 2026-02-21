#!/bin/bash

# Monterar NAS-delningar manuellt
# Notera: automount via /etc/fstab är redan konfigurerat.
# Detta script används vid manuell mount eller vid återställning.

sudo mount -t cifs //<nas-ip>/docker /mnt/nas/docker \
  -o username=<username>,password=<password>,uid=1000,gid=1000,iocharset=utf8

sudo mount -t cifs //<nas-ip>/media /mnt/nas/media \
  -o username=<username>,password=<password>,uid=1000,gid=1000,iocharset=utf8

echo "NAS monterad!"