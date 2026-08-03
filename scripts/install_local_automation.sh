#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/common.sh"

require_cmd systemctl

TARGET_DIR="${REPO_ROOT}/systemd/user"
mkdir -p "${TARGET_DIR}"

cat > "${TARGET_DIR}/proxmark3-personal-update.service" <<EOF
[Unit]
Description=Build and install personalized Proxmark3 package when upstream changes
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
WorkingDirectory=${REPO_ROOT}
ExecStart=${REPO_ROOT}/scripts/auto_update_local.sh
EOF

cat > "${TARGET_DIR}/proxmark3-personal-update.timer" <<EOF
[Unit]
Description=Run personalized Proxmark3 local updater periodically

[Timer]
OnBootSec=10m
OnUnitActiveSec=12h
Persistent=true

[Install]
WantedBy=timers.target
EOF

mkdir -p "${HOME}/.config/systemd/user"
install -m 0644 "${TARGET_DIR}/proxmark3-personal-update.service" "${HOME}/.config/systemd/user/proxmark3-personal-update.service"
install -m 0644 "${TARGET_DIR}/proxmark3-personal-update.timer" "${HOME}/.config/systemd/user/proxmark3-personal-update.timer"

systemctl --user daemon-reload
systemctl --user enable --now proxmark3-personal-update.timer

log "Installed local automation timer proxmark3-personal-update.timer"
