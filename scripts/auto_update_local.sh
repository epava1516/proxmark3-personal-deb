#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/common.sh"

require_cmd git

mkdir -p "${DIST_DIR}" "${REPO_ROOT}/state"

LATEST_SHA="$("${SCRIPT_DIR}/get_upstream_sha.sh")"
STATE_FILE="${REPO_ROOT}/state/last-installed-upstream-sha"

INSTALLED_SHA=""
if [[ -f "${STATE_FILE}" ]]; then
  INSTALLED_SHA="$(<"${STATE_FILE}")"
fi

if [[ "${LATEST_SHA}" == "${INSTALLED_SHA}" ]]; then
  log "Upstream SHA unchanged (${LATEST_SHA}); nothing to do"
  exit 0
fi

log "New upstream SHA detected: ${LATEST_SHA}"
"${SCRIPT_DIR}/build_deb.sh" "${LATEST_SHA}"
"${SCRIPT_DIR}/install_deb.sh"

printf '%s\n' "${LATEST_SHA}" > "${STATE_FILE}"
log "Local environment updated to ${LATEST_SHA}"
