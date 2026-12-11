#!/bin/bash

# ============================================================
#   Script d'installation : Cisco Packet Tracer 9.0.1
#   Compatible : Kali Linux (2024/2025/2026)
#   Remplace une éventuelle version 9.0.0 déjà installée
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

clear
echo -e "${CYAN}${BOLD}"
echo "╔══════════════════════════════════════════════════════╗"
echo "║        Installation Cisco Packet Tracer 9.0.1         ║"
echo "║              Kali Linux - Script Auto                 ║"
echo "╚══════════════════════════════════════════════════════╝"
echo -e "${NC}"

if [ "$EUID" -eq 0 ]; then
    echo -e "${RED}[ERREUR] Ne lance pas ce script en root.${NC}"
    echo -e "${YELLOW}Utilise : bash install_packet_tracer_901.sh${NC}"
    exit 1
fi

USER_NAME=$(whoami)
echo -e "${GREEN}[INFO] Utilisateur : $USER_NAME${NC}"

# ============================================================
# ÉTAPE 0 : Désinstaller l'ancienne version (9.0.0) si présente
# ============================================================
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}[ÉTAPE 0/7] Vérification d'une ancienne version...${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if dpkg -l | grep -qi "ciscopackettracer"; then
    echo -e "${YELLOW}[INFO] Une version existante a été détectée, suppression...${NC}"
    sudo dpkg -r ciscopackettracer 2>/dev/null
    sudo dpkg --purge ciscopackettracer 2>/dev/null
    sudo rm -rf /opt/pt /opt/pt-extracted
    echo -e "${GREEN}[✓] Ancienne version supprimée.${NC}"
else
    echo -e "${YELLOW}[INFO] Aucune version existante détectée.${NC}"
fi

