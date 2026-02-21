# NAS-integration

## Bakgrund 

Tanken från början var att container-konfigurationer skulle sparas direkt på NAS. Efter omtanke valde jag att containerkonfigurationer skulle sparas direkt på Pi och backups på konfigurationerna skulle ske veckovis. 

Jag kommer därför att först gå igenom ifall man vill migrera konfigurationer till NAS, och senare migrera tillbaka till Pi. 


## Installation av NAS

Efter att jag startat Synology NAS och kopplat den till LAN gick jag in på mitt webbgränssnitt för routern för att se vilken IP-adress den fått och för att sätta en DHCP reservation. Därefter gick jag in i DSM (webbgränssnittet) för att uppdatera NAS. 

Två stycken delade mappar skapades i en volume: 
- media
- docker1

Jag kommer i detta fall att använda SMB protokoll för fildelning. 


## Skapandet av Mountpunkter 

SSH till Pi: 

### Installera nödvändiga paket
```bash
sudo apt update
sudo apt install -y cifs-utils 
```

### Skapa mountpunkter för NAS-delningar
```bash
sudo mkdir -p /mnt/nas/docker
sudo mkdir -p /mnt/nas/media 
```

### Montera NAS-delningen

Flaggorna `uid` och `gid` gör att Pi-användaren får ägandeskap av filerna:
```bash
sudo mount -t cifs //<nas-ip>/docker /mnt/nas/docker -o username=<username>,password=<password>,uid=$(id -u),gid=$(id -g) 
```

### Verifiera att mount fungerar

Skapa en testfil och kontrollera att den dyker upp i DSM:
```bash
touch /mnt/nas/docker/test.txt 
ls -l /mnt/nas/docker 
```

### Öppna fstab för att konfigurera automount vid boot 
```bash
sudo nano /etc/fstab 
```

### Rader som läggs till i fstab
```
//<nas-ip>/docker /mnt/nas/docker cifs username=<username>,password=<password>,uid=1000,gid=1000,iocharset=utf8,_netdev 0 0

//<nas-ip>/media /mnt/nas/media cifs username=<username>,password=<password>,uid=1000,gid=1000,iocharset=utf8,_netdev 0 0 
```

Notera att användarnamn och lösenord skall vara DSM-användaren. 

### Verifiera att mountpunkterna är aktiva
```bash
df -h | grep /mnt/nas 
```

## Migrering av Portainer och Netdata till NAS 
```bash
rsync -avh ~/docker/portainer/ /mnt/nas/docker1/portainer/
rsync -avh ~/docker/netdata/ /mnt/nas/docker1/netdata/
```

Verifiering skedde genom att gå in i DSM och kolla att filer hamnat i /docker1.

## Starta om Portainer

### Stoppa och ta bort container
```bash
docker stop portainer 
docker rm portainer 
```

### Skapa Portainer igen
```bash
docker run -d \
  --name portainer \
  -p 8000:8000 \
  -p 9443:9443 \
  --restart=always \
  -v /mnt/nas/docker1/portainer:/data \
  -v /var/run/docker.sock:/var/run/docker.sock \
  portainer/portainer-ce
```

### Kolla status på containrar i Docker
```bash
docker ps 
```

Efter detta kunde man gå in i webbgränssnittet igen för Portainer. 


## Starta om Netdata 

Här får man problem om man vill ha konfigurationer för Netdata i NAS. Detta eftersom Netdata skriver kontinuerlig statistikdata och uppdaterar dess databas hela tiden. Dessutom förväntar sig Netdata snabb diskåtkomst och fulla POSIX-rättigheter. Dessa kan ge rättighets- och låsproblem när man kör SMB-protokoll. 

Netdata kunde därför inte startas med konfigurationer mountade till NAS. Felsökning finns dokumenterad i [Felsökning](06_felsökning.md).


## Skapa Plex med NAS-integration

### Skapa mappar och sätt rättigheter
```bash
mkdir -p /mnt/nas/docker1/plex/{config,transcode} 
mkdir -p /mnt/nas/media/{movies,tv,music}

sudo chown -R 1000:1000 /mnt/nas/docker1/plex
sudo chown -R 1000:1000 /mnt/nas/media
sudo chmod -R 755 /mnt/nas/docker1/plex
sudo chmod -R 755 /mnt/nas/media  
```

### Skapa Plex-container
```bash
docker run -d \
  --name plex \
  --restart unless-stopped \
  -p 32400:32400 \
  -e PUID=1000 \
  -e PGID=1000 \
  -e TZ=Europe/Stockholm \
  -v /mnt/nas/docker1/plex/config:/config \
  -v /mnt/nas/docker1/plex/transcode:/transcode \
  -v /mnt/nas/media:/media \
  linuxserver/plex
```

## Pi-hole 

Eftersom Pi-hole körs direkt på Pi var det inte menat att flytta den datan till NAS. 


## Migration tillbaka till Pi

Som tidigare förklarat så kommer konfigurationer att migreras tillbaka till Pi. 

### Stoppa samtliga containrar
```bash 
docker stop netdata
docker stop portainer 
docker stop plex 
```

### Flytta data från NAS till Pi 
```bash
rsync -avh /mnt/nas/docker1/netdata/ /home/<username>/docker/netdata/
rsync -avh /mnt/nas/docker1/npm/ /home/<username>/docker/npm/
rsync -avh /mnt/nas/docker1/portainer/ /home/<username>/docker/portainer/
rsync -avh /mnt/nas/docker1/plex/ /home/<username>/docker/plex/ 
```


## Skapa en gemensam compose-fil

Istället för att starta och stänga av varje container för sig kan man köra en gemensam compose-fil som har alla containers i ett. 

Notera att under Plex har jag fortfarande valt att ha media sparat på NAS. Detta eftersom dessa filer kan bli relativt stora och kan därför ta mycket plats i Pi.

### Öppna compose-filen 
```bash 
nano /home/<username>/docker/docker-compose.yml  
```

### Lägg till konfiguration i compose-filen
```yaml
version: "3.8"
services:
  plex:
    image: linuxserver/plex
    container_name: plex
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=Europe/Stockholm
    volumes:
      - /home/<username>/docker/plex:/config 
      - /home/<username>/docker/plex/transcode:/transcode
      - /mnt/nas/media:/media 
    ports:
      - "32400:32400"
    restart: unless-stopped

  netdata:
    image: netdata/netdata
    container_name: netdata
    cap_add:
      - SYS_PTRACE
    security_opt:
      - apparmor=unconfined
    volumes:
      - /home/<username>/docker/netdata:/etc/netdata
      - /proc:/host/proc:ro
      - /sys:/host/sys:ro
      - /var/run/docker.sock:/var/run/docker.sock:ro
    ports:
      - "19999:19999"
    restart: unless-stopped

  portainer:
    image: portainer/portainer-ce
    container_name: portainer
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
      - /home/<username>/docker/portainer/data:/data
    ports:
      - "9443:9443"
      - "8000:8000"
    restart: unless-stopped
```

### Starta samtliga containrar
```bash 
docker compose up -d 
```

Verifiering för att se status: 
```bash 
docker compose ps 
```

Därefter verifiering med att gå in i respektive GUI.