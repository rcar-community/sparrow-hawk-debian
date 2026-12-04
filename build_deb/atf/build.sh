#!/bin/bash

SCRIPT_DIR=$(cd `dirname $0` && pwd)
PKG=sparrow-hawk-arm-trusted-firmware
VERSION=$(grep $PKG debian/changelog | sed -e 's/.*(//' -e 's/-.*).*//')
wget -O atf_${VERSION}.tar.gz \
    -c https://github.com/ARM-software/arm-trusted-firmware/archive/refs/tags/v${VERSION}.tar.gz

rm -rf ${PKG}-${VERSION}
mkdir ${PKG}-${VERSION}
tar xf atf_${VERSION}.tar.gz --strip-components=1 -C ${PKG}-${VERSION}

# TF-A v2.16.0 and later take libfdt from the contrib/dtc submodule, which the
# GitHub tag archive does not contain. Fetch the commit pinned by the tag.
DTC_COMMIT=8f48565e5cfedc74d3f7512f1e0188e9d85dc1de
wget -O dtc_${DTC_COMMIT}.tar.gz \
    -c https://git.kernel.org/pub/scm/utils/dtc/dtc.git/snapshot/dtc-${DTC_COMMIT}.tar.gz
mkdir -p ${PKG}-${VERSION}/contrib/dtc
tar xf dtc_${DTC_COMMIT}.tar.gz --strip-components=1 -C ${PKG}-${VERSION}/contrib/dtc
# dpkg-source compares the tree with the orig tarball, so the orig tarball has to contain dtc too
rm -f ${PKG}_${VERSION}.orig.tar.gz
tar czf ${PKG}_${VERSION}.orig.tar.gz ${PKG}-${VERSION}

cp -r ${SCRIPT_DIR}/debian -t ${PKG}-${VERSION}

docker run --rm -i \
    -v ${SCRIPT_DIR}:/build:Z -u $(id -u):$(id -g) \
    -w /build/${PKG}-${VERSION} \
    debian-host-builder \
    dpkg-buildpackage -us -uc -a arm64

