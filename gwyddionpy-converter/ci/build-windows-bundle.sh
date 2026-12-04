#!/usr/bin/env bash
# Windows: install dependencies, build Gwyddion and gwyconvert, and stage
# the bundle into the wheel's package data. Runs in an MSYS2 UCRT64 shell.
#
# Unlike Linux and macOS this is not a cibuildwheel `before-all`.
# cibuildwheel runs Windows commands under cmd, and threading a full MSYS2
# login shell through that is needless quoting fragility.
# build-converter.yml runs this as its own step before cibuildwheel
# instead. The two must stay in that order; setup.py's
# _check_bundle_present() turns a mistake into a loud failure rather than
# an empty wheel.
#
# Packages come from the MSYS2 repository of the active shell, which sets
# MINGW_PACKAGE_PREFIX (mingw-w64-ucrt-x86_64 under UCRT64):
# https://www.msys2.org/docs/package-naming/
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "== Installing Gwyddion build dependencies (pacman) =="
# The toolchain group also supplies binutils, and so objdump, which
# bundle-windows.sh uses to walk import tables. python runs the
# format-count assertions in build-gwyddion.sh and bundle-windows.sh.
pacman -S --noconfirm --needed \
  "${MINGW_PACKAGE_PREFIX}-toolchain" \
  "${MINGW_PACKAGE_PREFIX}-gtk2" \
  "${MINGW_PACKAGE_PREFIX}-fftw" \
  "${MINGW_PACKAGE_PREFIX}-libxml2" \
  "${MINGW_PACKAGE_PREFIX}-pkgconf" \
  "${MINGW_PACKAGE_PREFIX}-python" \
  make gettext-devel

WORK_DIR="$(mktemp -d)"
export WORK_DIR
export PREFIX="$WORK_DIR/install"
export GWYCONVERT_OUT="$WORK_DIR/gwyconvert"

"$SCRIPT_DIR/build-gwyddion.sh"

export BUILT_GWYCONVERT="$GWYCONVERT_OUT"
export BUNDLE_DIR="$PROJECT_DIR/src/gwyddionpy_converter/bin"
"$SCRIPT_DIR/bundle-windows.sh"

echo "Staged bundle:"
ls "$BUNDLE_DIR" | head
ls "$PROJECT_DIR/src/gwyddionpy_converter/lib"
