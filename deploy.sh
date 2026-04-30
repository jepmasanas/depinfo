#!/bin/sh

# Script de desplegament ràpid per Departament Informàtica
# Compatible amb bash (Ubuntu) i sh/ash (Alpine)
# Ús: sh deploy.sh [start|stop|restart|logs|backup]

set -e

PROJECT_DIR="/opt/apps/departament-informatica"
BACKUP_DIR="/backup/departament"

# Colors per output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Funcions
start_app() {
    echo -e "${GREEN}Iniciant l'aplicació...${NC}"
    cd "$PROJECT_DIR"
    docker-compose up -d
    echo -e "${GREEN}✓ Aplicació iniciada!${NC}"
    # Compatible amb Alpine i Ubuntu
    if command -v hostname >/dev/null 2>&1; then
        IP=$(hostname -I 2>/dev/null | awk '{print $1}' || hostname -i 2>/dev/null | awk '{print $1}')
        [ -n "$IP" ] && echo -e "${GREEN}Disponible a: http://$IP:3000${NC}"
    fi
}

stop_app() {
    echo -e "${YELLOW}Aturant l'aplicació...${NC}"
    cd "$PROJECT_DIR"
    docker-compose down
    echo -e "${GREEN}✓ Aplicació aturada${NC}"
}

restart_app() {
    echo -e "${YELLOW}Reiniciant l'aplicació...${NC}"
    cd "$PROJECT_DIR"
    docker-compose restart
    echo -e "${GREEN}✓ Aplicació reiniciada${NC}"
}

show_logs() {
    cd "$PROJECT_DIR"
    docker-compose logs -f --tail=100
}

backup_db() {
    echo -e "${YELLOW}Creant backup de la base de dades...${NC}"
    mkdir -p "$BACKUP_DIR"
    BACKUP_FILE="$BACKUP_DIR/backup-$(date +%Y%m%d-%H%M%S).db"
    
    cd "$PROJECT_DIR"
    if [ -f "data/departament.db" ]; then
        cp data/departament.db "$BACKUP_FILE"
        echo -e "${GREEN}✓ Backup creat: $BACKUP_FILE${NC}"
        
        # Mantenir només els últims 7 backups
        cd "$BACKUP_DIR"
        ls -t backup-*.db | tail -n +8 | xargs -r rm
        echo -e "${GREEN}✓ Backups antics netejats${NC}"
    else
        echo -e "${RED}✗ No s'ha trobat la base de dades${NC}"
        exit 1
    fi
}

rebuild_app() {
    echo -e "${YELLOW}Reconstruint l'aplicació...${NC}"
    cd "$PROJECT_DIR"
    docker-compose down
    docker-compose build --no-cache
    docker-compose up -d
    echo -e "${GREEN}✓ Aplicació reconstruïda i iniciada${NC}"
}

show_status() {
    echo -e "${GREEN}Estat de l'aplicació:${NC}"
    cd "$PROJECT_DIR"
    docker-compose ps
    echo ""
    docker stats --no-stream
}

update_app() {
    echo -e "${YELLOW}Actualitzant l'aplicació des de Git...${NC}"
    cd "$PROJECT_DIR"
    
    # Backup abans d'actualitzar
    backup_db
    
    # Pull dels canvis
    git pull
    
    # Reconstruir i reiniciar
    docker-compose up -d --build
    
    echo -e "${GREEN}✓ Aplicació actualitzada${NC}"
}

# Menu principal
case "$1" in
    start)
        start_app
        ;;
    stop)
        stop_app
        ;;
    restart)
        restart_app
        ;;
    logs)
        show_logs
        ;;
    backup)
        backup_db
        ;;
    rebuild)
        rebuild_app
        ;;
    status)
        show_status
        ;;
    update)
        update_app
        ;;
    *)
        echo "Ús: $0 {start|stop|restart|logs|backup|rebuild|status|update}"
        echo ""
        echo "Comandes disponibles:"
        echo "  start    - Iniciar l'aplicació"
        echo "  stop     - Aturar l'aplicació"
        echo "  restart  - Reiniciar l'aplicació"
        echo "  logs     - Mostrar logs en temps real"
        echo "  backup   - Crear backup de la base de dades"
        echo "  rebuild  - Reconstruir i reiniciar l'aplicació"
        echo "  status   - Mostrar estat i recursos"
        echo "  update   - Actualitzar des de Git i reiniciar"
        exit 1
        ;;
esac
