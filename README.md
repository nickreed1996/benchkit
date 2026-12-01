# benchkit

A repeatable benchmark suite for Nick's compute machine, to see the real-world uplift from each hardware
change (Ryzen 9 5950X → Threadripper 3990X in late 2026, then a new GPU). It runs the same pinned versions of
every tool on every machine and keeps every result, so old and new numbers can be set side by side later.

## Run it on a machine

```bash
# 1. once per machine (sudo; the MAAS network reaches the internet only through the proxy)
cd ~/benchkit
BENCH_PROXY=http://10.10.10.2:8000 ./fetch.sh     # ~37 GB of models and inputs, resumable
BENCH_PROXY=http://10.10.10.2:8000 ./setup.sh     # apt packages + builds the pinned tools into build/

# 2. make the machine quiet (the runner refuses otherwise)
sudo systemctl stop llama-server

# 3. run everything (~2 hours), or name groups: inventory idle cpu mem real ai gpu disk
./bench.sh run --label 3990X-radeon7-2027-01-15
sudo systemctl start llama-server

# 4. compare with the baseline
./bench.sh compare results/5950X-radeon7-baseline results/3990X-radeon7-2027-01-15
```

`results/<label>/` holds everything: `summary.md` (all medians + power/temperature per test), `system.json`
and `system/` (what the machine was: DIMMs, BIOS, PCIe link, drivers, tool versions), `metrics.jsonl`
(every single measurement), `tests.jsonl`, `monitor.csv` (1 s samples of CPU package watts, Tctl, clocks,
GPU watts/temps/clock/VRAM, NVMe temps), `logs/` (full output of every tool) and `raw/` (llama-bench JSON,
fio JSON, rendered images).

## What it measures

| group | tests |
|---|---|
| inventory | lscpu, dmidecode (DIMMs, speeds, BIOS), PCIe link of the GPU, NUMA/topology, kernel, Mesa, governor, mitigations, tool versions |
| idle | 60 s of idle power and temperature |
| cpu | sysbench (1 thread / all), 7-Zip MIPS at 1,2,4,…,all threads (scaling curve), OpenSSL sha256 / AES-GCM / RSA-4096 (1 / all), stress-ng cpu, matrix, vecmath, cache |
| mem | STREAM-style copy/scale/add/triad GB/s (1 thread, all cores, all threads), pointer-chase latency 16 KiB → 2 GiB (L1, L2, L3, DRAM) |
| real | Linux 6.6 defconfig build, ffmpeg x264 / x265 / SVT-AV1 1080p encodes, Blender 4.2 Cycles CPU (BMW27, classroom), poker_evolve generation at every thread count |
| ai | llama.cpp: Llama 3.1 8B Q4_K_M on GPU (pp512, tg128, at 0 and 8K context) and CPU thread sweep; Qwen2.5 32B Q4_K_M on CPU and split CPU/GPU; the production Qwen3.8-Flash with llama-server's exact settings (pp4096/tg128 at 0 and 32K context) and 1/2/4 parallel requests (llama-batched-bench); whisper.cpp large-v3-turbo (GPU and CPU); stable-diffusion.cpp SD 1.5 (GPU and CPU); PyTorch CPU (matmul, ResNet-50 inference + training, BERT-base-sized encoder) |
| gpu | vkpeak: Vulkan FP32/FP16/FP64/INT peak throughput |
| disk | fio on each drive (seq 1M, random 4K at QD1 and QD32x4, read and write, p99 latency), cold read of a 20 GB model file |

Repeated measurements are kept; the report uses the median and shows the spread.

## Comparing fairly

- `versions.env` pins every tool (llama.cpp commit, whisper.cpp, stable-diffusion.cpp, vkpeak, Blender,
  kernel source, PyTorch, the poker source snapshot) and the test models. Change a pin only on purpose; then
  the old numbers are not comparable for that test.
- Everything builds with `-march=native` on the machine it runs on, as you would really use it.
- The thread sweeps go to the machine's own thread count (32 now, 128 on the 3990X). `compare` matches the
  same thread count on both machines, and also matches "all threads" against "all threads".
- `ai.llama-prod` uses the production settings as they were on the Radeon VII (`LLM_PROD_ARGS`:
  `-ncmoe 44` keeps 44 layers' experts on the CPU). After a GPU upgrade keep these for the like-for-like line,
  and add a run with the settings you would really use on the new card (a different label).
- Note BIOS settings that change results in the run label or alongside the results: memory speed / EXPO-XMP,
  PBO / power limits, and on Threadripper the NUMA mode (NPS1/NPS4). `system.json` records the DIMM speed and
  the NUMA node count, not the rest.
- A GPU PyTorch (ROCm or CUDA) is used when `build/venv-gpu` exists. Blender GPU rendering runs when
  `BENCH_BLENDER_GPU=HIP|CUDA|OPTIX` is set (Blender 4.x has no HIP support for the Radeon VII).

## Notes

- The download for Blender and the test clip comes from an official Blender mirror: download.blender.org
  refuses the MAAS proxy.
- The runner stops if the load average is above 1.5, llama-server is running or VRAM is in use; `--force`
  runs anyway and writes `forced.txt` into the results.

## Results so far

- `results/5950X-radeon7-baseline-2026-11-30`: Ryzen 9 5950X, 4 x 32 GB DDR4-3600 (dual channel), Radeon VII,
  MSI X570-A PRO. Report page: https://claude.ai/artifact/MLDTUenrGRrfsRugdPTvP5. The Radeon VII hung once
  (hot spot 120-123 C); the production-model, whisper, Stable Diffusion and vkpeak tests ran at a 200 W GPU
  limit afterwards (see `notes.txt` in the results).
