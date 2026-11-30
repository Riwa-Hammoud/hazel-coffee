#!/usr/bin/env bash
# Opens ports 80 and 8080 inside the VM (Oracle images block them by default).
# They must also be open in the Oracle console (VCN security list).
set -euo pipefail

for port in 80 443 8080; do
  if sudo iptables -C INPUT -p tcp --dport "$port" -m state --state NEW -j ACCEPT 2>/dev/null; then
    echo "Port $port already open"
    continue
  fi
  # Insert before the first REJECT rule so it is reached.
  line=$(sudo iptables -L INPUT --line-numbers -n | awk '/REJECT/ {print $1; exit}')
  if [ -n "${line:-}" ]; then
    sudo iptables -I INPUT "$line" -p tcp --dport "$port" -m state --state NEW -j ACCEPT
  else
    sudo iptables -A INPUT -p tcp --dport "$port" -m state --state NEW -j ACCEPT
  fi
  echo "Opened port $port"
done

# Persist across reboots.
sudo apt-get install -y iptables-persistent >/dev/null 2>&1 || true
sudo netfilter-persistent save || true