# ============================================================
# ÉTAPE 1 : Chercher le fichier .deb de la version 9.0.1
# ============================================================
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}[ÉTAPE 1/7] Recherche du fichier .deb (901)...${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

DEB_FILE=$(find ~/Downloads ~/Desktop /tmp -iname "*901*.deb" -o -iname "*CiscoPacketTracer_901*" 2>/dev/null | head -1)

if [ -z "$DEB_FILE" ]; then
    echo -e "\n${RED}[ERREUR] Fichier CiscoPacketTracer_901*.deb introuvable !${NC}"
    echo -e "${YELLOW}"
    echo "  Télécharge-le depuis ton Google Drive (CiscoPacketTracer_901_Ubuntu_64bit.deb)"
    echo "  et place-le dans ~/Downloads, puis relance ce script."
    echo -e "${NC}"
    exit 1
fi

echo -e "${GREEN}[INFO] Fichier trouvé : $DEB_FILE${NC}"
echo ""
echo -e "${YELLOW}Prêt à installer Cisco Packet Tracer 9.0.1. Continuer ? (o/n)${NC}"
read -p "> " CONFIRM
if [[ "$CONFIRM" != "o" && "$CONFIRM" != "O" ]]; then
    echo "Installation annulée."
    exit 0
fi

# ============================================================
# ÉTAPE 2 : Mise à jour du système
# ============================================================
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}[ÉTAPE 2/7] Mise à jour du système...${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
sudo apt update -y
echo -e "${GREEN}[✓] Système mis à jour.${NC}"

# ============================================================
# ÉTAPE 3 : Dépendances de base
# ============================================================
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}[ÉTAPE 3/7] Installation des dépendances...${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
sudo apt install -y \
    libxcb-icccm4 \
    libxcb-image0 \
    libxcb-keysyms1 \
    libxcb-render-util0 \
    libxcb-xinerama0 \
    libxcb-xkb1 \
    libxkbcommon-x11-0 \
    libpcre2-dev \
    fuse2fs \
    equivs
echo -e "${GREEN}[✓] Dépendances installées.${NC}"

# ============================================================
# ÉTAPE 4 : Créer un faux paquet libfuse2 (si besoin)
# ============================================================
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}[ÉTAPE 4/7] Vérification libfuse2 (workaround)...${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if dpkg -l | grep -q "^ii.*libfuse2"; then
    echo -e "${YELLOW}[INFO] libfuse2 déjà installé, on passe.${NC}"
else
    cat <<EOF > /tmp/libfuse2-fake.control
Section: misc
Priority: optional
Standards-Version: 3.9.2
Package: libfuse2
Version: 2.9.9
Description: fake libfuse2 for Packet Tracer compatibility
EOF
    cd /tmp && equivs-build libfuse2-fake.control > /dev/null 2>&1
    sudo dpkg -i /tmp/libfuse2_2.9.9_all.deb
    echo -e "${GREEN}[✓] Paquet libfuse2 créé et installé.${NC}"
fi

# ============================================================
# ÉTAPE 5 : Installer Packet Tracer 9.0.1
# ============================================================
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}[ÉTAPE 5/7] Installation de Cisco Packet Tracer 9.0.1...${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
sudo dpkg -i "$DEB_FILE"
sudo apt --fix-broken install -y
echo -e "${GREEN}[✓] Packet Tracer 9.0.1 installé.${NC}"

# ============================================================
# ÉTAPE 6 : Extraire l'AppImage (fix FUSE) si nécessaire
# ============================================================
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}[ÉTAPE 6/7] Extraction AppImage (fix libfuse.so.2)...${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if [ -d "/opt/pt-extracted" ]; then
    echo -e "${YELLOW}[INFO] /opt/pt-extracted existe déjà, on passe.${NC}"
else
    cd /tmp
    /usr/local/bin/packettracer --appimage-extract > /dev/null 2>&1
    if [ -d "/tmp/squashfs-root" ]; then
        sudo mv /tmp/squashfs-root /opt/pt-extracted
        echo -e "${GREEN}[✓] AppImage extraite dans /opt/pt-extracted.${NC}"
    else
        echo -e "${YELLOW}[INFO] Extraction automatique non nécessaire ou déjà faite.${NC}"
    fi
fi
echo -e "${GREEN}[✓] Étape terminée.${NC}"

# ============================================================
# ÉTAPE 7 : Créer un alias et raccourci
# ============================================================
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}[ÉTAPE 7/7] Création du raccourci...${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

sudo tee /usr/local/bin/pt > /dev/null <<'LAUNCHER'
#!/bin/bash
if [ -f "/opt/pt-extracted/AppRun" ]; then
    /opt/pt-extracted/AppRun "$@"
else
    /usr/local/bin/packettracer "$@"
fi
LAUNCHER
sudo chmod +x /usr/local/bin/pt

for RC in ~/.zshrc ~/.bashrc; do
    if [ -f "$RC" ]; then
        if ! grep -q "alias packettracer=" "$RC"; then
            echo "alias packettracer='/usr/local/bin/pt'" >> "$RC"
        fi
    fi
done

cat > ~/Desktop/PacketTracer.desktop <<DESKTOP
[Desktop Entry]
Version=1.0
Type=Application
Name=Cisco Packet Tracer
Comment=Network Simulation Tool
Exec=/usr/local/bin/pt
Icon=/opt/pt/art/app.png
Terminal=false
Categories=Education;Network;
DESKTOP
chmod +x ~/Desktop/PacketTracer.desktop

echo -e "${GREEN}[✓] Raccourci créé : commande 'pt' et icône bureau.${NC}"

# ============================================================
# RÉSUMÉ FINAL
# ============================================================
echo -e "\n${CYAN}${BOLD}"
echo "╔══════════════════════════════════════════════════════╗"
echo "║               Installation Terminée !                ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║  Pour lancer Packet Tracer :                         ║"
echo "║                                                      ║"
echo "║    → Commande :  pt                                  ║"
echo "║    → Ou :        /opt/pt-extracted/AppRun            ║"
echo "║    → Ou :        Double-clic sur le bureau           ║"
echo "║                                                      ║"
echo "║  ⚠️  Connecte-toi avec ton compte Netacad            ║"
echo "║     au premier lancement !                           ║"
echo "╚══════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${YELLOW}Lancer Packet Tracer maintenant ? (o/n)${NC}"
read -p "> " LAUNCH
if [[ "$LAUNCH" == "o" || "$LAUNCH" == "O" ]]; then
    source ~/.zshrc 2>/dev/null
    /usr/local/bin/pt &
fi
