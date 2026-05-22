#!/usr/bin/env bash
# Rollback patches via yum history or LVM snapshot
METHOD="${1:-history}"
case "$METHOD" in
  history)
    echo "--- YUM/DNF History ---"
    yum history 2>/dev/null || dnf history 2>/dev/null
    read -rp "Enter transaction ID to rollback: " TID
    [ -z "$TID" ] && exit 0
    yum history undo "$TID" 2>/dev/null || dnf history undo "$TID" ;;
  snapshot)
    SNAP="${2:?Usage: $0 snapshot <snap_name>}"
    echo "[WARN] Merging snapshot $SNAP — system will revert!"
    read -rp "Are you sure? [y/N] " ans; [ "$ans" != "y" ] && exit 0
    lvconvert --merge "$SNAP" ;;
  *) echo "Usage: $0 [history|snapshot] [snap_name]" ;;
esac
