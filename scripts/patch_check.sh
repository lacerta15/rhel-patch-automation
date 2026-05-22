#!/usr/bin/env bash
# List available updates and CVEs
echo "=== Available Updates on $(hostname) ==="
if command -v dnf &>/dev/null; then
    dnf check-update 2>/dev/null; echo ""
    echo "--- Security updates only ---"
    dnf updateinfo list security 2>/dev/null | head -40
elif command -v yum &>/dev/null; then
    yum check-update 2>/dev/null
    echo "--- Security updates ---"
    yum updateinfo list security 2>/dev/null | head -40
fi
echo ""
echo "Last update: $(rpm -qa --last | head -5)"
