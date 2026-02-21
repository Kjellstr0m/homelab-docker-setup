# Felsökning 

## Netdata startade inte efter installation 

### Problem
Jag kom inte åt Netdata via IP och portnummer efter installation. När jag körde `docker ps` visade den status "restarting". 

### Felsökning 
Körde detta kommando för att se loggarna för containern: 
```bash 
docker logs netdata
```

Loggarna visade att Netdata försökte skriva till ett read-only filsystem. 

Felet låg i `:ro`-flaggan som står för read-only. Detta gjorde att Netdata inte kunde skriva till filsystemet.
```bash 
-v ~/docker/netdata:/etc/netdata:ro 
```

### Lösning 

Stängde av containern och tog bort den:
```bash 
docker stop netdata
docker rm netdata
```

Satte korrekta rättigheter och skapade om containern:
```bash 
sudo chown -R 19999:19999 ~/docker/netdata
sudo chown -R 19999:19999 ~/docker/netdata/lib
```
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

Efter detta kunde jag gå in i webbgränssnittet via IP och portnummer.


## Konfigurationer på NAS

Den ursprungliga tanken var att spara alla container-konfigurationer på NAS för att ha mer diskutrymme på Pi. 

### Problem 
Netdata kräver snabb diskåtkomst och fulla POSIX-rättigheter vilket SMB-protokollet inte kan garantera. Detta ledde till rättighets- och låsproblem så Netdata startade inte och jag kunde inte nå webbgränssnittet. 

### Beslut 
Valde att spara container-konfigurationer lokalt på Pi och istället använda NAS enbart för media och veckovisa backups. Detta är också en mer robust lösning eftersom konfigurationerna inte är beroende av nätverksuppkoppling mot NAS vid uppstart.