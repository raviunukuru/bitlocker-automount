#!/bin/bash
# bitlocker-automount — background watcher.
# Detects a plugged-in BitLocker / Windows drive and triggers the GUI unlock.
# Run by a per-user LaunchAgent (KeepAlive). Polls diskutil every 2s (fast,
# reliable, ~instant feel).

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/bin:/sbin"
SELF="$(cd "$(dirname "$0")" && pwd)"
STATE="${TMPDIR:-/tmp}/.bitlocker-automount.$(id -u)"
mkdir -p "$STATE"

candidates() {
  # external physical partitions that look like Windows/BitLocker
  diskutil list external physical 2>/dev/null \
    | awk '/Windows_NTFS|Microsoft Basic Data|Windows_FAT_32|BitLocker/ {print $NF}'
}

is_mounted() {  # macOS already mounted it (plain readable drive) -> skip
  diskutil info "/dev/$1" 2>/dev/null | grep -qiE '^[[:space:]]*Mounted:[[:space:]]*Yes'
}

cleanup_flags() {  # drop handled-flags for devices that are gone (so re-insert re-prompts)
  for f in "$STATE"/*; do
    [ -e "$f" ] || continue
    d="$(basename "$f")"
    diskutil info "/dev/$d" >/dev/null 2>&1 || rm -f "$f"
  done
}

scan() {
  cleanup_flags
  local dev
  for dev in $(candidates); do
    [ -e "$STATE/$dev" ] && continue          # already handled this attachment
    if is_mounted "$dev"; then touch "$STATE/$dev"; continue; fi
    touch "$STATE/$dev"                        # mark before prompting (no double dialog)
    "$SELF/unlock-gui.sh" "/dev/$dev" >/dev/null 2>&1 &
  done
}

while true; do
  scan
  sleep 2
done
