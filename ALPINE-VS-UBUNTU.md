# 📋 Cheat Sheet: Alpine vs Ubuntu

## Gestió de Paquets

| Tasca | Alpine (apk) | Ubuntu (apt) |
|-------|--------------|--------------|
| Actualitzar llista | `apk update` | `apt update` |
| Actualitzar sistema | `apk upgrade` | `apt upgrade -y` |
| Instal·lar paquet | `apk add docker` | `apt install docker -y` |
| Desinstal·lar | `apk del docker` | `apt remove docker` |
| Cercar paquet | `apk search docker` | `apt search docker` |
| Llistar instal·lats | `apk list --installed` | `apt list --installed` |
| Info del paquet | `apk info docker` | `apt show docker` |
| Neteja | `apk cache clean` | `apt autoremove && apt clean` |

## Gestió de Serveis

| Tasca | Alpine (OpenRC) | Ubuntu (systemd) |
|-------|-----------------|------------------|
| Iniciar servei | `service docker start` | `systemctl start docker` |
| Aturar servei | `service docker stop` | `systemctl stop docker` |
| Reiniciar servei | `service docker restart` | `systemctl restart docker` |
| Estat del servei | `service docker status` | `systemctl status docker` |
| Habilitar a l'arrencada | `rc-update add docker boot` | `systemctl enable docker` |
| Deshabilitar | `rc-update del docker boot` | `systemctl disable docker` |
| Llistar serveis | `rc-status` | `systemctl list-units` |

## Shell i Comandes

| Tasca | Alpine | Ubuntu |
|-------|--------|--------|
| Shell per defecte | `ash` (o sh) | `bash` |
| Instal·lar bash | `apk add bash` | (ja instal·lat) |
| Editor de text | `vi` (o `apk add nano`) | `nano` o `vi` |
| Canviar shell | `chsh -s /bin/bash` | `chsh -s /bin/bash` |

## Firewall

| Tasca | Alpine (iptables) | Ubuntu (ufw) |
|-------|-------------------|--------------|
| Permetre port | `iptables -A INPUT -p tcp --dport 3000 -j ACCEPT` | `ufw allow 3000/tcp` |
| Llistar regles | `iptables -L` | `ufw status` |
| Guardar regles | `/etc/init.d/iptables save` | (automàtic) |
| Habilitar | `rc-update add iptables boot` | `ufw enable` |
| Deshabilitar | `rc-update del iptables boot` | `ufw disable` |

## Sistema d'Arxius

| Tasca | Alpine | Ubuntu |
|-------|--------|--------|
| Espai en disc | `df -h` | `df -h` |
| Ús de directori | `du -sh /opt/apps` | `du -sh /opt/apps` |
| Trobar fitxers | `find / -name "*.db"` | `find / -name "*.db"` |

## Xarxa

| Tasca | Alpine | Ubuntu |
|-------|--------|--------|
| Configuració de xarxa | `/etc/network/interfaces` | `/etc/netplan/*.yaml` |
| Reiniciar xarxa | `service networking restart` | `netplan apply` |
| IP del sistema | `ip addr` o `hostname -i` | `ip addr` o `hostname -I` |
| Ports oberts | `netstat -tulpn` | `netstat -tulpn` o `ss -tulpn` |

## Usuaris i Grups

| Tasca | Alpine | Ubuntu |
|-------|--------|--------|
| Afegir usuari | `adduser username` | `adduser username` |
| Afegir al grup | `addgroup username docker` | `usermod -aG docker username` |
| Canviar password | `passwd username` | `passwd username` |

## Docker Específic

| Tasca | Alpine | Ubuntu |
|-------|--------|--------|
| Instal·lar Docker | `apk add docker docker-cli docker-compose` | `curl -fsSL get.docker.com \| sh` |
| Iniciar Docker | `service docker start` | `systemctl start docker` |
| Auto-inici | `rc-update add docker boot` | `systemctl enable docker` |

## Scripts i Compatibilitat

### Shebang
```bash
# Alpine (més compatible)
#!/bin/sh

# Ubuntu (bash específic)
#!/bin/bash
```

### Funcions
```bash
# Alpine compatible (sh/ash)
function_name() {
    echo "Hola"
}

# Ubuntu (bash)
function function_name() {
    echo "Hola"
}
```

### Comandes
```bash
# Alpine no té aquestes per defecte:
apk add bash          # bash
apk add nano          # nano editor
apk add curl          # curl
apk add htop          # htop
apk add git           # git

# Ubuntu les té totes per defecte
```

## Consells de Migració

### Si véns d'Ubuntu a Alpine:

1. **Canvia `apt` per `apk`**:
   ```bash
   apt install X  →  apk add X
   ```

2. **Canvia `systemctl` per `service` i `rc-update`**:
   ```bash
   systemctl start X     →  service X start
   systemctl enable X    →  rc-update add X boot
   ```

3. **Usa `sh` en lloc de `bash`** (o instal·la bash):
   ```bash
   bash script.sh  →  sh script.sh
   ```

4. **Iptables en lloc d'UFW**:
   ```bash
   ufw allow 3000  →  iptables -A INPUT -p tcp --dport 3000 -j ACCEPT
   ```

## Exemples Comuns

### Instal·lació Docker
```bash
# Alpine
apk add docker docker-cli docker-compose
rc-update add docker boot
service docker start

# Ubuntu
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
systemctl enable docker
systemctl start docker
```

### Permetre Port en Firewall
```bash
# Alpine
iptables -A INPUT -p tcp --dport 3000 -j ACCEPT
/etc/init.d/iptables save

# Ubuntu
ufw allow 3000/tcp
```

### Actualitzar Tot el Sistema
```bash
# Alpine
apk update && apk upgrade

# Ubuntu
apt update && apt upgrade -y
```

---

**Recorda**: Alpine és més lleuger però requereix una mica més de coneixement. Ubuntu és més fàcil però consumeix més recursos.
