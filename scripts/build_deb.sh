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
require_cmd make
require_cmd dpkg-deb
require_cmd dpkg-shlibdeps
require_cmd fakeroot

"${SCRIPT_DIR}/prepare_upstream.sh" "${SHA}"

mkdir -p "${BUILD_DIR}" "${STAGE_DIR}" "${DIST_DIR}"
rm -rf "${BUILD_DIR:?}/"* "${STAGE_DIR:?}/"*

log "Building upstream Proxmark3 at ${SHA}"
make -C "${UPSTREAM_DIR}" clean
make -C "${UPSTREAM_DIR}" -j"$(nproc)" bootrom fullimage client

PKG_ROOT="${STAGE_DIR}/${PACKAGE_NAME}"
mkdir -p "${PKG_ROOT}/DEBIAN"

log "Installing upstream artifacts into staging root"
make -C "${UPSTREAM_DIR}" \
  DESTDIR="${PKG_ROOT}" \
  PREFIX="${INSTALL_PREFIX}" \
  install

log "Injecting local wrappers and udev rule"
install -D -m 0755 "${REPO_ROOT}/packaging/debian/usr/bin/pm3-eduardo" \
  "${PKG_ROOT}/usr/bin/pm3-eduardo"
install -D -m 0755 "${REPO_ROOT}/packaging/debian/usr/bin/pm3-flash-eduardo" \
  "${PKG_ROOT}/usr/bin/pm3-flash-eduardo"
install -D -m 0644 "${REPO_ROOT}/packaging/debian/etc/udev/rules.d/78-pm3-local.rules" \
  "${PKG_ROOT}/etc/udev/rules.d/78-pm3-local.rules"

install -D -m 0755 "${REPO_ROOT}/packaging/debian/DEBIAN/postinst" \
  "${PKG_ROOT}/DEBIAN/postinst"
install -D -m 0755 "${REPO_ROOT}/packaging/debian/DEBIAN/prerm" \
  "${PKG_ROOT}/DEBIAN/prerm"

VERSION="$(git -C "${UPSTREAM_DIR}" describe --always --long --dirty --tags 2>/dev/null || git -C "${UPSTREAM_DIR}" rev-parse --short HEAD)"
PACKAGE_VERSION="0.1.0+upstream.${VERSION//\//-}"

DEBIAN_META_DIR="${BUILD_DIR}/debian"
mkdir -p "${DEBIAN_META_DIR}"

cat > "${DEBIAN_META_DIR}/control" <<EOF
Source: ${PACKAGE_NAME}
Section: utils
Priority: optional
Maintainer: ${PACKAGE_MAINTAINER}
Standards-Version: 4.7.0

Package: ${PACKAGE_NAME}
Architecture: ${PACKAGE_ARCH}
Depends: \${shlibs:Depends}
Description: ${PACKAGE_DESCRIPTION}
 Built from ${UPSTREAM_REPO_URL} branch ${UPSTREAM_BRANCH} at ${SHA}.
 Personalized for Eduardo's Kali laptop and PM3 USB CDC workflow.
EOF

log "Resolving shared library dependencies"
SHLIBS_LINE="$(
  cd "${BUILD_DIR}"
  dpkg-shlibdeps -O -e"${PKG_ROOT}/usr/bin/proxmark3"
)"
SHLIBS_DEPENDS="${SHLIBS_LINE#shlibs:Depends=}"

cat > "${PKG_ROOT}/DEBIAN/control" <<EOF
Package: ${PACKAGE_NAME}
Version: ${PACKAGE_VERSION}
Section: utils
Priority: optional
Architecture: ${PACKAGE_ARCH}
Maintainer: ${PACKAGE_MAINTAINER}
Depends: ${SHLIBS_DEPENDS}
Description: ${PACKAGE_DESCRIPTION}
 Built from ${UPSTREAM_REPO_URL} branch ${UPSTREAM_BRANCH} at ${SHA}.
 Personalized for Eduardo's Kali laptop and PM3 USB CDC workflow.
EOF

log "Building Debian package"
DEB_PATH="${DIST_DIR}/${PACKAGE_NAME}_${PACKAGE_VERSION}_${PACKAGE_ARCH}.deb"
fakeroot dpkg-deb --build "${PKG_ROOT}" "${DEB_PATH}"

cat > "${DIST_DIR}/build-metadata.env" <<EOF
UPSTREAM_SHA=${SHA}
PACKAGE_VERSION=${PACKAGE_VERSION}
DEB_PATH=${DEB_PATH}
EOF

log "Package created at ${DEB_PATH}"
