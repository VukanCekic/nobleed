#!/bin/sh
# Builds nobleed.exe on Linux with MinGW-w64's import libraries instead of Microsoft's.
# Needs: apt-get install mingw-w64-x86-64-dev gcc-mingw-w64-x86-64. Usage: tools/windows/build.sh [CPU] [OUT]
set -e
here=$(cd "$(dirname "$0")" && pwd); W=$(mktemp -d); L=/usr/x86_64-w64-mingw32/lib; T=x86_64-w64-mingw32
for n in bcrypt kernel32 ws2_32 synchronization; do cp $L/lib$n.a $W/$n.lib; done
cp $L/libucrt.a $W/ucrt.lib; cp $L/libvcruntime140_app.a $W/vcruntime.lib
$T-ar rcs $W/legacy_stdio_definitions.lib
$T-as "$here/glue.s" -o $W/glue.o; $T-ar rcs $W/oldnames.lib $W/glue.o
printf 'CREATE %s/msvcrt.lib\nADDLIB %s/libmingw32.a\nADDLIB %s/libmingwex.a\nADDLIB %s\nADDMOD %s/crt2.o\nSAVE\nEND\n' $W $L $L "$($T-gcc -print-libgcc-file-name)" $L | $T-ar -M
cd "$here/../.."; LIB=$W BLOOD_CPU=${1:-znver4} blood build nobleed.main --target windows-x64 -o "${2:-nobleed.exe}"
rm -r "$W"
