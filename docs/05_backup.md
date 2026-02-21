# Backups 

## Översikt 

Tanken är att veckovis genomföras backups på samtliga container-konfigurationer för att enkelt kunna sätta upp allt igen ifall något går fel. 

Notera att `<username>` är användaren du är inloggad som i Pi.

## Konfiguration av backups

Eftersom jag redan mountat NAS på Pi kan jag direkt skapa ett dir för backups. 
```bash
mkdir -p /mnt/nas/docker1/backups
```

## Skapa backup-script 
```bash
nano /home/<username>/docker/backup.sh
```

Lägg till följande kod i filen:
```bash
#!/bin/bash

DATE=$(date +%F)

# Backup-mapp på NAS
BACKUP_DIR=/mnt/nas/docker1/backups/$DATE
mkdir -p $BACKUP_DIR

# Lista över configs som ska backupas
CONFIGS=(
"/home/<username>/docker/plex"
"/home/<username>/docker/netdata"
"/home/<username>/docker/npm"
"/home/<username>/docker/pihole"
"/home/<username>/docker/portainer"
)

# Kopiera varje config
for DIR in "${CONFIGS[@]}"; do
    NAME=$(basename $DIR)
    rsync -avh $DIR/ $BACKUP_DIR/$NAME/
done

# Rensa backup äldre än 4 veckor 
find /mnt/nas/docker1/backups/ -maxdepth 1 -type d -mtime +28 -exec rm -rf {} \;

echo "Backup klar: $DATE"
```

Spara filen med `Ctrl+O` följt av `Enter`, avsluta med `Ctrl+X`.

Scriptet finns även tillgängligt i [`scripts/backup.sh`](../scripts/backup.sh) i detta repo.

## Gör scriptet körbart
```bash
chmod +x /home/<username>/docker/backup.sh 
```

## Testa script
```bash
/home/<username>/docker/backup.sh
```

Gick sedan in i DSM för att kolla att en ny mapp skapats med dagens datum och alla filer fanns. 


## Veckovis backup

### Redigera crontab
```bash
crontab -e 
```

Eftersom jag ville testa den direkt valde jag ett klockslag som var närliggande. Här valde jag minut 30, timme 16, vilken dag som helst i månaden, vilken månad som helst, söndag. 
```bash
30 16 * * 0 /home/<username>/docker/backup.sh >> /home/<username>/docker/backup.log 2>&1
```

### Verifiera 
```bash
cat /home/<username>/docker/backup.log 
```

Där vi nu får output om att backup skapats med dagens datum. Backup.log filen skapades automatiskt av crontab.

Gick sedan in i DSM igen för att verifiera att en ny mapp skapats, och bekräftade även att backup.log skapats automatiskt av crontab.

Ändrade sedan till slutlig crontab-rad som kör backup varje söndag klockan 03:00:
```bash
0 3 * * 0 /home/<username>/docker/backup.sh >> /home/<username>/docker/backup.log 2>&1
```

