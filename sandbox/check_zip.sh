#!/bin/bash
# Sandbox only: is there a program in PE-bear.app.zip, and does it start?
VARIANT=$1; ZIP=${2:-PE-bear.app.zip}
say() { echo "$*"; echo "- $*" >> "$GITHUB_STEP_SUMMARY"; }
mkdir -p out
if [ ! -f "$ZIP" ]; then say "$VARIANT: no PE-bear.app.zip"; exit 0; fi
say "$VARIANT: PE-bear.app.zip has $(stat -f %z "$ZIP") bytes"
rm -rf unz; mkdir unz; unzip -q "$ZIP" -d unz
EXE=unz/PE-bear.app/Contents/MacOS/PE-bear
if [ ! -f "$EXE" ]; then say "$VARIANT: NO PROGRAM in Contents/MacOS: $(ls -A unz/PE-bear.app/Contents/MacOS | wc -l | tr -d ' ') files"; exit 0; fi
say "$VARIANT: $(file -b "$EXE"), $(stat -f %z "$EXE") bytes"
otool -l "$EXE" | grep -A4 LC_BUILD_VERSION | tee "out/build-version.txt"
say "$VARIANT: $(grep -E 'minos|sdk' out/build-version.txt | tr -s ' ' | tr '\n' ',')"
otool -L "$EXE" | tee out/libs.txt
nm -u "$EXE" | sort > out/undefined.txt
echo "$(wc -l < out/undefined.txt) undefined symbols, sha $(shasum out/undefined.txt | cut -c1-12); from libc++:"; grep -E '^_+Z?N?.*St3__1' out/undefined.txt | c++filt
"$EXE" > out/run.log 2>&1 & PID=$!
sleep 20
if kill -0 $PID 2>/dev/null; then
  say "$VARIANT: on macOS $(sw_vers -productVersion) the program still runs 20 s after its start"
else
  wait $PID; RC=$?
  say "$VARIANT: on macOS $(sw_vers -productVersion) the program ENDED, exit code $RC"
fi
kill $PID 2>/dev/null
head -20 out/run.log
exit 0
