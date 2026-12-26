#!/bin/bash
# Sandbox only: puts one possible repair into the working copy.
set -euo pipefail
xcode16() { perl -pi -e 's{^(\s*- )export PATH="\$HOME/Qt/6\.6/macos/bin:\$PATH"$}{$&\n$1export DEVELOPER_DIR=/Applications/Xcode-16.4.0.app/Contents/Developer}' .appveyor.yml; }
scripts() {
  perl -pi -e 's/^(cmake --build \. --target install)$/$1 || exit 1/' build_qt6.sh
  perl -pi -e 's/^(\.\/build_qt6\.sh)$/$1 || exit 1/' macos_wrap.sh
}
target12() { perl -pi -e 's{^(\s*- )export PATH="\$HOME/Qt/6\.6/macos/bin:\$PATH"$}{$&\n$1export MACOSX_DEPLOYMENT_TARGET=12.0}' .appveyor.yml; }
case "$1" in
  as-is) ;;
  scripts) scripts ;;
  xcode16) xcode16 ;;
  xcode16-target12) xcode16; target12 ;;
  noagl) perl -pi -e 's/^cmake -DCMAKE_INSTALL_PREFIX/cmake -DWrapOpenGL_AGL="-framework OpenGL" -DCMAKE_INSTALL_PREFIX/' build_qt6.sh ;;
  newqt) perl -pi -e 's{Qt/6\.6/macos}{Qt/new/macos}' .appveyor.yml ;;
  no-xcode16) perl -ni -e 'print unless /DEVELOPER_DIR/' .appveyor.yml ;;
  *) echo "unknown variant $1"; exit 2 ;;
esac
git --no-pager diff
