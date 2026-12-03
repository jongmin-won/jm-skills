#!/bin/bash
# Report which verification tools exist on this server. Read-only, installs nothing.
# Usage: check_tools.sh [design|verify|all]

phase=${1:-all}

row () { printf '%-14s %-4s %s\n' "$1" "$2" "$3"; }
has () { command -v "$1" >/dev/null 2>&1; }
lib () { gcc -print-file-name="$1" 2>/dev/null | grep -q /; }

printf '%-14s %-4s %s\n' TOOL OK NOTE

if [ "$phase" = design ] || [ "$phase" = all ]; then
  jar=${TLA_JAR:-$HOME/.ctmp/tla/tla2tools.jar}
  if has java && [ -f "$jar" ]; then row tla+ yes "$jar"
  elif has java; then row tla+ no "no tla2tools.jar: curl -L -o $jar https://github.com/tlaplus/tlaplus/releases/latest/download/tla2tools.jar"
  else row tla+ no "no java"; fi
fi

if [ "$phase" = verify ] || [ "$phase" = all ]; then
  has gcc && row gcc yes "$(gcc -dumpversion)" || row gcc no ""
  has clang && row clang yes "$(clang --version | head -1)" || row clang no "optional"
  for l in asan ubsan tsan lsan; do
    lib lib$l.so && row $l yes "" || row $l no "needs lib$l (dnf install lib$l, admin)"
  done
  has gcov && row gcov yes "" || row gcov no "comes with gcc"
  has gcovr && row gcovr yes "" || { has lcov && row lcov yes "" || row gcovr no "pip3 install --user gcovr"; }
  has valgrind && row valgrind yes "$(valgrind --version)" || row valgrind no "dnf install valgrind (admin)"
  has cppcheck && row cppcheck yes "" || row cppcheck no "dnf install cppcheck (admin)"
  has clang-tidy && row clang-tidy yes "" || row clang-tidy no "dnf install clang-tools-extra (admin)"
  has semgrep && row semgrep yes "" || row semgrep no "pip3 install --user semgrep (python>=3.8)"
  has gdb && row gdb yes "" || row gdb no ""
  row disk - "$(df -h --output=avail "$HOME" | tail -1 | tr -d ' ') free in \$HOME"
fi
