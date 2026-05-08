#!/bin/bash

# Description:   Interactive systemd service unit generator
# Author:        k1llm3sixy (https://github.com/k1llm3sixy)
# License:       MIT
#
# Usage:         sudo ./sysds-creator.sh

NC='\e[0m'
RED='\e[1;31m'
GREEN='\e[1;32m'
BOLD='\e[1m'
CYAN='\e[1;36m'
YELLOW='\e[1;33m'

S_NAME=""
S_DESCRIPTION=""
S_FILE=""
WORK_DIR=""
BIN_PATH=""

if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}[!] Restart with sudo!${NC}"
    exit 1
fi

read_name() {
    read -p "$(echo -e "${BOLD}${CYAN}[?]${NC} Service name : ")" S_NAME
    S_FILE="/etc/systemd/system/$S_NAME.service"
}

read_description() {
    read -p "$(echo -e "${BOLD}${CYAN}[?]${NC} Service description: ")" S_DESCRIPTION
}

read_work_dir() {
    read -p "$(echo -e "${BOLD}${YELLOW}[>]${NC} Working directory: ")" WORK_DIR
}

read_bin_path() {
    read -p "$(echo -e "${BOLD}${YELLOW}[>]${NC} Binary path: ")" BIN_PATH
    
    if [[ ! -f "$BIN_PATH" ]]; then
        echo -e "${RED}[!] File '$BIN_PATH' not found!${NC}"
        exit 1
    fi
    
    if [[ ! -x "$BIN_PATH" ]]; then
        echo -e "${RED}[!] File '$BIN_PATH' is not executable!${NC}"
        echo -e "${YELLOW}[*] Try: chmod +x $BIN_PATH${NC}"
        exit 1
    fi
}

service_exists() {
    [[ -f $S_FILE ]]
}

confirm_overwrite() {
    echo -e "${YELLOW}${BOLD}[!]${NC} Warning: ${CYAN}$S_NAME.service${NC} already exists!"
    read -p "$(echo -e "${BOLD}Overwrite it? [y/N]: ${NC}")" OVERWRITE
    
    if [[ ! "$OVERWRITE" =~ ^[yY]$ ]]; then
        echo -e "${RED}Operation cancelled${NC}"
        exit 1
    fi
}

write_service() {
    cat > "$S_FILE" << EOF
[Unit]
Description=$S_DESCRIPTION
After=network.target

[Service]
WorkingDirectory=$WORK_DIR
ExecStart=$BIN_PATH
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
}

apply_sysd() {
    systemctl daemon-reload && systemctl enable --now "$S_NAME.service"
}

read_name
if service_exists; then
    confirm_overwrite
fi

read_description
read_work_dir
read_bin_path

echo -e "\n${GREEN}${BOLD}[*]${NC} Creating ${CYAN}$S_FILE${NC}..."
write_service

echo -e "${GREEN}${BOLD}[*]${NC} Service successfully created!"
echo -e "${GREEN}${BOLD}[^]${NC} Reloading daemon and enabling ${CYAN}$S_NAME${NC}..."

apply_sysd

echo -e "${GREEN} Service ($S_NAME) started!"

exit 0


