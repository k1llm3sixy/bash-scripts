#! /bin/bash

# Description:   Quick screen area OCR utility for Wayland.
# Author:        k1llm3sixy (https://github.com/k1llm3sixy)
# License:       MIT
#
# Dependencies: grim, slurp, tesseract, wl-clipboard
# Usage:         ./ocr-grab.sh [language] (e.g., ./ocr-grab.sh eng+rus)

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[0;33m'
NC='\033[0m'

TEMP_IMG="/tmp/ocr-grab_screenshot.png"
LANGUAGES=${1:-"eng+rus"}

check_dependencies() {
    local deps=(grim slurp tesseract wl-copy notify-send)
    local failed=0
    
    for cmd in "${dependencies[@]}"; do
        if ! command -v "$cmd" &> /dev/null; then
            echo -e "${RED}[!] '$cmd' is not installed"
            failed=1
        fi
    done
    
    if [ $failed -eq 1 ]; then
        echo "${YELLOW}Please install the missing dependencies and try again${NC}"
        exit 1
    fi
}

capture_screen() {
    echo -e "${BLUE}[1/3]${NC} Select an area on your screen"
    if ! slurp | grim -g - "$TEMP_IMG"; then
        echo -e "${YELLOW}Capture cancelled by user${NC}"
        exit 1
    fi
}

recognize_text() {
    echo -e "${BLUE}[2/3]${NC} Recognizing text (${YELLOW}$LANGUAGES${NC})" >&2
    
    tesseract "$1" stdout -l "$LANGUAGES" 2>/dev/null
}

process() {
    local text="$1"
    echo -e "${BLUE}[3/3]${NC} Processing result..."
    
    if [[ -z "$(echo "$text" | tr -d '[:space:]')" ]]; then
        echo -e "${RED}[!] No text found in the image${NC}"
        notify-send "OCR" "Could not recognize any text"
    else
        echo "$text" | wl-copy
        echo -e "${GREEN}[+] Done. Text copied to clipboard${NC}"
        
        local preview
        preview=$(echo "$text" | head -n 1 | cut -c 1-50)
        notify-send "OCR" "Copied: $preview..."
    fi
}

main() {
    check_dependencies
    capture_screen "$TEMP_IMG"
    
    local result
    result=$(recognize_text "$TEMP_IMG")
    
    process "$result"
    
    rm -f "$TEMP_IMG"
}

main
