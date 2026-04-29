# 🚀 Guia de Desplegament a Proxmox

## Tria del Sistema Operatiu per al LXC

### 🏔️ Alpine Linux (Recomanat - Ultra Lleuger)
- **Mida**: ~5-10 MB
- **RAM necessària**: 512 MB - 1 GB
- **Avantatges**: Molt lleuger, ràpid, mínim consum de recursos
- **Inconvenients**: Menys documentació, apk en lloc d'apt

### 🐧 Ubuntu/Debian (Més fàcil)
- **Mida**: ~120-150 MB
- **RAM necessària**: 1-2 GB
- **Avantatges**: Més documentació, més familiar, apt
- **Inconvenients**: Més pesat, més consum de recursos

## Pas 1A: Crear LXC amb Alpine (Ultra Lleuger)

### Via Interfície Web:
1. Datacenter → Node → Create CT
2. **General**:
   - CT ID: 100
   - Hostname: departament-app
   - Password: [el teu password]
3. **Template**: Alpine 3.19 o superior
4. **Root Disk**: 8 GB (suficient amb Alpine)
5. **CPU**: 1-2 cores
6. **Memory**: 512-1024 MB (Alpine és molt eficient)
7. **Network**: Bridge (dhcp o IP estàtica)
8. **⚠️ IMPORTANT - Options**:
   - Features → Marca **nesting** i **keyctl**
   - Unprivileged container: Sí

### Via CLI (Alpine):
```bash
pct create 100 local:vztmpl/alpine-3.19-default_20240207_amd64.tar.xz \
  --hostname departament-app \
  --memory 1024 \
  --cores 1 \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --storage local-lvm \
  --rootfs local-lvm:8 \
  --features nesting=1,keyctl=1 \
  --unprivileged 1 \
  --password

pct start 100
```

## Pas 1B: Crear LXC amb Ubuntu (Més fàcil)

### Via Interfície Web:
1. Datacenter → Node → Create CT
2. **General**:
   - CT ID: 100
   - Hostname: departament-app
   - Password: [el teu password]
3. **Template**: Ubuntu 22.04
4. **Root Disk**: 20 GB
5. **CPU**: 2 cores
6. **Memory**: 2048 MB
7. **Network**: Bridge (dhcp o IP estàtica)
8. **⚠️ IMPORTANT - Options**:
   - Features → Marca **nesting** i **keyctl**
   - Unprivileged container: Sí

### Via CLI (a Proxmox):
```bash
pct create 100 local:vztmpl/ubuntu-22.04-standard_22.04-1_amd64.tar.zst \
  --hostname departament-app \
  --memory 2048 \
  --cores 2 \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --storage local-lvm \
  --rootfs local-lvm:20 \
  --features nesting=1,keyctl=1 \
  --unprivileged 1 \
  --password

# Iniciar el container
pct start 100
```

## Pas 2A: Configurar LXC Alpine (Recomanat)

```bash
# Entrar al container
pct enter 100

# O per SSH si tens IP:
ssh root@IP_DEL_LXC
```

### Instal·lar Docker en Alpine (automàtic)
```bash
# Descarregar i executar script
wget https://raw.githubusercontent.com/teu-repo/departament-informatica/main/setup-alpine.sh
sh setup-alpine.sh
```

### O instal·lació manual en Alpine:
```bash
# Actualitzar sistema
apk update && apk upgrade

# Instal·lar Docker
apk add docker docker-cli docker-compose

# Habilitar i iniciar Docker
rc-update add docker boot
service docker start

# Instal·lar utilitats
apk add git curl bash

# Verificar
docker --version
docker-compose --version
```

## Pas 2B: Configurar LXC Ubuntu

```bash
# Entrar al container
pct enter 100
```

### Instal·lar Docker en Ubuntu (automàtic)
```bash
# Descarregar i execut (PowerShell a Windows):
scp -r C:\Users\Usuario\Desktop\examen root@IP_DEL_LXC:/opt/apps/departament-informatica

# O des de Linux/Mac:
scp -r /path/to/examen root@IP_DEL_LXC:/opt/apps/departament-informatica
```

### Opció C: Utilitzar WinSCP (Windows)
1. Descarrega WinSCP: https://winscp.net/
2. Connecta via SCP a la IP del LXC
3. Arrossega la carpeta `examen` a `/opt/apps/sh setup-lxc.sh
```

### O instal·lació manual en Ubuntu:
```bash
# Actualitzar sistema
apt update && apt upgrade -y

# Instal·lar Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
rm get-docker.sh

# Instal·lar docker-compose
apt install docker-compose git -y

# Verificar
docker --version
docker-compose --version
```

## Pas 3: Desplegar l'aplicació

### Opció A: Amb Git (recomanat)
```bash
# Crear directori
mkdir -p /opt/apps
cd /opt/apps

# Clonar el repositori (substitueix amb el teu repo)
git clone https://github.com/teu-usuari/departament-informatica.git
cd departament-informatica

# Crear directori per dades
mkdir -p data
```

### Opció B: Transferir fitxers amb SCP
```bash
# Des del teu PC local:
scp -r c:\Users\Usuario\Desktop\examen root@IP_DEL_LXC:/opt/apps/departament-informatica
```

### Opció C: Utilitzar volum compartit de Proxmox
A Proxmox, pots muntar un directori compartit al LXC.

## Pas 4: Executar amb Docker

```bash
cd /opt/apps/departament-informatica

# Construir i iniciar
docker-compose up -d

# Veure logs
docker-compose logs -f

# Verificar estat
docker-compose ps
```

## Pas 5: Configurar Reverse Proxy (opcional)

