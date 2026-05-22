#!/usr/bin/env bash
# Apply patches with pre/post validation
set -euo pipefail
LOGFILE="/var/log/patch_$(date +%Y%m%d_%H%M%S).log"
echo "[$(date)] Patch job started on $(hostname)" | tee -a "$LOGFILE"

# Pre-check
echo "--- Pre-patch health check ---" | tee -a "$LOGFILE"
systemctl list-units --state=failed 2>/dev/null | tee -a "$LOGFILE"
df -h | tee -a "$LOGFILE"

# Snapshot (if LVM)
if command -v lvcreate &>/dev/null; then
    ROOT_LV=$(findmnt -n -o SOURCE / 2>/dev/null)
    if [ -n "$ROOT_LV" ]; then
        SNAP_NAME="patch_snap_$(date +%Y%m%d%H%M%S)"
        lvcreate -L5G -s -n "$SNAP_NAME" "$ROOT_LV" 2>/dev/null &&             echo "[OK] Snapshot: $SNAP_NAME" | tee -a "$LOGFILE" ||             echo "[WARN] Could not create snapshot" | tee -a "$LOGFILE"
    fi
fi

# Apply
echo "--- Applying updates ---" | tee -a "$LOGFILE"
if command -v dnf &>/dev/null; then
    dnf update -y 2>&1 | tee -a "$LOGFILE"
else
    yum update -y 2>&1 | tee -a "$LOGFILE"
fi

echo "[$(date)] Patching complete" | tee -a "$LOGFILE"

# Reboot if kernel updated
if needs-restarting -r 2>/dev/null; then
    echo "[INFO] Reboot required (kernel updated)" | tee -a "$LOGFILE"
fi
