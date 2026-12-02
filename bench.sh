#!/bin/bash
# benchkit runner.
#   ./bench.sh run [--label NAME] [--force] [group ...]
#        groups: inventory idle cpu mem real ai gpu disk (default: all, in that order), or one sub-test:
#        real_kernel real_ffmpeg real_blender real_evolve ai_llama_small ai_llama_large ai_llama_prod
#        ai_whisper ai_sd ai_torch. Rerunning with the same --label adds to that run's results.
#        Results go to results/<label>/ (default label: <hostname>-<date>).
#   ./bench.sh report RESULTS_DIR            summary.md for one run
#   ./bench.sh compare OLD_DIR NEW_DIR       compare.md: what changed, test by test
set -uo pipefail
cd "$(dirname "$0")"
ALL_GROUPS=(inventory idle cpu mem real ai gpu disk)

cmd=${1:-}; shift || true
case "$cmd" in
    report) exec python3 lib/report.py "$@" ;;
    compare) exec python3 lib/report.py --compare "$@" ;;
    run) ;;
    *) sed -n '2,10p' "$0"; exit 2 ;;
esac

LABEL="" FORCE=0 GROUPS_TO_RUN=()
while [ $# -gt 0 ]; do
    case "$1" in
        --label) LABEL=$2; shift 2 ;;
        --force) FORCE=1; shift ;;
        *) GROUPS_TO_RUN+=("$1"); shift ;;
    esac
done
[ ${#GROUPS_TO_RUN[@]} -eq 0 ] && GROUPS_TO_RUN=("${ALL_GROUPS[@]}")

RES=/dev/null
. lib/common.sh
RES=$KIT/results/${LABEL:-$(hostname)-$(date +%Y%m%d-%H%M)}
mkdir -p "$RES"/{logs,raw,system}
for f in tests/*.sh; do . "$f"; done

# Pre-flight: a busy machine gives wrong numbers.
problems=()
load=$(cut -d' ' -f1 /proc/loadavg)
(( $(echo "$load > 1.5" | bc -l) )) && problems+=("load average is $load")
systemctl is-active --quiet llama-server 2>/dev/null && problems+=("llama-server is running (sudo systemctl stop llama-server)")
vram=$(cat /sys/class/drm/card*/device/mem_info_vram_used 2>/dev/null | sort -n | tail -1)
[ -n "$vram" ] && [ "$vram" -gt 1500000000 ] && problems+=("$((vram / 1000000)) MB of VRAM in use")
if [ -e /dev/dri/renderD128 ] && ! [ -r /dev/dri/renderD128 ]; then
    problems+=("no access to the GPU (/dev/dri/renderD128): add $USER to the render and video groups, then log in again")
fi
if [ ${#problems[@]} -gt 0 ]; then
    printf 'not quiet: %s\n' "${problems[@]}" >&2
    [ $FORCE = 1 ] || { echo "stop those, or use --force (the results will say so)" >&2; exit 1; }
    printf '%s\n' "${problems[@]}" > "$RES/forced.txt"
fi

sudo true || exit 1

# BENCH_GPU_POWER_CAP_W=200 runs the GPU at a lower power limit (restored at exit), and says so in notes.txt.
CAP_FILE=$(ls /sys/class/drm/card*/device/hwmon/hwmon*/power1_cap 2>/dev/null | head -1)
OLD_CAP=""
if [ -n "${BENCH_GPU_POWER_CAP_W:-}" ] && [ -n "$CAP_FILE" ]; then
    OLD_CAP=$(cat "$CAP_FILE")
    echo $((BENCH_GPU_POWER_CAP_W * 1000000)) | sudo tee "$CAP_FILE" > /dev/null
fi
note() { echo "$(date -Is) $*" >> "$RES/notes.txt"; log "NOTE $*"; }
[ -n "$OLD_CAP" ] && note "GPU power cap $(($(cat "$CAP_FILE") / 1000000)) W (normally $((OLD_CAP / 1000000)) W) for: ${GROUPS_TO_RUN[*]}"
( while true; do sudo -n true 2>/dev/null; sleep 50; done ) & KEEPALIVE=$!
sudo python3 lib/monitor.py "$RES/monitor.csv" & MON=$!
cleanup() {
    sudo kill "$MON" 2>/dev/null; kill "$KEEPALIVE" 2>/dev/null
    [ -n "$OLD_CAP" ] && echo "$OLD_CAP" | sudo tee "$CAP_FILE" > /dev/null && OLD_CAP=""
}
trap cleanup EXIT

log "benchkit run on $(hostname): ${GROUPS_TO_RUN[*]}  ->  $RES"
log "threads $NT, cores $NCORES, thread list: $(threads_list)"
for g in "${GROUPS_TO_RUN[@]}"; do
    if declare -F "group_$g" > /dev/null; then "group_$g"
    elif [[ $g =~ ^(ai|real)_ ]] && declare -F "$g" > /dev/null; then "$g"  # one sub-test, e.g. ai_whisper
    else log "unknown group $g"; fi
done
log "done"
cleanup
python3 lib/report.py "$RES"
