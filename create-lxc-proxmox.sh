#!/bin/bash

# Script per crear LXC Alpine optimitzat per a l'aplicació
# Executar des del node de Proxmox (no dins del LXC)

set -e

echo "==================================="
echo "  Creació LXC Alpine - Departament"
echo "==================================="
echo ""

# Configuració
CTID=${1:-100}  # ID del container (per defecte 100)
HOSTNAME="departament-app"
PASSWORD="changeme"  # CANVIA AIXÒ!
MEMORY=1024  # MB
SWAP=512     # MB
CORES=1
DISK=8       # GB

# Buscar templates Alpine disponibles
echo "Buscant templates Alpine disponibles..."
AVAILABLE_TEMPLATES=$(pveam list local | grep alpine | awk '{print $1}' || true)

if [ -z "$AVAILABLE_TEMPLATES" ]; then
    echo ""
    echo "⚠️  No s'han trobat templates Alpine locals."
    echo ""
    echo "Templates Alpine disponibles per descarregar:"
    pveam available | grep alpine | head -10
    echo ""
    read -p "Vols descarregar l'últim template Alpine? (y/n) " -n 1 -r
    echo ""
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # Obtenir l'últim template Alpine disponible
        TEMPLATE=$(pveam available | grep "alpine.*amd64" | grep -v "edge" | tail -1 | awk '{print $2}')
        echo "Descarregant: $TEMPLATE"
        pveam download local $TEMPLATE
        TEMPLATE="local:vztmpl/$TEMPLATE"
    else
        echo "Cancel·lat. Descarrega manualment un template amb:"
        echo "  pveam update"
        echo "  pveam available | grep alpine"
        echo "  pveam download local <template-name>"
        exit 1
    fi
else
    # Usar el primer template Alpine trobat
    TEMPLATE=$(echo "$AVAILABLE_TEMPLATES" | head -1)
    echo "✓ Usant template: $TEMPLATE"
fi

echo ""
echo "Creant LXC amb les següents característiques:"
echo "  - CT ID: $CTID"
echo "  - Hostname: $HOSTNAME"
echo "  - RAM: ${MEMORY}MB (Swap: ${SWAP}MB)"
echo "  - CPU: $CORES core(s)"
echo "  - Disk: ${DISK}GB"
echo "  - Template: $TEMPLATE"
echo ""
read -p "Continuar? (y/n) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancel·lat."
    exit 1
fi

# Crear el container
pct create $CTID $TEMPLATE \
  --hostname $HOSTNAME \
  --password $PASSWORD \
  --memory $MEMORY \
  --swap $SWAP \
  --cores $CORES \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --storage local-lvm \
  --rootfs local-lvm:$DISK \
  --features nesting=1,keyctl=1 \
  --unprivileged 1 \
  --ostype alpine \
  --onboot 1

echo ""
echo "✓ LXC creat correctament!"
echo ""
read -p "Vols iniciar el container ara? (y/n) " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    pct start $CTID
    echo ""
    echo "✓ Container iniciat!"
    echo ""
    echo "Esperant que el container estigui llest..."
    sleep 5
    
    # Obtenir la IP
    IP=$(pct exec $CTID -- hostname -i 2>/dev/null || echo "dhcp")
    
    echo ""
    echo "============================================"
    echo "  Container creat i iniciat!"
    echo "============================================"
    echo ""
    echo "Informació del container:"
    echo "  - ID: $CTID"
    echo "  - Hostname: $HOSTNAME"
    echo "  - IP: $IP"
    echo ""
    echo "Pròxims passos:"
    echo ""
    echo "1. Entrar al container:"
    echo "   pct enter $CTID"
    echo ""
    echo "2. Instal·lar Docker i l'aplicació:"
    echo "   wget https://raw.githubusercontent.com/teu-usuari/repo/main/setup-alpine.sh"
    echo "   sh setup-alpine.sh"
    echo ""
    echo "   O manualment:"
    echo "   apk update && apk add docker docker-cli docker-compose git"
    echo "   rc-update add docker boot && service docker start"
    echo ""
    echo "3. Desplegar l'aplicació:"
    echo "   cd /opt/apps"
    echo "   git clone https://github.com/teu-usuari/departament-informatica.git"
    echo "   cd departament-informatica"
    echo "   docker-compose up -d"
    echo ""
    echo "4. Accedir a l'aplicació:"
    if [ "$IP" != "dhcp" ]; then
        echo "   http://$IP:3000"
    else
        echo "   http://[IP_DEL_LXC]:3000"
    fi
    echo ""
else
    echo ""
    echo "✓ Container creat però no iniciat."
    echo ""
    echo "Per iniciar-lo més tard:"
    echo "  pct start $CTID"
fi

echo ""
echo "Per gestionar el container:"
echo "  pct start $CTID      # Iniciar"
echo "  pct stop $CTID       # Aturar"
echo "  pct enter $CTID      # Entrar"
echo "  pct destroy $CTID    # Eliminar"
echo ""
