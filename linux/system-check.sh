#!/usr/bin/env bash
# system-check.sh - quick, read-only health report for a Linux machine.
# Usage: ./system-check.sh            (print to screen)
#        ./system-check.sh > report.txt (save to attach to a ticket)
set -u

section() { printf '\n===== %s =====\n' "$1"; }

section "Host"
echo "Hostname : $(hostname)"
echo "OS       : $(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-unknown}")"
echo "Kernel   : $(uname -r)"
echo "Uptime   : $(uptime -p 2>/dev/null || uptime)"

section "CPU load (1, 5, 15 min) and cores"
echo "$(cut -d ' ' -f 1-3 /proc/loadavg)  on $(nproc) cores"

section "Memory"
free -h

section "Disk space"
df -h -x tmpfs -x devtmpfs -x squashfs 2>/dev/null || df -h
df -P -x tmpfs -x devtmpfs -x squashfs 2>/dev/null | awk 'NR > 1 && $5+0 >= 90 { print "WARNING: " $6 " is " $5 " full" }'

section "Top 5 processes by memory"
ps -eo pid,user,%mem,%cpu,comm --sort=-%mem | head -n 6

section "Network addresses"
ip -brief address 2>/dev/null || ifconfig

section "Failed services"
if command -v systemctl >/dev/null 2>&1; then
  systemctl --failed --no-legend --plain || true
else
  echo "systemctl not available"
fi
