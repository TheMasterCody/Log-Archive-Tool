#!/bin/bash

# ============================================================
#  log-archive.sh — CLI Log Archive Tool
# ============================================================

# ── Colours ──────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ── Config ────────────────────────────────────────────────────
ARCHIVE_BASE_DIR="$HOME/log_archives"
ACTIVITY_LOG="$ARCHIVE_BASE_DIR/archive_activity.log"

# ── Usage ─────────────────────────────────────────────────────
usage() {
    echo -e "\n${BOLD}Usage:${RESET}"
    echo -e "  ${CYAN}./log-archive.sh <log-directory>${RESET}"
    echo -e "\n${BOLD}Examples:${RESET}"
    echo -e "  ./log-archive.sh /var/log"
    echo -e "  ./log-archive.sh /home/user/app/logs"
    echo -e "\n${BOLD}Options:${RESET}"
    echo -e "  -h, --help    Show this help message"
    echo ""
    exit 1
}

# ── Handle flags ──────────────────────────────────────────────
if [[ "$1" == "-h" || "$1" == "--help" ]]; then
    usage
fi

# ── Validate argument ─────────────────────────────────────────
if [[ -z "$1" ]]; then
    echo -e "${RED}${BOLD}Error:${RESET} No log directory provided."
    usage
fi

LOG_DIR="${1%/}"   # strip trailing slash

if [[ ! -d "$LOG_DIR" ]]; then
    echo -e "${RED}${BOLD}Error:${RESET} Directory '$LOG_DIR' does not exist."
    exit 1
fi

if [[ ! -r "$LOG_DIR" ]]; then
    echo -e "${RED}${BOLD}Error:${RESET} No read permission on '$LOG_DIR'. Try running with sudo."
    exit 1
fi

# ── Prepare archive directory ─────────────────────────────────
mkdir -p "$ARCHIVE_BASE_DIR"

# ── Timestamp ─────────────────────────────────────────────────
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
DATETIME_HUMAN=$(date '+%Y-%m-%d %H:%M:%S')
ARCHIVE_NAME="logs_archive_${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="$ARCHIVE_BASE_DIR/$ARCHIVE_NAME"

# ── Banner ────────────────────────────────────────────────────
echo -e "\n${CYAN}${BOLD}╔══════════════════════════════════════════╗"
echo -e "║         Log Archive Tool                 ║"
echo -e "╚══════════════════════════════════════════╝${RESET}"
echo -e "  ${BOLD}Source     :${RESET} $LOG_DIR"
echo -e "  ${BOLD}Archive    :${RESET} $ARCHIVE_PATH"
echo -e "  ${BOLD}Started at :${RESET} $DATETIME_HUMAN"
echo ""

# ── Count files to archive ────────────────────────────────────
FILE_COUNT=$(find "$LOG_DIR" -type f 2>/dev/null | wc -l)
echo -e "  ${YELLOW}Found ${FILE_COUNT} file(s) in '$LOG_DIR'...${RESET}"

# ── Compress ──────────────────────────────────────────────────
echo -e "  Compressing logs..."

tar -czf "$ARCHIVE_PATH" -C "$(dirname "$LOG_DIR")" "$(basename "$LOG_DIR")" 2>/dev/null
TAR_EXIT=$?

if [[ $TAR_EXIT -ne 0 ]]; then
    echo -e "\n${RED}${BOLD}Error:${RESET} Failed to create archive. Check permissions."
    exit 1
fi

# ── Archive size ──────────────────────────────────────────────
ARCHIVE_SIZE=$(du -sh "$ARCHIVE_PATH" 2>/dev/null | cut -f1)

echo -e "  ${GREEN}${BOLD}✔ Archive created successfully!${RESET}"
echo -e "  ${BOLD}Archive size :${RESET} $ARCHIVE_SIZE"
echo -e "  ${BOLD}Saved to     :${RESET} $ARCHIVE_PATH"

# ── Log activity ──────────────────────────────────────────────
echo "[$DATETIME_HUMAN] Archived '$LOG_DIR' -> '$ARCHIVE_PATH' | Files: $FILE_COUNT | Size: $ARCHIVE_SIZE" \
    >> "$ACTIVITY_LOG"

echo -e "\n  ${BOLD}Activity logged to:${RESET} $ACTIVITY_LOG"

# ── Show recent activity log ──────────────────────────────────
echo -e "\n${CYAN}${BOLD}╔══════════════════════════════════════════╗"
echo -e "║  Recent Archive Activity                 ║"
echo -e "╚══════════════════════════════════════════╝${RESET}"
tail -5 "$ACTIVITY_LOG" | while IFS= read -r line; do
    echo -e "  $line"
done

echo -e "\n${GREEN}${BOLD}  Done!${RESET} Archive complete at $DATETIME_HUMAN\n"
