# Installation 


## Portainer container installation och konfiguration 

### Översikt

Portainer är ett webbgränssnitt för att hantera docker containrar, nätverk och volymer. 

I detta projekt kommer det främst användas för att förenkla hantering av containrar i Docker. 

### Skapa katalog
Först skapades mapp för att lägga Portainer-konfiguration. 

```bash 
mkdir -p ~/docker/portainer
```

### Starta Portainer-container

```bash
docker run -d \
  -p 8000:8000 \
  -p 9443:9443 \
  --name portainer \
  --restart=always \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v ~/docker/portainer/data:/data \
  portainer/portainer-ce:latest
```

### Förklaring av använda kommandon
- '-d' - Kör containern i bakgrunden (detached)
- '-p 8000:8000' - Först  väljer man agent-port som används för fjärrstyrning ifall man behöver det.
- '-p 9443:9443' - Https port för webbgränssnitt 
- '--name portainer' - Namn på container 
- '--restart=always' - Startar automatiskt vid reboot
- '-v /var/run/docker.sock:/var/run/docker.sock' - Ger Portainer åtkomst till Docker Engine
- '-v ~/docker/portainer/data:/data' - Lagrar konfiguration och data persistent


### Åtkomst i webbgränssnittet

Efter att containern startats kan den nås via en webbläsare. 

```
https://<IP-Pi>:9443
```

Vid första inloggning skapas ett administratörskonto. 


## Netdata installation och konfiguration 


### Översikt 

Netdata används för att se realtidsgrafer över CPU, RAM, Disk, Nätverk och Docker-Containers 


### Skapa mappar och sätt rättigheter

Först skapades mappar för Netdata och rättigheter sattes för Netdata-användaren. 

```bash
mkdir -p ~/docker/netdata
mkdir -p ~/docker/netdata/lib

sudo chown -R 19999:19999 ~/docker/netdata
sudo chown -R 19999:19999 ~/docker/netdata/lib
```


### Starta Netdata-container

```bash
docker run -d \
  --name=netdata \
  -p 19999:19999 \
  -v ~/docker/netdata:/etc/netdata \
  -v ~/docker/netdata/lib:/var/lib/netdata \
  -v /var/run/docker.sock:/var/run/docker.sock:ro \
  -v /proc:/host/proc:ro \
  -v /sys:/host/sys:ro \
  -v /etc/passwd:/host/etc/passwd:ro \
  --cap-add=SYS_PTRACE \
  --restart unless-stopped \
  netdata/netdata
```
Sedan kommer man åt Netdata via en webbläsare med: 

```
http://<IP-Pi>:19999
```

## Pi-Hole installation och konfiguration


### Översikt 

Notera att Pi-hole kommer att installeras direkt på Raspberry Pi och INTE köras som en Container i Docker. 

Detta eftersom Pi-Hole kommer agera som en lokal DNS-Server. För att förenkla nätverksåtkomst för Pi-Hole och slippa ett extra nätverkslager från Docker så kommer den installeras direkt på Pi. 


### Installation 

```bash
curl -sSL https://install.pi-hole.net | bash
```

Efter installation kom man in på en installationsfas där man fick svara på frågor om hur man ville konfigurera upp Pi-Hole. 
För konfiguraiton se [Konfigurationsexempel](konfigurationsexempel/pihole.exempel)
Sedan kunde vi nå Pi-Holes webbgränssnitt på en webbläsare med: 

```
http://<IP-Pi>/admin
```

### DHCP konfiguration
Eftersom vi redan satt ett DHCP reservation för Pi behövdes det inte göras igen. Däremot behövdes DHCP inställningar ändras. Där vi ändrade DNS servrar och lade till Raspberry Pi:s IP-Adress. Detta för att DHCP skall förmedla ut om den nya DNS server som nu används. 

### Ytterligare konfiguration 

Eftersom jag använder mig av Raspberry pi 5 har den både ett WiFi samt en Ethernet port. Jag valde att koppla Pi med kabel och har därför valt att stänga av WiFi-interfacet. 

```bash
sudo ip link set wlan0 down 
```
För att förhindra att det startar igen efter reboot användes dessa kommandon: 

```bash
sudo systemctl disable wpa_supplicant
sudo systemctl stop wpa_supplicant
```

Verifierades med **ip link** för att se vilka interface som är igång. Den är nu satt som down.  

Om man skulle vilja sätta igång WiFi interface igen används dessa kommandon:  

```bash
sudo systemctl enable wpa_supplicant
sudo systemctl start wpa_supplicant
sudo ip link set wlan0 up
```

## Plex installation  

Plex installeras och konfigureras i samband med NAS integrationen eftersom den är direkt beroende av NAS för medialagring. 
Se [NAS_integration](04_nas_integration.md) 

