#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck disable=SC1091
source "${REPO_ROOT}/config/upstream.env"

WORK_DIR="${REPO_ROOT}/work"
UPSTREAM_DIR="${WORK_DIR}/upstream"
BUILD_DIR="${WORK_DIR}/build"
STAGE_DIR="${WORK_DIR}/stage"
DIST_DIR="${REPO_ROOT}/dist"

log() {
  printf '[%s] %s\n' "$(date -u +'%Y-%m-%dT%H:%M:%SZ')" "$*"
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required command: $1" >&2
    exit 1
  }
}

upstream_head_sha() {
  git ls-remote "${UPSTREAM_REPO_URL}" "refs/heads/${UPSTREAM_BRANCH}" | awk '{print $1}'
}
