# 🏔️ Guia Ràpida: Desplegament amb Alpine Linux

## Per què Alpine?
- **Ultra lleuger**: 5-10 MB vs 120+ MB d'Ubuntu
- **Menys RAM**: 512 MB suficient vs 2 GB d'Ubuntu
- **Més ràpid**: Arrenca en 1-3 segons
- **Més segur**: Menys superfície d'atac
- **Perfecte per contenidors**: Dissenyat per ser mínim

## Creació del LXC a Proxmox (1 minut)

**Opció A: Via CLI (més ràpid)**

```bash
# 1. Primer, assegura't que tens el template Alpine:
pveam update
pveam available | grep alpine

# 2. Descarrega'l si no el tens:
pveam download local $(pveam available | grep "alpine.*amd64" | grep -v edge | tail -1 | awk '{print $2}')

# 3. Crea el LXC (substitueix el template amb el teu):
TEMPLATE=$(pveam list local | grep alpine | head -1 | awk '{print $1}')

pct create 100 $TEMPLATE \
  --hostname departament-app \
  --password CANVIA_AIXO \
  --memory 1024 \
  --cores 1 \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --storage local-lvm \
  --rootfs local-lvm:8 \
  --features nesting=1,keyctl=1 \
  --unprivileged 0 \
  --ostype alpine \
  --onboot 1

pct start 100
```

**Opció B: Via Web UI (més fàcil)**

1. Proxmox Web → Node → **Create CT**
2. Template: Alpine 3.18+ (si no el tens, descarrega'l primer)
3. RAM: 1GB, Disk: 8GB, CPU: 1 core
4. **⚠️ DESMARCA** "Unprivileged container" (per evitar problemes amb Docker)
5. **⚠️ IMPORTANT**: Options → Features → Marca `nesting` i `keyctl`

**⚠️ Errors amb templates?** Consulta [TROUBLESHOOTING-PROXMOX.md](TROUBLESHOOTING-PROXMOX.md)

## Instal·lació dins del LXC (2 minuts)

```bash
# Entrar al LXC
pct enter 100

# Executar una sola comanda:
apk update && apk add docker docker-cli docker-compose git curl bash && \
rc-update add docker boot && service docker start && \
mkdir -p /opt/apps /backup/departament

# Verificar
docker --version
```

## Desplegar l'aplicació (3 minuts)

### Opció A: Amb Git
```bash
cd /opt/apps

# Si no tens git instal·lat:
apk add git

# Clonar el repositori
git clone https://github.com/jepmasanas/depinfo.git
cd depinfo

# Crear directori per dades i iniciar
mkdir -p data
docker-compose up -d
```

### Opció B: Sense Git (des del teu PC Windows)
```powershell
# Al teu PC (PowerShell):
scp -r C:\Users\Usuario\Desktop\examen root@IP_DEL_LXC:/opt/apps/depinfo
```

```bash
# Al LXC:
cd /opt/apps/depinfo
mkdir -p data
docker-compose up -d
```

## Gestió diària

```bash
# Veure logs
docker-compose logs -f

# Reiniciar
docker-compose restart

# Aturar
docker-compose down

# Backup
cp data/departament.db /backup/departament/backup-$(date +%Y%m%d).db

# Actualitzar
git pull && docker-compose up -d --build
```

## Accedir a l'aplicació

```
http://IP_DEL_LXC:3000
```

## Diferències d'Alpine vs Ubuntu

| Comanda Ubuntu | Comanda Alpine |
|----------------|----------------|
| `apt update` | `apk update` |
| `apt install X` | `apk add X` |
| `systemctl start docker` | `service docker start` |
| `systemctl enable docker` | `rc-update add docker boot` |
| `bash script.sh` | `sh script.sh` (o instal·la bash) |
| `ufw allow 3000` | `iptables -A INPUT -p tcp --dport 3000 -j ACCEPT` |

## Troubleshooting ràpid

**Docker no funciona?**
```bash
rc-update add docker boot
service docker start
```

**"bash: command not found"?**
```bash
apk add bash
# O usa: sh deploy.sh en lloc de bash deploy.sh
```

**Port 3000 tancat?**
```bash
iptables -A INPUT -p tcp --dport 3000 -j ACCEPT
/etc/init.d/iptables save
```

**Error "cgroup config" o "memory.max: no such file"?**
```bash
# Surt del LXC i a Proxmox executa:
pct stop 100
pct set 100 --unprivileged 0
pct start 100
# Torna a entrar i prova docker-compose de nou
```

## Recursos del sistema

```bash
# Veure ús de memòria
free -h

# Veure ús de disk
df -h

# Veure processos
htop  # (instal·la amb: apk add htop)

# Stats de Docker
docker stats
```

## Avantatges per a tu

✅ **Pots tenir més LXCs**: Amb la mateixa RAM pots tenir el doble d'aplicacions  
✅ **Més ràpid**: Arrenca i respon més ràpid  
✅ **Menys costos**: Menys recursos = menys despesa en hosting  
✅ **Més segur**: Menys paquets = menys vulnerabilitats  
✅ **Aprens més**: Alpine t'ensenya Linux de veritat  

## Temps total d'instal·lació

- **Crear LXC**: 1 minut
- **Instal·lar Docker**: 2 minuts
- **Desplegar app**: 3 minuts
- **TOTAL**: ~6 minuts de LXC a aplicació funcionant! 🚀

---

**Per més detalls**: Consulta [DEPLOY.md](DEPLOY.md)
