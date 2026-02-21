# Introduktion

## Översikt

Detta projekt dokumenterar mitt personliga homelab som körs på en Raspberry Pi 5 tillsammans med en Synology NAS.

Jag är IT-student och ville lära mig mer om nätverkstjänster och hur containers fungerar i praktiken. Projektet växte efterhand och kom även att inkludera NAS-integration och en lokal DNS-server.

## Tjänster i miljön

Följande tjänster körs i Docker:

- **Portainer** – Grafiskt gränssnitt för hantering av Docker-containrar  
- **Netdata** – Övervakning av systemresurser och prestanda  
- **Plex Media Server** – Hantering och streaming av media  

**Obs:**  
Pi-hole körs direkt på Raspberry Pi och inte som en Docker-container, för att fungera som primär DNS-server i nätverket.