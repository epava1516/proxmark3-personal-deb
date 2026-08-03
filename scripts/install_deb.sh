#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/common.sh"

DEB_PATH="${1:-}"
if [[ -z "${DEB_PATH}" ]]; then
  DEB_PATH="$(ls -1t "${DIST_DIR}"/${PACKAGE_NAME}_*.deb 2>/dev/null | head -n 1 || true)"
fi

if [[ -z "${DEB_PATH}" || ! -f "${DEB_PATH}" ]]; then
  echo "No .deb package found to install" >&2
  exit 1
fi

require_cmd sudo
require_cmd apt

log "Installing package ${DEB_PATH}"
sudo apt install -y "${DEB_PATH}"
