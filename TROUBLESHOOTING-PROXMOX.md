# 🔧 Solució: "no such template"

## Pas 1: Llistar templates disponibles

```bash
# A Proxmox, actualitza la llista de templates
pveam update

# Veure templates Alpine disponibles per descarregar
pveam available | grep alpine

# Veure templates ja descarregats localment
pveam list local
```

## Pas 2: Descarregar template Alpine

```bash
# Descarregar l'últim template Alpine estable
# (copia el nom exacte de la comanda anterior)
pveam download local alpine-3.19-default_20231219_amd64.tar.xz

# O descarregar automàticament l'últim:
pveam download local $(pveam available | grep "alpine.*amd64" | grep -v edge | tail -1 | awk '{print $2}')
```

## Pas 3: Verificar que s'ha descarregat

```bash
pveam list local | grep alpine
```

## Pas 4: Crear el LXC manualment

Un cop tens el template, usa el NOM COMPLET que apareix a `pveam list local`:

```bash
# Exemple (substitueix amb el teu template):
TEMPLATE="local:vztmpl/alpine-3.19-default_20231219_amd64.tar.xz"

pct create 100 $TEMPLATE \
  --hostname departament-app \
  --password TU_PASSWORD \
  --memory 1024 \
  --swap 512 \
  --cores 1 \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --storage local-lvm \
  --rootfs local-lvm:8 \
  --features nesting=1,keyctl=1 \
  --unprivileged 1 \
  --ostype alpine \
  --onboot 1
```

## Alternativa: Crear des de la Interfície Web

1. A Proxmox Web UI → Node → **Create CT**
2. **General**:
   - CT ID: `100`
   - Hostname: `departament-app`
   - Password: `[el teu]`
   - Unprivileged container: ✅

3. **Template**:
   - Storage: `local`
   - Template: Selecciona un Alpine (3.18, 3.19, o superior)

4. **Root Disk**:
   - Disk size: `8 GB`

5. **CPU**:
   - Cores: `1`

6. **Memory**:
   - Memory: `1024 MB`
   - Swap: `512 MB`

7. **Network**:
   - Bridge: `vmbr0`
   - IPv4: `DHCP` (o IP estàtica)

8. **DNS**: (deixar per defecte)

9. **Confirm**: Revisar i crear

10. **⚠️ IMPORTANT**: Abans d'iniciar, ves a:
    - **Options** → **Features** → Edit
    - Marca: `nesting=1` i `keyctl=1`
    - Desa els canvis

11. Ara sí, inicia el container

## Solució Ultra-ràpida: Usar Ubuntu en lloc d'Alpine

Si tens problemes amb Alpine, pots usar Ubuntu (també és lleuger):

```bash
# Descarregar template Ubuntu
pveam download local ubuntu-22.04-standard_22.04-1_amd64.tar.zst

# Crear LXC amb Ubuntu
pct create 100 local:vztmpl/ubuntu-22.04-standard_22.04-1_amd64.tar.zst \
  --hostname departament-app \
  --password TU_PASSWORD \
  --memory 2048 \
  --cores 2 \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --storage local-lvm \
  --rootfs local-lvm:20 \
  --features nesting=1,keyctl=1 \
  --unprivileged 1 \
  --onboot 1

# Iniciar
pct start 100

# Entrar
pct enter 100

# Instal·lar Docker (Ubuntu)
curl -fsSL https://get.docker.com -o get-docker.sh && sh get-docker.sh
apt install docker-compose -y
```

## Script de Creació Simplificat

Guarda això com `crear-lxc-simple.sh`:

```bash
#!/bin/bash
# Script simplificat que usa el primer template disponible

CTID=${1:-100}

# Buscar qualsevol template Alpine o Ubuntu
TEMPLATE=$(pveam list local | grep -E "alpine|ubuntu" | head -1 | awk '{print $1}')

if [ -z "$TEMPLATE" ]; then
    echo "ERROR: No hi ha templates. Descarrega'n un:"
    echo "  pveam update"
    echo "  pveam download local alpine-3.19-default_20231219_amd64.tar.xz"
    exit 1
fi

echo "Usant template: $TEMPLATE"

# Detectar si és Alpine o Ubuntu
if echo "$TEMPLATE" | grep -q "alpine"; then
    OSTYPE="alpine"
    MEMORY=1024
    DISK=8
else
    OSTYPE="unmanaged"
    MEMORY=2048
    DISK=20
fi

pct create $CTID $TEMPLATE \
  --hostname departament-app \
  --password changeme \
  --memory $MEMORY \
  --cores 1 \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --storage local-lvm \
  --rootfs local-lvm:$DISK \
  --features nesting=1,keyctl=1 \
  --unprivileged 1 \
  --ostype $OSTYPE \
  --onboot 1

echo "✓ LXC $CTID creat!"
echo "Inicia'l amb: pct start $CTID"
```

Executa'l:
```bash
chmod +x crear-lxc-simple.sh
./crear-lxc-simple.sh 100
```

## Comandes Útils de Proxmox

```bash
# Actualitzar llista de templates
pveam update

# Veure tots els templates disponibles
pveam available

# Descarregar template
pveam download local <TEMPLATE_NAME>

# Llistar templates locals
pveam list local

# Eliminar template
pveam remove <TEMPLATE_NAME>

# Gestió de containers
pct list              # Llistar tots els LXCs
pct start 100         # Iniciar
pct stop 100          # Aturar
pct enter 100         # Entrar
pct destroy 100       # Eliminar
pct config 100        # Veure configuració
```

## Si tot falla: Crear via Web UI

És més fàcil i visual. Només recorda activar **nesting** i **keyctl** a les Features després de crear-lo!
