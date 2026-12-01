# shellcheck shell=bash
# AI: LLM inference (llama.cpp) on GPU, CPU and split, the production model with its server settings,
# speech-to-text (whisper.cpp), image generation (stable-diffusion.cpp), and PyTorch on the CPU.
LB=$BUILD/llama.cpp/build/bin/llama-bench

# lbench ARGS... - runs llama-bench, records "pp512" / "tg128" (with depth) per thread count, t/s.
lbench() {
    local out
    out=$("$LB" "$@" -o jsonl 2>>"$RES/logs/$CUR.log")
    echo "$out" | sed "s/^/{\"bench_test\":\"$CUR\",\"r\":/; s/\$/}/" >> "$RES/raw/llama-bench.jsonl"
    while IFS=$'\t' read -r kind depth threads ngl ts; do
        local name=$kind
        [ "$depth" != 0 ] && name="$kind @ depth $depth"
        rec "$name" "$ts" t/s higher "t=$threads ngl=$ngl"
    done < <(echo "$out" | jq -r 'select(.avg_ts != null) |
        [(if .n_prompt > 0 then "pp\(.n_prompt)" else "tg\(.n_gen)" end), .n_depth, .n_threads, .n_gpu_layers, .avg_ts] | @tsv')
}

group_ai() {
    ai_llama_small
    ai_llama_large
    ai_llama_prod
    ai_whisper
    ai_sd
    ai_torch
}

ai_llama_small() {
    local small=$MODELS/$LLM_SMALL t
    [ -x "$LB" ] || { skip ai.llama "no llama-bench"; return; }
    local cpu_threads=() tg_threads
    for t in $(threads_list); do [ "$t" -ge 8 ] && cpu_threads+=("$t"); done
    tg_threads=$(threads_list | tr ' ' ',' | sed 's/,$//')

    if [ -f "$small" ]; then
        cooldown
        begin ai.llama-8b-gpu
        lbench -m "$small" -dev Vulkan0 -ngl 99 -fa on -p 512 -n 128 -d 0,8192 -r 3
        finish
        cooldown
        begin ai.llama-8b-cpu
        lbench -m "$small" -dev none -ngl 0 -p 0 -n 128 -t "$tg_threads" -r 2
        lbench -m "$small" -dev none -ngl 0 -p 512 -n 0 -t "$(IFS=,; echo "${cpu_threads[*]}")" -r 2
        finish
    else skip ai.llama-8b "missing $small"; fi
}

ai_llama_large() {
    local large=$MODELS/$LLM_LARGE
    [ -x "$LB" ] || { skip ai.llama "no llama-bench"; return; }
    if [ -f "$large" ]; then
        cooldown
        begin ai.llama-32b-cpu
        lbench -m "$large" -dev none -ngl 0 -p 512 -n 64 -t "$NCORES,$NT" -r 2
        finish
        cooldown
        begin ai.llama-32b-split
        # 44 of 64 layers on the GPU fits 16 GB; a bigger GPU gets the full offload line too.
        lbench -m "$large" -dev Vulkan0 -ngl 44 -fa on -p 512 -n 64 -r 2
        # Full offload only when the model fits in VRAM with room for the context: RADV otherwise spills into
        # system RAM over PCIe and the number means little (3.9 t/s on the Radeon VII on 2026-11-30).
        local vram_total
        vram_total=$(cat /sys/class/drm/card*/device/mem_info_vram_total 2>/dev/null | sort -n | tail -1)
        if [ -n "$vram_total" ] && [ "$vram_total" -gt $(( $(stat -c %s "$large") * 11 / 10 )) ]; then
            lbench -m "$large" -dev Vulkan0 -ngl 99 -fa on -p 512 -n 64 -r 2
        else
            log "  full offload skipped: the model does not fit in VRAM"
        fi
        finish
    else skip ai.llama-32b "missing $large"; fi
}

ai_llama_prod() {
    [ -x "$LB" ] || { skip ai.llama "no llama-bench"; return; }
    if [ -f "$LLM_PROD" ]; then
        cooldown
        begin ai.llama-prod
        # shellcheck disable=SC2086
        lbench -m "$LLM_PROD" -dev Vulkan0 $LLM_PROD_ARGS -p 4096 -n 128 -d 0,32768 -t "$NCORES" -r 2
        finish
        cooldown
        begin ai.llama-prod-parallel
        # Like llama-server with 4 agents at once: aggregate speed for 1, 2 and 4 parallel requests.
        local out
        # shellcheck disable=SC2086
        out=$("$BUILD/llama.cpp/build/bin/llama-batched-bench" -m "$LLM_PROD" -dev Vulkan0 \
            $(echo "$LLM_PROD_ARGS" | sed 's/-ncmoe/--n-cpu-moe/') -t "$NCORES" -c 16384 -kvu \
            -npp 2048 -ntg 128 -npl 1,2,4 --output-format jsonl 2>>"$RES/logs/$CUR.log")
        echo "$out" >> "$RES/logs/$CUR.log"
        while IFS=$'\t' read -r pl spp stg; do
            rec "prompt t/s, $pl parallel x 2048" "$spp" t/s higher
            rec "generation t/s total, $pl parallel x 128" "$stg" t/s higher
        done < <(echo "$out" | jq -r 'select(.pl != null) | [.pl, .speed_pp, .speed_tg] | @tsv' 2>/dev/null)
        finish
    else skip ai.llama-prod "missing $LLM_PROD"; fi
}

ai_whisper() {
    local W=$BUILD/whisper.cpp/build/bin m=$MODELS/$WHISPER_MODEL wav=$BUILD/media/speech.wav out t secs
    [ -x "$W/whisper-cli" ] && [ -f "$m" ] || { skip ai.whisper "no whisper.cpp or model"; return; }
    secs=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$wav")
    cooldown
    begin ai.whisper
    for dev in gpu cpu; do
        local ng=(); [ $dev = cpu ] && ng=(-ng)
        out=$("$W/whisper-bench" -m "$m" -t "$NCORES" "${ng[@]}" 2>&1)
        echo "$out" >> "$RES/logs/$CUR.log"
        rec "encoder ms ($dev)" "$(echo "$out" | awk '/encode time/{print $5}' | head -1)" ms lower
        for r in 1 2; do
            t=$(timed "$W/whisper-cli" -m "$m" -f "$wav" -t "$NCORES" "${ng[@]}" -l en -nt)
            [ "$t" = FAIL ] && continue
            rec "transcribe ${secs%.*}s speech, x realtime ($dev)" "$(echo "$secs / $t" | bc -l | xargs printf '%.2f')" "x realtime" higher
        done
    done
    finish
}

ai_sd() {
    local m=$MODELS/$SD_MODEL v t bin
    [ -f "$m" ] || { skip ai.stable-diffusion "missing $m"; return; }
    cooldown
    begin ai.stable-diffusion
    for v in vulkan cpu; do
        bin=$(ls "$BUILD/sd.cpp/build-$v/bin/sd-cli" "$BUILD/sd.cpp/build-$v/bin/sd" 2>/dev/null | head -1)
        [ -n "$bin" ] || continue
        local reps=2; [ $v = cpu ] && reps=1
        for r in $(seq $reps); do
            t=$(timed "$bin" -m "$m" -p "a photograph of an astronaut riding a horse" -W 512 -H 512 --steps 20 \
                --seed 42 -t "$NCORES" -o "$RES/raw/sd-$v.png")
            rec "SD1.5 512x512 20 steps ($v)" "$t" s lower
        done
    done
    finish
}

ai_torch() {
    local py=$BUILD/venv/bin/python
    [ -x "$py" ] || { skip ai.pytorch "no venv"; return; }
    cooldown
    begin ai.pytorch-cpu
    while IFS=$'\t' read -r metric value unit better; do
        rec "$metric" "$value" "$unit" "$better"
    done < <("$py" "$KIT/lib/torch_bench.py" --device cpu 2>>"$RES/logs/$CUR.log")
    finish
    # A GPU build of PyTorch (ROCm or CUDA) in build/venv-gpu, when there is one.
    if [ -x "$BUILD/venv-gpu/bin/python" ]; then
        cooldown
        begin ai.pytorch-gpu
        while IFS=$'\t' read -r metric value unit better; do
            rec "$metric" "$value" "$unit" "$better"
        done < <("$BUILD/venv-gpu/bin/python" "$KIT/lib/torch_bench.py" --device cuda 2>>"$RES/logs/$CUR.log")
        finish
    fi
}
