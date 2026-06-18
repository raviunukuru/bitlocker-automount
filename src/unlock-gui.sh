#!/bin/bash
# bitlocker-automount — GUI unlock flow.
# Shows a native password dialog, then mounts the drive READ-ONLY via the scoped
# sudo helper. Retries on wrong password. No Terminal involved.

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/bin:/sbin"
HELPER="/usr/local/sbin/bitlocker-automount-ro-mount"
DEV="$1"
[ -z "$DEV" ] && exit 0

NAME="$(diskutil info "$DEV" 2>/dev/null | awk -F': +' '/Media Name|Volume Name/{print $2; exit}')"
[ -z "$NAME" ] && NAME="$DEV"

for attempt in 1 2 3; do
  # --- clean password dialog (hidden input); device/name passed as argv (no injection) ---
  PW="$(osascript - "$DEV" "$NAME" <<'APPLESCRIPT' 2>/dev/null
on run argv
  set dev to item 1 of argv
  set nm to item 2 of argv
  set r to display dialog "Enter the BitLocker password to open:" & return & nm & "  (" & dev & ")" & return & return & "The drive will mount READ-ONLY in Finder." with title "Unlock BitLocker Drive" default answer "" with hidden answer buttons {"Cancel", "Unlock"} default button "Unlock" with icon note
  return text returned of r
end run
APPLESCRIPT
)"
  [ $? -ne 0 ] && exit 0          # user pressed Cancel
  [ -z "$PW" ] && continue        # empty -> re-ask

  # --- mount read-only via the scoped NOPASSWD helper; password via stdin (never argv) ---
  if printf '%s' "$PW" | sudo -n "$HELPER" "$DEV" >/dev/null 2>&1; then
    MP="$(mount 2>/dev/null | grep -iE 'localhost:|nfs' | sed -n 's/.* on \(\/[^(]*\) (.*/\1/p' | sed 's/ *$//' | tail -1)"
    osascript -e 'display notification "Mounted read-only — opening in Finder." with title "BitLocker drive unlocked"' >/dev/null 2>&1
    if [ -n "$MP" ] && [ -d "$MP" ]; then open "$MP"; else open /Volumes 2>/dev/null; fi
    exit 0
  fi

  # --- failed: offer retry ---
  osascript - "$NAME" <<'APPLESCRIPT' >/dev/null 2>&1 || exit 0
on run argv
  display dialog "Couldn't unlock " & (item 1 of argv) & "." & return & return & "Wrong password, or the drive couldn't be read. Try again?" with title "BitLocker" buttons {"Cancel", "Retry"} default button "Retry" with icon caution
end run
APPLESCRIPT
done
exit 0