### Amb Nginx al mateix LXC:
```bash
apt install nginx -y

# Crear configuració
cat > /etc/nginx/sites-available/departament <<EOF
server {
    listen 80;
    server_name teu-domini.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_cache_bypass \$http_upgrade;
    }
}
EOF

# Activar
ln -s /etc/nginx/sites-available/departament /etc/nginx/sites-enabled/
nginx -t
systemctl restart nginx
```

## 📁 Gestió del Volum Persistent

La base de dades SQLite es guardarà a:
```
/opt/apps/departament-informatica/data/departament.db
```

### Backup de la base de dades:
```bash
# Backup manual
docker-compose exec app sqlite3 /app/data/departament.db ".backup /app/data/backup-$(date +%Y%m%d).db"

# O des del host:
cp /opt/apps/departament-informatica/data/departament.db /backup/
```

### Backup automàtic amb cron:
```bash
# Editar crontab
crontab -e

# Afegir (backup diari a les 3 AM):
0 3 * * * cd /opt/apps/departament-informatica && docker-compose exec -T app sqlite3 /app/data/departament.db ".backup /app/data/backup-$(date +\%Y\%m\%d).db"
```

## 🔧 Comandes útils

```bash
# Veure logs en temps real
docker-compose logs -f

# Reiniciar l'aplicació
docker-compose restart

# Aturar l'aplicació
docker-compose down

# Reconstruir després de canvis
docker-compose up -d --build

# Accedir al shell del contenidor
docker-compose exec app sh

# Veure ús de recursos
docker stats

# Neteja d'imatges antigues
docker system prune -a
```

## 🔐 Consideracions de Seguretat

1. **Firewall**: Configura UFW al LXC
   ```bash
   apt install ufw -y
   ufw allow 22/tcp    # SSH
   ufw allow 80/tcp    # HTTP
   ufw allow 443/tcp   # HTTPS
   ufw enable
   ```

2. **Actualitzacions automàtiques**:
   ```bash
   apt install unattended-upgrades -y
   dpkg-reconfigure -plow unattended-upgrades
   ```

3. **Backups a Proxmox**: Configura backups automàtics del LXC sencer

## 🎯 Accedir a l'aplicació

- Des de la xarxa local: `http://IP_DEL_LXC:3000`
- Amb Nginx: `http://IP_DEL_LXC` o `http://teu-domini.com`

## 📊 Comparativa: Alpine vs Ubuntu per a aquest projecte

| Característica | Alpine Linux 🏔️ | Ubuntu 22.04 🐧 |
|----------------|------------------|-----------------|
| **Mida del template** | ~5-10 MB | ~120-150 MB |
| **RAM mínima recomanada** | 512 MB | 1-2 GB |
| **Disk recomanat** | 8 GB | 20 GB |
| **Temps d'arrencada** | 1-3 segons | 5-10 segons |
| **Gestió de paquets** | apk | apt |
| **Shell per defecte** | ash | bash |
| **Documentació** | Menys | Molt |
| **Docker performance** | Igual | Igual |
| **Compatibilitat** | Alta (musl libc) | Molt alta (glibc) |
| **Consum en idle** | ~30-50 MB RAM | ~150-200 MB RAM |
| **Actualitzacions** | apk upgrade | apt upgrade |
| **Millor per** | Producció lleugera | Desenvolupament/Familiaritat |

### 🎯 Recomendació per a aquest projecte:

**Alpine** és la millor opció si:
- ✅ Vols màxima eficiència de recursos
- ✅ Tens experiència amb Linux
- ✅ Vols múltiples LXCs al mateix servidor
- ✅ Prioritzes velocitat i consum mínim

**Ubuntu** és millor si:
- ✅ Ets nou amb Linux/Docker
- ✅ Necessites més documentació i tutorials
- ✅ Vols eines més familiars (apt, bash)
- ✅ Prioritzes facilitat sobre eficiència

### 💰 Estalvi de recursos amb Alpine:

Si tens un servidor Proxmox amb 16 GB RAM:
- **Amb Ubuntu**: ~8 LXCs (2 GB cadascun)
- **Amb Alpine**: ~15-20 LXCs (512 MB - 1 GB cadascun)

Per a aquesta aplicació Node.js simple, **Alpine és més que suficient i estalviarà molts recursos**.

## 🆘 Troubleshooting

### Docker no funciona dins del LXC:
```bash
# Verificar que nesting està activat (des de Proxmox):
pct config 100 | grep features

# Si no està activat:
pct set 100 -features nesting=1,keyctl=1
pct reboot 100
```

### Port 3000 no accessible:
```bash
# Verificar que el contenidor està executant-se
docker-compose ps

# Verificar ports
netstat -tulpn | grep 3000

# Revisar firewall
ufw status
```

### Problemes amb SQLite:
```bash
# Verificar permisos del directori data
ls -la data/

# Donar permisos si cal
chmod 755 data/
```

### Problemes específics d'Alpine:

**Docker no inicia:**
```bash
# Verificar que Docker està habilitat
rc-status

# Si no està en el boot:
rc-update add docker boot
service docker start
```

**Command not found (bash, etc.):**
```bash
# Alpine usa 'ash' per defecte, instal·la bash si cal
apk add bash

# O usa 'sh' en lloc de 'bash' als scripts
sh deploy.sh start
```

**firewall/ufw no disponible:**
```bash
# Alpine usa iptables directament
# Veure regles:
iptables -L

# Permetre port:
iptables -A INPUT -p tcp --dport 3000 -j ACCEPT
/etc/init.d/iptables save
```
