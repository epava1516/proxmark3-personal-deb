#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/common.sh"

SHA="${1:-}"
if [[ -z "${SHA}" ]]; then
  echo "Usage: $0 <upstream-sha>" >&2
  exit 1
fi

require_cmd git
mkdir -p "${WORK_DIR}"

if [[ ! -d "${UPSTREAM_DIR}/.git" ]]; then
  log "Cloning upstream repository"
  git clone --origin upstream "${UPSTREAM_REPO_URL}" "${UPSTREAM_DIR}"
fi

log "Fetching upstream refs"
git -C "${UPSTREAM_DIR}" fetch --prune upstream
git -C "${UPSTREAM_DIR}" checkout --force "${SHA}"
git -C "${UPSTREAM_DIR}" clean -fdx

log "Prepared upstream tree at ${SHA}"
