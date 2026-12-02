#!/bin/bash
# Installs packages and builds the pinned tools into ./build. Safe to rerun (skips what is already built).
# Needs sudo. Behind a proxy: BENCH_PROXY=http://10.10.10.2:8000 ./setup.sh
# The downloads (models, Blender, kernel source, video clip) are fetched by ./fetch.sh.
set -euo pipefail
RES=/dev/null
. "$(dirname "$0")/lib/common.sh"
log() { echo "[$(date +%H:%M:%S)] $*"; }
mkdir -p "$BUILD" "$DL"
J=$NT
GITP=(); [ -n "$PROXY" ] && GITP=(-c "http.proxy=$PROXY")
export http_proxy=$PROXY https_proxy=$PROXY

log "apt packages"
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
    build-essential cmake ninja-build git curl jq bc time zstd unzip xz-utils \
    sysbench fio stress-ng 7zip ffmpeg lm-sensors hwloc numactl nvme-cli pciutils dmidecode \
    flex bison libelf-dev libssl-dev python3-venv python3-pip \
    libvulkan-dev spirv-headers glslc glslang-tools vulkan-tools mesa-vulkan-drivers \
    libsm6 libice6 libxi6 libxxf86vm1 libxrender1 libxkbcommon0 libgl1 > /dev/null

# Vulkan needs /dev/dri/renderD*; without these groups llama.cpp/whisper/sd see no GPU (only llvmpipe).
if ! id -nG | grep -qw render; then
    sudo usermod -aG render,video "$USER"
    log "added $USER to render,video: log out and back in (new ssh session) before ./bench.sh run"
fi

clone() {  # clone DIR URL REF
    local dir=$1 url=$2 ref=$3
    if [ ! -d "$dir/.git" ]; then git "${GITP[@]}" clone -q "$url" "$dir"; fi
    git -C "$dir" "${GITP[@]}" fetch -q --tags origin 2>/dev/null || true
    git -C "$dir" -c advice.detachedHead=false checkout -q "$ref"
    git -C "$dir" submodule -q update --init --recursive 2>/dev/null || true
}

log "own C tools"
gcc -O3 -march=native -fopenmp -o "$BUILD/membw" "$KIT/src/membw.c"
gcc -O2 -o "$BUILD/memlat" "$KIT/src/memlat.c"

log "llama.cpp $LLAMA_CPP_REF (Vulkan + CPU)"
clone "$BUILD/llama.cpp" https://github.com/ggml-org/llama.cpp "$LLAMA_CPP_REF"
if [ ! -x "$BUILD/llama.cpp/build/bin/llama-bench" ]; then
    cmake -S "$BUILD/llama.cpp" -B "$BUILD/llama.cpp/build" -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -DGGML_VULKAN=ON -DGGML_NATIVE=ON -DLLAMA_CURL=OFF > /dev/null
    ninja -C "$BUILD/llama.cpp/build" -j "$J" llama-bench llama-batched-bench llama-cli > /dev/null
fi

log "whisper.cpp $WHISPER_CPP_REF (Vulkan + CPU)"
clone "$BUILD/whisper.cpp" https://github.com/ggml-org/whisper.cpp "$WHISPER_CPP_REF"
if [ ! -x "$BUILD/whisper.cpp/build/bin/whisper-cli" ]; then
    cmake -S "$BUILD/whisper.cpp" -B "$BUILD/whisper.cpp/build" -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -DGGML_VULKAN=ON -DGGML_NATIVE=ON > /dev/null
    ninja -C "$BUILD/whisper.cpp/build" -j "$J" whisper-cli whisper-bench > /dev/null
fi

