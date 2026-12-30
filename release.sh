#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export TARGET="iphone:clang:latest:12.0"
export ARCHS="arm64"
: "${THEOS:?Set THEOS to your Theos installation}"
make clean package
