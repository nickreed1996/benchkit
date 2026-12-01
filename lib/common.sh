# Shared helpers for bench.sh and the test groups. Sourced, not run.
# shellcheck shell=bash

KIT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../versions.env
. "$KIT/versions.env"
BUILD=$KIT/build
DL=$KIT/downloads
MODELS=${BENCH_MODELS:-/srv/models/bench}
PROXY=${BENCH_PROXY:-}
NT=$(nproc)
NCORES=$(lscpu -p=CORE,SOCKET | grep -v '^#' | sort -u | wc -l)

# 1 2 4 8 ... up to the thread count, plus the core count and thread count when they are not powers of two.
threads_list() {
    local t=1 out=()
    while [ "$t" -le "$NT" ]; do out+=("$t"); t=$((t * 2)); done
    for x in "$NCORES" "$NT"; do [[ " ${out[*]} " == *" $x "* ]] || out+=("$x"); done
    printf '%s\n' "${out[@]}" | sort -n | tr '\n' ' '
}

log() { echo "[$(date +%H:%M:%S)] $*" | tee -a "$RES/run.log" >&2; }

# rec METRIC VALUE UNIT higher|lower [PARAMS] - one measurement of the current test. Repeats are kept; the
# report takes the median.
rec() {
    local metric=$1 value=$2 unit=$3 better=$4 params=${5:-}
    if ! [[ $value =~ ^-?[0-9]+(\.[0-9]+)?([eE][-+]?[0-9]+)?$ ]]; then
        log "WARN $CUR/$metric: no number parsed (got '$value')"
        return 0
    fi
    printf '{"test":"%s","metric":"%s","value":%s,"unit":"%s","better":"%s","params":"%s","time":%s}\n' \
        "$CUR" "$metric" "$value" "$unit" "$better" "$params" "$(date +%s)" >> "$RES/metrics.jsonl"
    log "  $CUR  $metric = $value $unit ${params:+($params)}"
}

# begin NAME / finish - brackets one test, so the report can match monitor samples (power, temperature) to it.
begin() {
    CUR=$1
    T_BEGIN=$(date +%s.%N)
    log "== $CUR"
    echo "### $(date -Is) $CUR" >> "$RES/logs/$CUR.log"
}
finish() {
    local status=${1:-ok}
    printf '{"test":"%s","start":%s,"end":%s,"status":"%s"}\n' "$CUR" "$T_BEGIN" "$(date +%s.%N)" "$status" >> "$RES/tests.jsonl"
}
skip() {
    CUR=$1
    log "SKIP $1: $2"
    printf '{"test":"%s","start":%s,"end":%s,"status":"skip","reason":"%s"}\n' "$1" "$(date +%s)" "$(date +%s)" "$2" >> "$RES/tests.jsonl"
}

# run CMD... - runs a command, output to the current test's log. Returns the command's status.
run() { "$@" >> "$RES/logs/$CUR.log" 2>&1; }

# timed CMD... - runs a command, output to the log, prints the wall time in seconds on stdout.
timed() {
    local t0 t1
    t0=$(date +%s.%N)
    "$@" >> "$RES/logs/$CUR.log" 2>&1 || { echo "FAIL"; return 1; }
    t1=$(date +%s.%N)
    echo "$t1 - $t0" | bc -l | xargs printf '%.3f'
}

tctl() {
    local h
    for h in /sys/class/hwmon/hwmon*; do
        if [ "$(cat "$h/name" 2>/dev/null)" = k10temp ]; then echo $(($(cat "$h/temp1_input") / 1000)); return; fi
    done
    echo 0
}

# cooldown - waits (at most 90 s) until the CPU is below 55 C, so every test starts from a similar state.
cooldown() {
    local i
    for i in $(seq 1 90); do [ "$(tctl)" -lt 55 ] && break; sleep 1; done
    sleep 3
}

drop_caches() { sync; echo 3 | sudo tee /proc/sys/vm/drop_caches > /dev/null; }


median() { sort -n | awk '{a[NR]=$1} END {if (NR==0) exit; print (NR%2) ? a[(NR+1)/2] : (a[NR/2]+a[NR/2+1])/2}'; }
