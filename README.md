# Homelab - Raspberry Pi, Docker & NAS

Detta är ett homelabprojekt där jag byggt en lokal infrastruktur på en Raspberry Pi 5 med Docker, integrerad med en Synology NAS för lagring och backup. 

Projektet är mitt första homelab där jag dokumenterat hela processen från OS-installation till automatiserade veckovisa backups. 

Jag har även valt att dokumentera problem som uppstått under vägen, se [Felsökning](docs/06_felsökning.md).

## Stack

| Komponent | Detalj |
|-----------|--------|
| Server | Raspberry Pi 5 |
| Lagring & Backup | Synology NAS DS923+ |
| Containers | Docker + Portainer, Netdata, Plex |
| DNS-filtrering | Pi-hole med Quad9 upstream |


## Dokumentation

| # | Avsnitt |
|---|---------|
| 01 | [Introduktion](docs/01_introduktion.md) |
| 02 | [Förberedelser](docs/02_förberedelser.md) |
| 03 | [Installation](docs/03_installation.md) |
| 04 | [NAS-integration](docs/04_nas_integration.md) |
| 05 | [Backup](docs/05_backup.md) |
| 06 | [Felsökning](docs/06_felsökning.md) |


## Scripts

| Script | Beskrivning |
|--------|-------------|
| `scripts/backup.sh` | Veckovis backup av container-konfigurationer till NAS |
| `scripts/mount_nas.sh` | Manuell mount av NAS-delningar |