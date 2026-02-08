#!/bin/bash
set -euo pipefail
IFS=$'\n\t'

# ==========================================
# Color Definitions
# ==========================================
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
MAGENTA='\033[1;35m'
CYAN='\033[1;36m'
WHITE='\033[1;37m'
RESET='\033[0m'
DIM='\033[2m'
BOLD='\033[1m'

# ==========================================
# Helper Functions (UI)
# ==========================================
print_header()   { echo -e "${CYAN}$*${RESET}"; }
print_success()  { echo -e "${GREEN}[✓] $*${RESET}"; }
print_error()    { echo -e "${RED}[×] $*${RESET}"; }
print_warn()     { echo -e "${YELLOW}[!] $*${RESET}"; }
print_info()     { echo -e "${BLUE}[*] $*${RESET}"; }
print_dim()      { echo -e "${DIM}$*${RESET}"; }

# ==========================================
# Configuration
# ==========================================
TEMP_LOGO_PATH="/tmp/loko.png"
LOGO_URL="https://ia601709.us.archive.org/27/items/loko_20250507_202505/loko.png"
API_URL="https://vavoo.to/mediahubmx-resolve.json"
MAX_RETRIES=3
RETRY_DELAY=5
CURL_TIMEOUT=15
CURL_CONNECT_TIMEOUT=5
LOG_DIR="${HOME}/.claudiuscast"
LOG_FILE="${LOG_DIR}/error.log"