log "stable-diffusion.cpp $SD_CPP_REF (Vulkan) and a CPU-only build"
clone "$BUILD/sd.cpp" https://github.com/leejet/stable-diffusion.cpp "$SD_CPP_REF"
for v in vulkan cpu; do
    if [ ! -x "$BUILD/sd.cpp/build-$v/bin/sd" ] && [ ! -x "$BUILD/sd.cpp/build-$v/bin/sd-cli" ]; then
        flag=OFF; [ $v = vulkan ] && flag=ON
        cmake -S "$BUILD/sd.cpp" -B "$BUILD/sd.cpp/build-$v" -G Ninja -DCMAKE_BUILD_TYPE=Release \
            -DSD_VULKAN=$flag -DGGML_NATIVE=ON > /dev/null
        ninja -C "$BUILD/sd.cpp/build-$v" -j "$J" > /dev/null
    fi
done

log "vkpeak $VKPEAK_REF"
clone "$BUILD/vkpeak" https://github.com/nihui/vkpeak "$VKPEAK_REF"
if [ ! -x "$BUILD/vkpeak/build/vkpeak" ]; then
    cmake -S "$BUILD/vkpeak" -B "$BUILD/vkpeak/build" -G Ninja -DCMAKE_BUILD_TYPE=Release > /dev/null
    ninja -C "$BUILD/vkpeak/build" -j "$J" > /dev/null
fi

log "poker_evolve ($POKER_SRC)"
if [ ! -x "$BUILD/poker/build/poker_evolve" ]; then
    mkdir -p "$BUILD/poker/src"
    tar xzf "$KIT/assets/$POKER_SRC" -C "$BUILD/poker/src"
    cmake -S "$BUILD/poker/src" -B "$BUILD/poker/build" -G Ninja -DCMAKE_BUILD_TYPE=Release > /dev/null
    ninja -C "$BUILD/poker/build" -j "$J" poker_evolve > /dev/null
fi

log "PyTorch $TORCH_VERSION (CPU wheel) in build/venv"
if [ ! -x "$BUILD/venv/bin/python" ]; then python3 -m venv "$BUILD/venv"; fi
if ! "$BUILD/venv/bin/python" -c "import torch, torchvision" 2>/dev/null; then
    "$BUILD/venv/bin/pip" install -q ${PROXY:+--proxy "$PROXY"} --index-url https://download.pytorch.org/whl/cpu \
        "torch==$TORCH_VERSION" torchvision
fi

log "Blender $BLENDER_VERSION"
if [ ! -x "$BUILD/blender/blender" ] && [ -f "$DL/blender-$BLENDER_VERSION-linux-x64.tar.xz" ]; then
    mkdir -p "$BUILD/blender"
    tar xJf "$DL/blender-$BLENDER_VERSION-linux-x64.tar.xz" -C "$BUILD/blender" --strip-components=1
fi
for z in BMW27.blend.zip classroom.zip; do
    [ -f "$DL/$z" ] && unzip -q -n "$DL/$z" -d "$BUILD/scenes"
done

log "test media"
if [ -f "$DL/bbb_1080p.mp4.zip" ] && [ ! -f "$BUILD/media/bbb_1080p.mp4" ]; then
    mkdir -p "$BUILD/media"
    unzip -q -o -j "$DL/bbb_1080p.mp4.zip" -d "$BUILD/media"
    mv "$BUILD/media"/bbb_sunflower_1080p_30fps_normal.mp4 "$BUILD/media/bbb_1080p.mp4"
fi
if [ ! -f "$BUILD/media/speech.wav" ] && [ -f "$BUILD/whisper.cpp/samples/jfk.wav" ]; then
    # 20 x the 11 s JFK sample = 3m40s of speech, 16 kHz mono as whisper.cpp wants.
    mkdir -p "$BUILD/media"
    for i in $(seq 20); do echo "file '$BUILD/whisper.cpp/samples/jfk.wav'"; done > "$BUILD/media/list.txt"
    ffmpeg -loglevel error -f concat -safe 0 -i "$BUILD/media/list.txt" -ar 16000 -ac 1 "$BUILD/media/speech.wav"
fi
log "setup done"
