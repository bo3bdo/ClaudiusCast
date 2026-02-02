#!/bin/bash
set -euo pipefail
IFS=$'\n\t'

# ==========================================
# 🎨 UI CONFIGURATION & WELCOME SCREEN
# ==========================================
clear

# Small ASCII Art Logo (Standard Font)
cat << "EOF"

██╗ ██████╗ ███████╗ ██████╗
██║ ██╔══██╗██╔════╝ ██╔══██╗
██║ ██║  ██║█████╗   ██████╔╝
██║ ██║  ██║██╔══╝   ██╔══██╗
██║ ██████╔╝███████╗ ██████╔╝
╚═╝ ╚═════╝ ╚══════╝ ╚═════╝

EOF

# Apply Cyan Color and Welcome Message
echo  "============================================================"
echo  "              Welcome to ClaudiusCast"
echo  "============================================================"
echo "" # Reset Color
echo  "Coded by: Ahmed Aldeab (@0xfa7b)"
echo ""
sleep 1.5

# ==========================================
# Configuration
# ==========================================
TEMP_LOGO_PATH="/tmp/loko.png"
LOGO_URL="https://ia601709.us.archive.org/27/items/loko_20250507_202505/loko.png"

# Validate player availability
if ! command -v mpv &> /dev/null; then
  echo -e "[×] Error: Playback engine 'mpv' not found. Please install it."
  exit 1
fi

# Optimize logo handling (Silent)
if [[ ! -f "$TEMP_LOGO_PATH" ]]; then
  curl -fsSL "$LOGO_URL" -o "$TEMP_LOGO_PATH" >/dev/null 2>&1
fi

# ==========================================
# Channel Data
# ==========================================
CHANNEL_NAMES=(
  "beIN SPORTS 1" "beIN SPORTS 2" "beIN SPORTS 3" "beIN SPORTS 4" "beIN SPORTS 5"
  "AD SPORTS 1 HD"
  "STARZ PLAY SPORT 1 HD"
)

CHANNEL_IDS=(
  "15646274440c91be197602"
  "45102979638c789140548"
  "662831764ca62f2ae133c"
  "2510478980cc79fc5a430c"
  "2831349556ef2c39a0d8e7"
  "2062676246845c12d2bae5"
  "756429210a7a58fbd5a65"
)

# ==========================================
# Display Menu
# ==========================================
echo "📺 Available Channels:"
echo "------------------------------------------------------------"
for i in "${!CHANNEL_NAMES[@]}"; do
  printf "  \e[1;35m[%2d] %s\n" "$((i+1))" "${CHANNEL_NAMES[$i]}"
done
echo "------------------------------------------------------------"

# User Prompt
echo "📌 Select channel index:"
read -r CHOICE
INDEX=$((CHOICE-1))

# Validation
if [[ -z "${CHANNEL_IDS[$INDEX]:-}" ]]; then
  echo "[×] Invalid selection. Terminating."
  exit 1
fi

SELECTED_NAME="${CHANNEL_NAMES[$INDEX]}"
SELECTED_ID="${CHANNEL_IDS[$INDEX]}"

# ==========================================
# Cinematic Loading Effect
# ==========================================
echo ""
echo "[*] Initializing connection to Vavoo server..."
sleep 0.6
echo  "[*] Sending handshake request..."
sleep 0.6
echo  "[*] Bypassing security layers..."
sleep 0.8
echo  "[*] Extracting stream tokens..."
sleep 0.8
echo  "[*] Sending fake authentication response..."
sleep 0.8
echo  "[*] Retrieving final streaming link..."
sleep 0.5
echo  "\e[1;32m[*] Launching stream in mpv player!"
sleep 0.2

# ==========================================
# API Request (Smart Mode: Try Headers, then Fallback)
# ==========================================
API_URL="https://vavoo.to/mediahubmx-resolve.json"

