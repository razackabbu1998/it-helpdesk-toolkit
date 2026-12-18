#!/usr/bin/env bash
# net-check.sh - step-by-step network check, from the PC out to the internet.
# The first FAIL shows where the problem is. Read-only.
# Usage: ./net-check.sh [host]   (default host: www.google.com)
set -u
HOST="${1:-www.google.com}"

pass() { printf '[PASS] %s\n' "$1"; }
fail() { printf '[FAIL] %s\n' "$1"; exit 1; }

command -v ip >/dev/null 2>&1 || fail "The ip command is missing. Install the iproute2 package first."

# 1. Interface with an address
ADDR=$(ip -4 -o address show scope global 2>/dev/null | awk '{print $2 " " $4}' | head -n 1)
[ -n "$ADDR" ] && pass "Step 1: IP address: $ADDR" || fail "Step 1: no IPv4 address. Check the cable, Wi-Fi or DHCP."

# 2. Default gateway answers
GW=$(ip route show default 2>/dev/null | awk '{print $3; exit}')
[ -n "$GW" ] || fail "Step 2: no default gateway is set."
if ping -c 2 -W 2 "$GW" >/dev/null 2>&1; then pass "Step 2: gateway $GW answers"; else fail "Step 2: gateway $GW does not answer. Check the router or switch."; fi

# 3. DNS resolves the name
IP=$(getent hosts "$HOST" | awk '{print $1; exit}')
[ -n "$IP" ] && pass "Step 3: DNS: $HOST -> $IP" || fail "Step 3: DNS lookup for $HOST failed. Check /etc/resolv.conf."

# 4. HTTPS reachable
if command -v curl >/dev/null 2>&1; then
  if curl -sS -o /dev/null --max-time 8 "https://$HOST"; then pass "Step 4: https://$HOST reachable"; else fail "Step 4: cannot reach https://$HOST. Check proxy or firewall."; fi
else
  echo "[SKIP] Step 4: curl is not installed"
fi
