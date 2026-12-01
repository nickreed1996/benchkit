# shellcheck shell=bash
# Synthetic CPU tests: single thread, all threads, and a thread-scaling curve.
group_cpu() {
    local t r out

    cooldown
    begin cpu.sysbench
    for t in 1 "$NT"; do
        for r in 1 2 3; do
            out=$(sysbench cpu --threads="$t" --time=10 --cpu-max-prime=20000 run 2>&1)
            echo "$out" >> "$RES/logs/$CUR.log"
            rec "events/s t=$t" "$(echo "$out" | awk '/events per second/{print $4}')" "events/s" higher
        done
    done
    finish

    # 7-Zip's built-in benchmark (LZMA compress + decompress, MIPS) at every thread count.
    cooldown
    begin cpu.7zip
    for t in $(threads_list); do
        out=$(7z b -mmt"$t" 2>&1)
        echo "$out" >> "$RES/logs/$CUR.log"
        rec "total MIPS t=$t" "$(echo "$out" | awk '/^Tot:/{print $NF}')" MIPS higher
        rec "compress MIPS t=$t" "$(echo "$out" | awk '/^Avr:/{print $5}')" MIPS higher
        rec "decompress MIPS t=$t" "$(echo "$out" | awk '/^Avr:/{print $NF}')" MIPS higher
    done
    finish

    cooldown
    begin cpu.openssl
    for t in 1 "$NT"; do
        local multi=(); [ "$t" -gt 1 ] && multi=(-multi "$t")
        out=$(openssl speed -mr -seconds 5 -bytes 16384 "${multi[@]}" -evp sha256 2>/dev/null)
        rec "sha256 MB/s t=$t" "$(echo "$out" | awk -F: '/^\+F:/{printf "%.1f", $4/1e6}')" MB/s higher
        out=$(openssl speed -mr -seconds 5 -bytes 16384 "${multi[@]}" -evp aes-256-gcm 2>/dev/null)
        rec "aes-256-gcm MB/s t=$t" "$(echo "$out" | awk -F: '/^\+F:/{printf "%.1f", $4/1e6}')" MB/s higher
        out=$(openssl speed -mr -seconds 5 "${multi[@]}" rsa4096 2>/dev/null)
        rec "rsa4096 sign/s t=$t" "$(echo "$out" | awk -F: '/^\+F2:/{print $4}')" sign/s higher
    done
    finish

    # stress-ng "bogo ops" are only comparable with the same stress-ng version: integer/branch mix, floating
    # point matrices, vector maths, and the L1/L2/L3 cache stressor.
    cooldown
    begin cpu.stress-ng
    local s
    for s in cpu matrix vecmath cache; do
        for t in 1 "$NT"; do
            out=$(stress-ng --"$s" "$t" -t 15 --metrics-brief 2>&1)
            echo "$out" >> "$RES/logs/$CUR.log"
            rec "$s bogo-ops/s t=$t" "$(echo "$out" | awk -v s="$s" '$4==s {print $9}' | tail -1)" bogo-ops/s higher
        done
    done
    finish
}