JSON_DATA=$(cat <<EOF
{
  "language": "en",
  "region": "LY",
  "url": "https://vavoo.to/vavoo-iptv/play/$SELECTED_ID",
  "clientVersion": "3.0.2"
}
EOF
)

# Try 1: With Signature & Headers
HEADERS_SECURE=(
  -H "Host: vavoo.to"
  -H "Content-Type: application/json; charset=utf-8"
  -H "mediahubmx-signature: eyJkYXRhIjoie1widGltZVwiOjE3Njk5NzUxOTY4MTUsXCJ2YWxpZFVudGlsXCI6MTc2OTk3NjMwMDAwMCxcInVzZXJcIjpcIkErcUdTVWlHZjF3eUFQd2g2dUFKTm9wNjZobXdoZnpOQzhaUzVJUVJ1SVU9XCIsXCJzdGF0dXNcIjpcImd1ZXN0XCIsXCJ2ZXJpZmllZFwiOmZhbHNlLFwiaXBzXCI6W1wiMTAyLjM4LjguMTFcIl0sXCJhcHBcIjp7XCJuYW1lXCI6XCJMb2trZVwiLFwidmVyc2lvblwiOlwiMS4wLjRcIixcInBsYXRmb3JtXCI6XCJpb3NcIixcIm9rXCI6dHJ1ZX19Iiwic2lnbmF0dXJlIjoiQ0tvZDZVSVBhUUFuOEpRbXc3bGhTTk9lT0MvbHBwMFEyQUl1RlF5REt0U3lQZ2hDWnhSK2VhbTI5d2FGWm1DZUZsRW0wT3NHekVCU2owREdMODlVQWFKYUhGWmlZZU5JQ1dPc2dmc0NQMUNZUEk0eU80WU1YY211andWbXM2R1NvSDNOUzdJV0JQRERJQnFaaE9TazQ0WTJtMHBvRDdEUTd6NUl4Sm1hQlZrPSJ9"
)

# Try 2: Fallback Headers (Minimal)
HEADERS_FALLBACK=(
  -H "Content-Type: application/json; charset=utf-8"
)

# --- Attempt 1 (Secure) ---
RESPONSE=$(curl -s "${HEADERS_SECURE[@]}" --data-binary "$JSON_DATA" "$API_URL")
STREAM_URL=$(echo "$RESPONSE" | jq -r 'if type=="array" then .[0].url else .url end' 2>/dev/null)

# --- Attempt 2 (Fallback) if URL is null or empty ---
if [[ -z "$STREAM_URL" || "$STREAM_URL" == "null" ]]; then
    # echo -e "\e[33m[!] Primary method failed, trying fallback..."
    RESPONSE=$(curl -s "${HEADERS_FALLBACK[@]}" --data-binary "$JSON_DATA" "$API_URL")
    STREAM_URL=$(echo "$RESPONSE" | jq -r 'if type=="array" then .[0].url else .url end' 2>/dev/null)
fi

if [[ -z "$STREAM_URL" || "$STREAM_URL" == "null" ]]; then
  echo -e "\e[1;31m[×] No valid media source detected. Exiting."
  exit 1
fi

# ==========================================
# Playback
# ==========================================
echo  "[▶] Now Playing: $SELECTED_NAME"
echo ""

mpv --no-terminal --force-window=yes \
  --title="ClaudiusCast | $SELECTED_NAME" \
  --quiet --fs=no --cache=yes --cache-secs=10 --hr-seek=yes \
  --input-conf=/dev/null --osd-level=1 --framedrop=vo \
  --image-display-duration=inf --loop=inf \
  --vf="lavfi=[movie=$TEMP_LOGO_PATH,scale=70:-1:flags=bilinear,format=rgba,colorchannelmixer=aa=0.5[logo];[in][logo]overlay=10:H-h-10]" \
  "$STREAM_URL"

echo "[✓] Session ended. Goodbye!"
