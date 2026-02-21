# 02 Förberedelser och installation

# Maskinvara
- **Raspberry Pi 5**
- **Synology NAS DS923+**


# Installation av Operativsystem 

Operativsystem installerades på Raspberry Pi via **Pi-Imager**

## OS-version
- Debian GNU/Linux 13 (trixie)-aarch64
- Kernel: 6.12.62+rpt-rpi-2712

# Anslutning via SSH
Efter installation av OS anslöt jag till Raspberry Pi via ssh från en terminal. Där användaren är den du angav i Pi-Imager och IP adress till Pi.

```bash
ssh <användare>@<IP-adress>
```





# Systemuppdatering och Docker-installation 


## Systemuppdatering
Efter installation av OS uppdaterades systemet. Detta först med ett kommando som hämtar den senaste paketlistan. Sedan uppgraderar installerade paket till senaste versionen.  
```bash 
sudo apt update 
sudo apt upgrade 
```

## DHCP reservation
En DHCP reservation skapdes i routern för att säkerställa att Pi alltid får samma IP-adress. 

Detta är nödvändigt eftersom att den kommer gå som lokal DNS-server.

# Installation av Docker 

## Skapa katalog för docker

En huvudkatalog skapade för att spara Docker konfigurationer.

```bash 
mkdir -p ~/docker   
```


## Installera beroenden
För att kunna installera Docker repo installerades nödvändiga paket.
```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg
```

--- 


## Lägg till Docker GPG-nycklel

För att verifiera att paketen verkligen kommer från Docker lades deras officiella GPG-nyckel till.

Skapa katalog för nyckelring:

```bash
sudo install -m 0755 -d /etc/apt/keyrings
```

Ladda ner och spara Dockers GPG-nyckel:

```bash
curl -fsSL https://download.docker.com/linux/debian/gpg | \
sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
```

Ge läsrättigheter till nyckeln:

```bash
sudo chmod a+r /etc/apt/keyrings/docker.gpg
```

---

## Lägg till Docker-repo
Dockers officiella repository lades till:

```bash
echo \
"deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
https://download.docker.com/linux/debian \
$(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```

Därefter uppdaterades paketlistan:

```bash
sudo apt update
```

---

## Installera Docker Engine 

Installera Docker Engine och tillhörande komponenter:

```bash
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

--- 


## Aktivera Docker-tjänsten

Docker konfigurerades att starta automatiskt vid boot och startades sedan direkt:

```bash
sudo systemctl enable docker
sudo systemctl start docker
```

---

## Lägg till användare i docker-gruppen

För att kunna köra Docker-kommandon utan `sudo` lades aktuell användare till i docker-gruppen:

```bash
sudo usermod -aG docker $USER
sudo reboot
```

En omstart krävs för att gruppändringen ska börja gälla.

---

## Verifiera installationen

Kontrollera installerad version:

```bash
docker --version
```

Kör en testcontainer för att verifiera att installationen fungerar korrekt:

```bash
docker run hello-world
```

Om installationen är korrekt visas ett bekräftelsemeddelande från testcontainern.

