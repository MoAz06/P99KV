#!/usr/bin/env bash
# usage: benchmarks/experiment/run.sh <workdir outside the repo> [runs] [results folder name]
set -euo pipefail

WORK=${1:?workdir}
RUNS=${2:-10}
CORE=2
REPO=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
RES=$REPO/benchmarks/results/${3:-experiment}
BUILD=$WORK/build
SAMPLES=$WORK/samples
mkdir -p "$BUILD" "$SAMPLES"

# no run gets thrown away afterwards, so stop here if the machine is not ready
python3 "$REPO/benchmarks/doctor.py" $CORE | tee "$WORK/doctor.txt"
mkdir -p "$RES"

cmake -S "$REPO" -B "$BUILD" -DCMAKE_BUILD_TYPE=RelWithDebInfo > "$WORK/cmake.log"
cmake --build "$BUILD" --target p99kv_experiment -j > "$WORK/build.log" 2>&1
BIN=$BUILD/p99kv_experiment

{
  echo "# recorded $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "# git commit: $(git -C "$REPO" rev-parse HEAD) (dirty: $(git -C "$REPO" status --porcelain | wc -l) paths)"
  echo "# core: taskset -c $CORE"
  echo; echo "## compile command (compile_commands.json)"
  python3 -c "import json,sys; print(next(e['command'] for e in json.load(open(sys.argv[1])) if e['file'].endswith('latency_experiment.cpp')))" "$BUILD/compile_commands.json"
  echo; echo "## recorded switches (readelf -p .GCC.command.line)"; readelf -p .GCC.command.line "$BIN"
  echo; echo "## build id"; readelf -n "$BIN" | grep "Build ID"
  echo; echo "## g++ -v"; g++ -v 2>&1
  echo; echo "## predefined macros of interest"; g++ -dM -E -x c++ /dev/null -O2 -std=c++20 | grep -E "GLIBCXX_ASSERTIONS|FORTIFY|__OPTIMIZE__" || true
  echo; echo "## ldd"; ldd "$BIN"
  echo; echo "## glibc"; /lib/x86_64-linux-gnu/libc.so.6 | head -1
  echo; echo "## libstdc++ package"; dpkg -s libstdc++6 2>/dev/null | grep -E "^Version" || true
  echo; echo "## uname -srvmo"; uname -srvmo
  echo; echo "## lscpu"; lscpu
  echo; echo "## /proc/cpuinfo flags (cpu0)"; grep -m1 "^flags" /proc/cpuinfo
  echo; echo "## clocksource"; cat /sys/devices/system/clocksource/clocksource0/current_clocksource
  echo; echo "## kernel tsc"; dmesg 2>/dev/null | grep -i tsc || journalctl -k -b -o cat --no-pager 2>/dev/null | grep -i tsc || echo "(not readable)"
  echo; echo "## machine state (doctor.py)"; cat "$WORK/doctor.txt"
} > "$RES/environment.txt"

objdump -d -C --no-show-raw-insn "$BIN" > "$WORK/full.asm"
python3 "$REPO/benchmarks/experiment/extract_asm.py" "$WORK/full.asm" "$RES/conditions.asm" > "$RES/conditions-summary.txt"

taskset -c $CORE "$BIN" --probe > "$RES/clock_probe.txt"

for r in $(seq 1 "$RUNS"); do
  taskset -c $CORE "$BIN" --run "$r" --out "$SAMPLES" > "$RES/run$(printf %02d "$r").txt"
done

(cd "$SAMPLES" && sha256sum *.u64) > "$RES/samples.sha256"
echo "done: $RES"
