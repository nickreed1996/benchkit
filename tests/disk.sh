# shellcheck shell=bash
# Storage: fio on each benchmark directory, and a cold model load (how long it takes to read a model file).
# BENCH_DISKS lists directories on the drives to test (default: /srv/models and /srv/kv-cache).
group_disk() {
    local d dev name out
    for d in ${BENCH_DISKS:-/srv/models /srv/kv-cache}; do
        [ -d "$d" ] || { skip "disk.$(basename "$d")" "no directory $d"; continue; }
        dev=$(findmnt -n -o SOURCE --target "$d")
        name=$(lsblk -n -d -o MODEL "/dev/$(lsblk -n -o PKNAME "$dev" | head -1)" 2>/dev/null | xargs)
        # A scratch folder of our own, so fio can create and remove its file on root-owned mounts too.
        local w=$d/.benchkit-fio.d f
        sudo mkdir -p "$w" && sudo chown "$(id -u):$(id -g)" "$w"
        f=$w/testfile
        cooldown
        begin "disk.fio-$(basename "$d")"
        log "  $d on $dev ($name)"
        # name | fio options
        local jobs=("seq read 1M QD32|--rw=read --bs=1M --iodepth=32 --numjobs=1"
                    "seq write 1M QD32|--rw=write --bs=1M --iodepth=32 --numjobs=1"
                    "rand read 4K QD1|--rw=randread --bs=4k --iodepth=1 --numjobs=1"
                    "rand read 4K QD32x4|--rw=randread --bs=4k --iodepth=32 --numjobs=4"
                    "rand write 4K QD1|--rw=randwrite --bs=4k --iodepth=1 --numjobs=1"
                    "rand write 4K QD32x4|--rw=randwrite --bs=4k --iodepth=32 --numjobs=4")
        for job in "${jobs[@]}"; do
            IFS='|' read -r jname opts <<< "$job"
            # shellcheck disable=SC2086
            out=$(fio --name=bench --filename="$f" --size=8G --direct=1 --ioengine=io_uring --time_based \
                --ramp_time=3 --runtime=20 --group_reporting $opts --output-format=json 2>>"$RES/logs/$CUR.log")
            echo "$out" > "$RES/raw/fio-$(basename "$d")-${jname// /_}.json"
            if [ "$(echo "$out" | jq '.jobs[0].error' 2>/dev/null)" != 0 ]; then
                log "WARN fio failed for $jname on $d (see logs/$CUR.log)"
                continue
            fi
            local rw=read; [[ $jname == *write* ]] && rw=write
            if [[ $jname == seq* ]]; then
                rec "$jname MB/s" "$(echo "$out" | jq ".jobs[0].$rw.bw_bytes / 1e6 | floor")" MB/s higher "$name"
            else
                rec "$jname IOPS" "$(echo "$out" | jq ".jobs[0].$rw.iops | floor")" IOPS higher "$name"
            fi
            [[ $jname == *QD1 ]] && rec "$jname p99 latency us" \
                "$(echo "$out" | jq ".jobs[0].$rw.clat_ns.percentile[\"99.000000\"] / 1000 | floor")" us lower "$name"
        done
        sudo rm -rf "$w"
        finish
    done

    local m=$MODELS/$LLM_LARGE t gb
    if [ -f "$m" ]; then
        begin disk.model-load
        gb=$(stat -c %s "$m" | awk '{printf "%.2f", $1/1e9}')
        for r in 1 2; do
            drop_caches
            t=$(timed dd if="$m" of=/dev/null bs=16M)
            rec "cold read $LLM_LARGE ($gb GB) s" "$t" s lower
            rec "cold read GB/s" "$(echo "$gb / $t" | bc -l | xargs printf '%.2f')" GB/s higher
        done
        finish
    fi
}
