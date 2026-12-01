# shellcheck shell=bash
# Real-world compute work: compiling, video encoding, 3D rendering, and Nick's own bot evolution.
group_real() {
    real_kernel
    real_ffmpeg
    real_blender
    real_evolve
}

real_kernel() {
    local src=$BUILD/linux-$LINUX_VERSION t r
    if [ ! -d "$src" ]; then
        [ -f "$DL/linux-$LINUX_VERSION.tar.xz" ] || { skip real.kernel_build "no kernel source"; return; }
        tar xJf "$DL/linux-$LINUX_VERSION.tar.xz" -C "$BUILD"
    fi
    make -C "$src" -s defconfig > /dev/null 2>&1
    cooldown
    begin real.kernel_build
    for r in 1 2; do
        make -C "$src" -s clean > /dev/null 2>&1
        t=$(timed make -C "$src" -s -j"$NT" vmlinux)
        rec "linux $LINUX_VERSION defconfig vmlinux -j$NT" "$t" s lower
    done
    finish
}

real_ffmpeg() {
    local clip=$BUILD/media/bbb_1080p.mp4 t r
    [ -f "$clip" ] || { skip real.ffmpeg "no test clip"; return; }
    cooldown
    begin real.ffmpeg
    # name | seconds of clip | encoder options. The clip is 1080p30; fps = frames / wall time.
    local jobs=("x264-medium|60|-c:v libx264 -preset medium -crf 23"
                "x265-medium|20|-c:v libx265 -preset medium -crf 28"
                "svt-av1-p8|30|-c:v libsvtav1 -preset 8 -crf 35")
    for job in "${jobs[@]}"; do
        IFS='|' read -r name secs opts <<< "$job"
        for r in 1 2; do
            # shellcheck disable=SC2086
            t=$(timed ffmpeg -nostdin -hide_banner -y -t "$secs" -i "$clip" -an $opts -f null -)
            [ "$t" = FAIL ] && continue
            rec "$name 1080p fps" "$(echo "$secs * 30 / $t" | bc -l | xargs printf '%.2f')" fps higher
        done
    done
    finish
}

real_blender() {
    local B=$BUILD/blender/blender scene f out t
    [ -x "$B" ] || { skip real.blender "no blender"; return; }
    for scene in BMW27 classroom; do
        f=$(find "$BUILD/scenes" -iname "$scene*.blend" -not -path "*__MACOSX*" | sort | head -1)
        [ -n "$f" ] || { skip "real.blender-$scene" "no scene"; continue; }
        cooldown
        begin "real.blender-$scene"
        t=$(timed "$B" -b "$f" -E CYCLES -o "$RES/raw/blender-$scene-" -F PNG -f 1 -- --cycles-device CPU)
        rec "$scene CPU render" "$t" s lower
        if [ -n "${BENCH_BLENDER_GPU:-}" ]; then  # e.g. HIP, CUDA, OPTIX on a GPU Blender supports
            t=$(timed "$B" -b "$f" -E CYCLES -o "$RES/raw/blender-$scene-gpu-" -F PNG -f 1 -- --cycles-device "$BENCH_BLENDER_GPU")
            rec "$scene $BENCH_BLENDER_GPU render" "$t" s lower
        fi
        finish
    done
}

# poker_evolve: one generation of 2000 theory bots x 100 plays from the same generation-0 file, at every thread
# count. Results do not depend on the thread count, so the work is identical.
real_evolve() {
    local E=$BUILD/poker/build/poker_evolve W=$BUILD/evolve-work t s
    [ -x "$E" ] || { skip real.poker_evolve "no poker_evolve"; return; }
    rm -rf "$W" && mkdir -p "$W"
    "$E" init --db "$W/gen0.db" --bots 2000 --seed 1 --kind theory > /dev/null
    cooldown
    begin real.poker_evolve
    for t in $(threads_list); do
        rm -f "$W"/run.db*
        cp "$W/gen0.db" "$W/run.db"
        s=$(timed "$E" evolve --db "$W/run.db" --generations 1 --threads "$t" --plays 100)
        rec "generation (2000 bots x 100 plays) t=$t" "$s" s lower
    done
    finish
}
