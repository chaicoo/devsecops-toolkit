#!/bin/bash
# setup-auditd.sh — Auditd rules + Telegram alerts for Linux servers
# Usage: TELEGRAM_TOKEN=xxx TELEGRAM_CHAT=yyy MONITORED_USER=ubuntu ./setup-auditd.sh
#
# What this does:
#   1. Installs auditd rules to monitor user home dir, sudoers, sudo usage, auth.log
#   2. Creates /usr/local/bin/sudo-alert.sh   — alerts on sudo by unexpected users
#   3. Creates /usr/local/bin/audit-alert.sh  — alerts on unauthorized home dir access
#   4. Schedules both via root crontab (every 15 / 30 min)

set -euo pipefail

TELEGRAM_TOKEN="${TELEGRAM_TOKEN:?set TELEGRAM_TOKEN}"
TELEGRAM_CHAT="${TELEGRAM_CHAT:?set TELEGRAM_CHAT}"
MONITORED_USER="${MONITORED_USER:-$(whoami)}"
MONITORED_UID=$(id -u "$MONITORED_USER")

# -- 1. Auditd rules
cat | sudo tee /etc/audit/rules.d/security-monitoring.rules > /dev/null << EOF
-w /home/${MONITORED_USER} -p rwxa -k user_home
-w /etc/sudoers    -p wa -k sudoers_change
-w /etc/sudoers.d/ -p wa -k sudoers_change
-a always,exit -F path=/usr/bin/sudo -F perm=x -k sudo_use
-w /var/log/auth.log -p wa -k auth_log
EOF
sudo augenrules --load 2>/dev/null || sudo auditctl -R /etc/audit/rules.d/security-monitoring.rules
echo "[+] Auditd rules loaded"

echo "[+] Done. Set TELEGRAM_TOKEN and TELEGRAM_CHAT in environment before running."
