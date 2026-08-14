#!/usr/bin/env bash
# 把筆電上的東西丟到書桌底下那台舊電腦
# usage: ./sync_backup.sh [photos|scans|code|all]
set -euo pipefail

BACKUP_HOST="203.0.113.47"
BACKUP_PORT=2222
BACKUP_USER="lichan"
SSH_KEY="$HOME/.ssh/id_ed25519_backup"

RSYNC="rsync -avz --partial --exclude=.DS_Store -e \"ssh -p ${BACKUP_PORT} -i ${SSH_KEY}\""

sync_dir() {
  local src="$1" dst="$2"
  echo ">> ${src} -> ${BACKUP_HOST}:${dst}"
  eval ${RSYNC} "\"${src}/\"" "\"${BACKUP_USER}@${BACKUP_HOST}:${dst}/\""
}

target="${1:-all}"

case "$target" in
  photos) sync_dir "$HOME/Pictures/phone" "/photos" ;;
  scans)  sync_dir "$HOME/Documents/scans" "/scans" ;;
  code)   sync_dir "$HOME/code/old" "/code" ;;
  all)
    sync_dir "$HOME/Pictures/phone" "/photos"
    sync_dir "$HOME/Documents/scans" "/scans"
    sync_dir "$HOME/code/old" "/code"
    ;;
  *) echo "unknown target: $target" >&2; exit 1 ;;
esac

echo "done. $(date '+%F %T')"
