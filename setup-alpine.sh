#!/bin/sh

# Script d'instal·lació per Alpine Linux LXC
# Executar com a root dins del LXC Alpine

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════════════${NC}"
echo -e "${BLUE}  Instal·lació Docker en Alpine Linux LXC${NC}"
echo -e "${BLUE}  Departament Informàtica App${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════${NC}"
echo ""

# Verificar que s'executa com a root
if [ "$(id -u)" -ne 0 ]; then 
    echo -e "${RED}Aquest script s'ha d'executar com a root${NC}"
    exit 1
fi

# 1. Actualitzar repositoris
echo -e "${YELLOW}[1/6] Actualitzant repositoris...${NC}"
apk update
apk upgrade

# 2. Instal·lar Docker
echo -e "${YELLOW}[2/6] Instal·lant Docker...${NC}"
apk add docker docker-cli docker-compose

# Habilitar i iniciar Docker
rc-update add docker boot
service docker start

echo -e "${GREEN}✓ Docker instal·lat i iniciat${NC}"

# 3. Instal·lar utilitats
echo -e "${YELLOW}[3/6] Instal·lant utilitats...${NC}"
apk add git curl wget bash nano htop iptables ip6tables

# 4. Configurar firewall (opcional en Alpine)
echo -e "${YELLOW}[4/6] Configurant iptables...${NC}"
# Instal·lar iptables persistent
apk add iptables-openrc

# Permetre connexions SSH, HTTP, HTTPS i Node.js
iptables -A INPUT -p tcp --dport 22 -j ACCEPT
iptables -A INPUT -p tcp --dport 80 -j ACCEPT
iptables -A INPUT -p tcp --dport 443 -j ACCEPT
iptables -A INPUT -p tcp --dport 3000 -j ACCEPT
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# Guardar regles
/etc/init.d/iptables save
rc-update add iptables boot

echo -e "${GREEN}✓ Firewall configurat${NC}"

# 5. Crear estructura de directoris
echo -e "${YELLOW}[5/6] Creant estructura de directoris...${NC}"
mkdir -p /opt/apps
mkdir -p /backup/departament
echo -e "${GREEN}✓ Directoris creats${NC}"

# 6. Configurar bash com a shell per defecte (opcional)
echo -e "${YELLOW}[6/6] Configurant shell...${NC}"
# Canviar a bash si es vol
# sed -i 's|/bin/ash|/bin/bash|g' /etc/passwd

# Mostrar versions
echo ""
echo -e "${GREEN}═══════════════════════════════════════════════${NC}"
echo -e "${GREEN}  Instal·lació completada!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════${NC}"
echo ""
echo -e "Versions instal·lades:"
docker --version
docker-compose --version
echo ""
echo -e "${BLUE}Informació del sistema:${NC}"
echo -e "  OS: Alpine Linux $(cat /etc/alpine-release)"
echo -e "  Memòria: $(free -h | awk '/^Mem:/ {print $2}')"
echo -e "  Disk: $(df -h / | awk 'NR==2 {print $2}')"
echo ""
echo -e "${YELLOW}Pròxims passos:${NC}"
echo -e "  1. Transferir els fitxers de l'aplicació a /opt/apps/"
echo -e "  2. cd /opt/apps/departament-informatica"
echo -e "  3. docker-compose up -d"
echo -e "  4. Accedir a http://\$(hostname -i):3000"
echo ""
echo -e "${BLUE}Per gestionar l'aplicació:${NC}"
echo -e "  sh deploy.sh start|stop|restart|logs|backup|status"
echo ""
