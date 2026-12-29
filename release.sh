#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export TARGET="iphone:clang:latest:12.0"
export ARCHS="arm64"
export THEOS_PACKAGE_SCHEME="rootful"
: "${THEOS:?Set THEOS to your Theos installation}"
make clean package
