#!/bin/bash

# Script d'instal·lació inicial per LXC a Proxmox
# Executar com a root dins del LXC

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════════════${NC}"
echo -e "${BLUE}  Instal·lació de Docker i configuració LXC${NC}"
echo -e "${BLUE}  Departament Informàtica App${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════${NC}"
echo ""

# Verificar que s'executa com a root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Aquest script s'ha d'executar com a root${NC}"
    exit 1
fi

# 1. Actualitzar sistema
echo -e "${YELLOW}[1/6] Actualitzant el sistema...${NC}"
apt update && apt upgrade -y

# 2. Instal·lar Docker
echo -e "${YELLOW}[2/6] Instal·lant Docker...${NC}"
if ! command -v docker &> /dev/null; then
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    rm get-docker.sh
    echo -e "${GREEN}✓ Docker instal·lat${NC}"
else
    echo -e "${GREEN}✓ Docker ja està instal·lat${NC}"
fi

# 3. Instal·lar docker-compose
echo -e "${YELLOW}[3/6] Instal·lant Docker Compose...${NC}"
if ! command -v docker-compose &> /dev/null; then
    apt install docker-compose -y
    echo -e "${GREEN}✓ Docker Compose instal·lat${NC}"
else
    echo -e "${GREEN}✓ Docker Compose ja està instal·lat${NC}"
fi

# 4. Instal·lar utilitats
echo -e "${YELLOW}[4/6] Instal·lant utilitats...${NC}"
apt install -y git curl wget htop nano ufw net-tools

# 5. Configurar firewall (UFW)
echo -e "${YELLOW}[5/6] Configurant firewall...${NC}"
ufw --force enable
ufw allow 22/tcp comment "SSH"
ufw allow 80/tcp comment "HTTP"
ufw allow 443/tcp comment "HTTPS"
ufw allow 3000/tcp comment "Node.js App"
echo -e "${GREEN}✓ Firewall configurat${NC}"

# 6. Crear estructura de directoris
echo -e "${YELLOW}[6/6] Creant estructura de directoris...${NC}"
mkdir -p /opt/apps
mkdir -p /backup/departament
echo -e "${GREEN}✓ Directoris creats${NC}"

# Mostrar versions
echo ""
echo -e "${GREEN}═══════════════════════════════════════════════${NC}"
echo -e "${GREEN}  Instal·lació completada!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════${NC}"
echo ""
echo -e "Versions instal·lades:"
echo -e "  Docker: $(docker --version)"
echo -e "  Docker Compose: $(docker-compose --version)"
echo ""
echo -e "${YELLOW}Pròxims passos:${NC}"
echo -e "  1. Transferir els fitxers de l'aplicació a /opt/apps/"
echo -e "  2. cd /opt/apps/departament-informatica"
echo -e "  3. docker-compose up -d"
echo -e "  4. Accedir a http://$(hostname -I | awk '{print $1}'):3000"
echo ""
echo -e "${BLUE}Per gestionar l'aplicació, utilitza:${NC}"
echo -e "  ./deploy.sh start|stop|restart|logs|backup|status"
echo ""
