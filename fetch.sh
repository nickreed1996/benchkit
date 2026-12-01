#!/bin/bash
# Downloads the test models and inputs (about 37 GB). Resumable; rerun to finish a broken download.
# Behind a proxy: BENCH_PROXY=http://10.10.10.2:8000 ./fetch.sh
set -uo pipefail
RES=/dev/null
. "$(dirname "$0")/lib/common.sh"
mkdir -p "$DL" "$MODELS"
P=(); [ -n "$PROXY" ] && P=(-x "$PROXY")
get() {  # get URL FILE
    if [ -f "$2" ] && [ ! -f "$2.part" ]; then echo "have $2"; return; fi
    echo "== $1"
    touch "$2.part"
    if curl -fL --retry 5 --retry-delay 5 -C - "${P[@]}" -o "$2" "$1"; then rm -f "$2.part"; else echo "FAIL $2"; fi
}
HF=https://huggingface.co
get $HF/bartowski/Meta-Llama-3.1-8B-Instruct-GGUF/resolve/main/$LLM_SMALL "$MODELS/$LLM_SMALL"
get $HF/bartowski/Qwen2.5-32B-Instruct-GGUF/resolve/main/$LLM_LARGE "$MODELS/$LLM_LARGE"
get $HF/ggerganov/whisper.cpp/resolve/main/$WHISPER_MODEL "$MODELS/$WHISPER_MODEL"
get $HF/second-state/stable-diffusion-v1-5-GGUF/resolve/main/stable-diffusion-v1-5-pruned-emaonly-Q8_0.gguf "$MODELS/$SD_MODEL"
get https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-$LINUX_VERSION.tar.xz "$DL/linux-$LINUX_VERSION.tar.xz"
# download.blender.org refuses proxies; any official Blender mirror has the same files.
B=https://ftp.nluug.nl/pub/graphics/blender
get $B/release/Blender${BLENDER_VERSION%.*}/blender-$BLENDER_VERSION-linux-x64.tar.xz "$DL/blender-$BLENDER_VERSION-linux-x64.tar.xz"
get $B/demo/test/BMW27.blend.zip "$DL/BMW27.blend.zip"
get $B/demo/test/classroom.zip "$DL/classroom.zip"
get $B/demo/movies/BBB/bbb_sunflower_1080p_30fps_normal.mp4.zip "$DL/bbb_1080p.mp4.zip"
echo "sha256 of everything (compare with checksums.txt from the earlier machine):"
(cd "$MODELS" && sha256sum $LLM_SMALL $LLM_LARGE $WHISPER_MODEL $SD_MODEL 2>/dev/null)
(cd "$DL" && sha256sum linux-*.tar.xz blender-*.tar.xz *.zip 2>/dev/null)