# ==========================================
# Dependency Check
# ==========================================
check_dependencies() {
  local missing=()
  for cmd in curl jq mpv; do
    if ! command -v "$cmd" &>/dev/null; then
      missing+=("$cmd")
    fi
  done
  if [[ ${#missing[@]} -gt 0 ]]; then
    print_error "Missing dependencies: ${missing[*]}"
    echo ""
    if [[ -f /etc/debian_version ]]; then
      print_info "Install with: ${BOLD}sudo apt update && sudo apt install -y ${missing[*]}${RESET}"
    elif command -v brew &>/dev/null; then
      print_info "Install with: ${BOLD}brew install ${missing[*]}${RESET}"
    else
      print_info "Please install: ${missing[*]}"
    fi
    exit 1
  fi
}

# ==========================================
# Input Validation
# ==========================================
validate_input() {
  local input="$1" max="$2"
  if ! [[ "$input" =~ ^[0-9]+$ ]]; then
    print_error "Please enter a valid number."
    return 1
  fi
  if (( input < 1 || input > max )); then
    print_error "Please enter a number between 1 and $max."
    return 1
  fi
  return 0
}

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

# Channel categories for display grouping (index -> category label)
CHANNEL_CATEGORIES=(
  "beIN SPORTS" "beIN SPORTS" "beIN SPORTS" "beIN SPORTS" "beIN SPORTS"
  "AD SPORTS"
  "STARZ PLAY"
)

# ==========================================
# Signal Trap (clean exit)
# ==========================================
cleanup() {
  print_dim "Cleaning up..."
  exit 0
}
trap cleanup SIGINT SIGTERM

# ==========================================
# Logging
# ==========================================
log_error() {
  mkdir -p "$LOG_DIR"
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> "$LOG_FILE"
}

# ==========================================
# Fetch Stream URL (with timeout and error parsing)
# ==========================================
fetch_stream_url() {
  local channel_id="$1"
  local json_data
  json_data=$(cat <<EOF
{
  "language": "en",
  "region": "LY",
  "url": "https://vavoo.to/vavoo-iptv/play/$channel_id",
  "clientVersion": "3.0.2"
}
EOF
)
  local headers_secure=(
    -H "Host: vavoo.to"
    -H "Content-Type: application/json; charset=utf-8"
    -H "mediahubmx-signature: eyJkYXRhIjoie1widGltZVwiOjE3Njk5NzUxOTY4MTUsXCJ2YWxpZFVudGlsXCI6MTc2OTk3NjMwMDAwMCxcInVzZXJcIjpcIkErcUdTVWlHZjF3eUFQd2g2dUFKTm9wNjZobXdoZnpOQzhaUzVJUVJ1SVU9XCIsXCJzdGF0dXNcIjpcImd1ZXN0XCIsXCJ2ZXJpZmllZFwiOmZhbHNlLFwiaXBzXCI6W1wiMTAyLjM4LjguMTFcIl0sXCJhcHBcIjp7XCJuYW1lXCI6XCJMb2trZVwiLFwidmVyc2lvblwiOlwiMS4wLjRcIixcInBsYXRmb3JtXCI6XCJpb3NcIixcIm9rXCI6dHJ1ZX19Iiwic2lnbmF0dXJlIjoiQ0tvZDZVSVBhUUFuOEpRbXc3bGhTTk9lT0MvbHBwMFEyQUl1RlF5REt0U3lQZ2hDWnhSK2VhbTI5d2FGWm1DZUZsRW0wT3NHekVCU2owREdMODlVQWFKYUhGWmlZZU5JQ1dPc2dmc0NQMUNZUEk0eU80WU1YY211andWbXM2R1NvSDNOUzdJV0JQRERJQnFaaE9TazQ0WTJtMHBvRDdEUTd6NUl4Sm1hQlZrPSJ9"
  )
  local headers_fallback=(-H "Content-Type: application/json; charset=utf-8")
  local response
  local url=""

  response=$(curl -s --max-time "$CURL_TIMEOUT" --connect-timeout "$CURL_CONNECT_TIMEOUT" \
    "${headers_secure[@]}" --data-binary "$json_data" "$API_URL" 2>/dev/null) || true
  url=$(echo "$response" | jq -r 'if type=="array" then .[0].url else .url end' 2>/dev/null)

  if [[ -z "$url" || "$url" == "null" ]]; then
    response=$(curl -s --max-time "$CURL_TIMEOUT" --connect-timeout "$CURL_CONNECT_TIMEOUT" \
      "${headers_fallback[@]}" --data-binary "$json_data" "$API_URL" 2>/dev/null) || true
    url=$(echo "$response" | jq -r 'if type=="array" then .[0].url else .url end' 2>/dev/null)
  fi

  # Parse API error message if present
  if [[ -z "$url" || "$url" == "null" ]]; then
    local err_msg
    err_msg=$(echo "$response" | jq -r '.error // .message // .msg // empty' 2>/dev/null)
    if [[ -n "$err_msg" ]]; then
      print_error "API error: $err_msg"
      log_error "API error for channel $channel_id: $err_msg"
    fi
  fi

  # Basic URL validation (http/https)
  if [[ -n "$url" && "$url" != "null" ]]; then
    if [[ "$url" =~ ^https?:// ]]; then
      echo "$url"
      return 0
    fi
    log_error "Invalid URL format: $url"
  fi
  echo ""
}

# ==========================================
# Colored Loading Steps
# ==========================================
show_loading_steps() {
  echo ""
  print_info "Initializing connection to Vavoo server..."
  sleep 0.6
  print_info "Sending handshake request..."
  sleep 0.6
  print_info "Bypassing security layers..."
  sleep 0.8
  print_info "Extracting stream tokens..."
  sleep 0.8
  print_info "Sending fake authentication response..."
  sleep 0.8
  print_info "Retrieving final streaming link..."
  sleep 0.5
  print_success "Launching stream in mpv player!"
  sleep 0.2
}

# ==========================================
# Welcome Screen
# ==========================================
show_welcome() {
  clear
  cat << "EOF"

██╗ ██████╗ ███████╗ ██████╗
██║ ██╔══██╗██╔════╝ ██╔══██╗
██║ ██║  ██║█████╗   ██████╔╝
██║ ██║  ██║██╔══╝   ██╔══██╗
██║ ██████╔╝███████╗ ██████╔╝
╚═╝ ╚═════╝ ╚══════╝ ╚═════╝

EOF
  echo -e "${CYAN}┌────────────────────────────────────────────────────────────┐${RESET}"
  echo -e "${CYAN}│${RESET}              ${BOLD}Welcome to ClaudiusCast${RESET}                    ${CYAN}│${RESET}"
  echo -e "${CYAN}└────────────────────────────────────────────────────────────┘${RESET}"
  echo ""
  print_dim "Coded by: Ahmed Aldeab (@0xfa7b)"
  echo ""
  sleep 1.5
}

# ==========================================
# Channel Menu (categorized, box-drawing)
# ==========================================
show_channel_menu() {
  local prev_cat=""
  echo -e "${MAGENTA}📺 Available Channels${RESET}"
  echo -e "${CYAN}┌────────────────────────────────────────────────────────────┐${RESET}"
  for i in "${!CHANNEL_NAMES[@]}"; do
    local cat="${CHANNEL_CATEGORIES[$i]:-Other}"
    if [[ "$cat" != "$prev_cat" ]]; then
      [[ -n "$prev_cat" ]] && echo -e "${CYAN}│${RESET}"
      echo -e "${CYAN}│${RESET}  ${DIM}── $cat ──${RESET}"
      prev_cat="$cat"
    fi
    printf "${CYAN}│${RESET}  ${BOLD}[%2d]${RESET} %s\n" "$((i+1))" "${CHANNEL_NAMES[$i]}"
  done
  echo -e "${CYAN}└────────────────────────────────────────────────────────────┘${RESET}"
  echo ""
}

# ==========================================
# Play Stream (with retry loop)
# ==========================================
play_stream() {
  local selected_id="$1" selected_name="$2"
  local attempt=0
  local stream_url=""

  while (( attempt < MAX_RETRIES )); do
    stream_url=$(fetch_stream_url "$selected_id")
    if [[ -z "$stream_url" ]]; then
      ((attempt++)) || true
      if (( attempt < MAX_RETRIES )); then
        print_warn "Failed to get stream. Retry $attempt/$MAX_RETRIES in ${RETRY_DELAY}s..."
        log_error "Fetch failed for $selected_id (attempt $attempt)"
        sleep "$RETRY_DELAY"
      else
        print_error "No valid media source after $MAX_RETRIES attempts."
        return 1
      fi
      continue
    fi

    echo -e "${DIM}[STREAM URL]${RESET}"
    echo "$stream_url"
    echo ""
    echo -e "${GREEN}┌────────────────────────────────────────────────────────────┐${RESET}"
    echo -e "${GREEN}│${RESET}  ${BOLD}▶ Now Playing: $selected_name${RESET}                              ${GREEN}│${RESET}"
    echo -e "${GREEN}└────────────────────────────────────────────────────────────┘${RESET}"
    echo ""

    # Redirect stderr to log (avoids PipeWire pw.conf messages in terminal)
    mkdir -p "$LOG_DIR"
    mpv --no-terminal --force-window=yes \
      --title="ClaudiusCast | $selected_name" \
      --quiet --fs=no --cache=yes --cache-secs=10 --hr-seek=yes \
      --input-conf=/dev/null --osd-level=1 --framedrop=vo \
      --image-display-duration=inf --loop=inf \
      --vf="lavfi=[movie=$TEMP_LOGO_PATH,scale=70:-1:flags=bilinear,format=rgba,colorchannelmixer=aa=0.5[logo];[in][logo]overlay=10:H-h-10]" \
      "$stream_url" 2>>"$LOG_FILE"
    local exit_code=$?
    # mpv exit 0 = normal, 4 = user quit; others = error
    if [[ $exit_code -eq 0 || $exit_code -eq 4 ]]; then
      return 0
    fi
    ((attempt++)) || true
    if (( attempt < MAX_RETRIES )); then
      print_warn "Stream interrupted. Retry $attempt/$MAX_RETRIES in ${RETRY_DELAY}s..."
      sleep "$RETRY_DELAY"
    else
      print_error "Playback failed after $MAX_RETRIES attempts."
      return 1
    fi
  done
  return 1
}

# ==========================================
# Main
# ==========================================
check_dependencies

# Ensure logo exists (silent)
if [[ ! -f "$TEMP_LOGO_PATH" ]]; then
  curl -fsSL --max-time 30 "$LOGO_URL" -o "$TEMP_LOGO_PATH" 2>/dev/null || true
fi

while true; do
  show_welcome
  show_channel_menu

  MAX_INDEX=${#CHANNEL_NAMES[@]}
  CHOICE=""
  while true; do
    echo -e "${BOLD}📌 Select channel (1-$MAX_INDEX):${RESET} "
    read -r CHOICE
    if validate_input "$CHOICE" "$MAX_INDEX"; then
      break
    fi
  done

  INDEX=$((CHOICE-1))
  SELECTED_NAME="${CHANNEL_NAMES[$INDEX]}"
  SELECTED_ID="${CHANNEL_IDS[$INDEX]}"

  show_loading_steps
  if play_stream "$SELECTED_ID" "$SELECTED_NAME"; then
    print_success "Session ended."
  fi

  echo ""
  echo -e "${BOLD}Return to channel menu? [Y/n]:${RESET} "
  read -r REPLY
  case "${REPLY}" in [nN]|[nN][oO]) print_dim "Goodbye!"; exit 0 ;; esac
done
