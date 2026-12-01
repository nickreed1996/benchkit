# shellcheck shell=bash
# GPU peak compute through Vulkan (vkpeak): FP32/FP16/FP64/INT throughput the hardware can reach.
group_gpu() {
    local V=$BUILD/vkpeak/build/vkpeak out
    [ -x "$V" ] || { skip gpu.vkpeak "no vkpeak"; return; }
    cooldown
    begin gpu.vkpeak
    out=$("$V" 0 2>&1)
    echo "$out" >> "$RES/logs/$CUR.log"
    # Lines look like "fp32-scalar  = 13456.78 GFLOPS" (or GIOPS / GB/s).
    while IFS=$'\t' read -r name value unit; do
        rec "$name" "$value" "$unit" higher
    done < <(echo "$out" | awk -F'=' 'NF==2 && $2 ~ /[0-9]/ {gsub(/^ +| +$/, "", $1); split($2, v, " "); if (v[1]+0 > 0) printf "%s\t%s\t%s\n", $1, v[1], v[2]}')
    finish
}
