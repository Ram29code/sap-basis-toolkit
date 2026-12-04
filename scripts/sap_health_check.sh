#!/usr/bin/env bash
# SAP Basis Toolkit - Read-only health check

INSTANCE_NR="${1:-}"

if [[ ! "$INSTANCE_NR" =~ ^[0-9]{2}$ ]]; then
    echo "Usage: bash $0 <instance_number>"
    exit 2
fi

echo "===== SAP Health Check ====="
date

echo "===== System Uptime and Load ====="
uptime

echo "===== CPU Statistics ====="
if command -v vmstat >/dev/null 2>&1; then
    vmstat 1 3
else
    echo "vmstat not available"
fi

echo "===== Memory and Swap ====="
free -m

echo "===== Filesystem Usage ====="
df -hP

echo "===== SAP Process Status ====="
if command -v sapcontrol >/dev/null 2>&1; then
    sapcontrol -nr "$INSTANCE_NR" -function GetProcessList
    rc=$?
    case "$rc" in
        0|3) echo "Review process statuses above." ;;
        4) echo "SAP processes stopped."; exit 1 ;;
        *) echo "sapcontrol returned code $rc"; exit 1 ;;
    esac
else
    echo "sapcontrol not found in PATH"
    exit 1
fi
