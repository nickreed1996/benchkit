# shellcheck shell=bash
# Memory bandwidth (STREAM-style) and latency (pointer chase). CPU LLM token generation follows bandwidth.
group_mem() {
    local t out size ns

    cooldown
    begin mem.bandwidth
    for t in 1 "$NCORES" "$NT"; do
        for r in 1 2; do
            out=$(OMP_NUM_THREADS=$t OMP_PROC_BIND=spread "$BUILD/membw" 200000000 10 2>>"$RES/logs/$CUR.log")
            echo "t=$t $out" >> "$RES/logs/$CUR.log"
            for k in copy scale add triad; do
                rec "$k GB/s t=$t" "$(echo "$out" | awk -v k=$k '$1==k{print $2}')" GB/s higher
            done
        done
    done
    finish

    cooldown
    begin mem.latency
    out=$("$BUILD/memlat" 2048 2>>"$RES/logs/$CUR.log")
    echo "$out" >> "$RES/logs/$CUR.log"
    while read -r size ns; do
        rec "latency ns @ $size KiB" "$ns" ns lower
    done <<< "$out"
    finish
}
