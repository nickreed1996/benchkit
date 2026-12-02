# benchkit: 3990X-radeon7-2026-12-01

- **cpu**: AMD Ryzen Threadripper 3990X 64-Core Processor
- **memory**: 126 GB: 4 x 32 GB Unknown F4-4000C18-32GTZR @ 3600 MT/s (BIOS reports the 1800 MHz clock)
- **board**: Micro-Star International Co., Ltd. TRX40 PRO 10G (MS-7C60)
- **bios**: 1.81 (09/29/2021)
- **gpu**: AMD Radeon VII (RADV VEGA20)
- **gpu_pcie_link**: 8GT/s x16 (card max 8GT/s x16)
- **os**: Ubuntu 24.04.5 LTS
- **kernel**: 6.8.0-151-generic

## Notes

- 2026-12-02T04:43:09+00:00 Threadripper 3990X, MSI TRX40 PRO 10G (no 10G card fitted), 4 x 32 GB G.Skill F4-4000C18 at DDR4-3600 (quad channel), 1 NUMA node (NPS1), one 980 PRO 1 TB, same Radeon VII. Memory checked first: stress-ng --vm 64 x 10 min with --verify, 0 failures.
- 2026-12-02T04:43:09+00:00 GPU capped at 200 W for the whole run (owner: the GPU always stays at 200 W). The baseline ran ai.llama-8b and ai.llama-32b at 250 W, so the GPU lines of those two tests are not like-for-like; everything else in the baseline ran at 200 W.
- 2026-12-02T04:46:49+00:00 GPU power cap 200 W (normally 200 W) for: inventory idle cpu mem real ai gpu disk
- 2026-12-02T05:09:44+00:00 Run stopped at ai.llama-8b-cpu: user ubuntu was not in the render/video groups, so Vulkan saw no GPU (ai.llama-8b-gpu failed) and Blender lacked libSM/libICE. Fixed both (setup.sh now handles them), removed the partial ai.* and real.blender entries, and reran real_blender ai gpu disk into this label. inventory/idle/cpu/mem/real results are from the first pass.
- 2026-12-02T05:13:00+00:00 GPU power cap 200 W (normally 200 W) for: real_blender ai gpu disk
- 2026-12-02T05:41:59+00:00 GPU power cap 200 W (normally 200 W) for: inventory
- 2026-12-02T05:42:49+00:00 inventory rerun after the GPU group fix so system.json names the GPU.

| test | metric | params | median | unit | n | spread |
|---|---|---|---:|---|---:|---:|
| cpu.sysbench | events/s t=1 |  | 821 | events/s | 3 | 0.0% |
| cpu.sysbench | events/s t=128 |  | 50,803 | events/s | 3 | 1.5% |
| cpu.7zip | total MIPS t=1 |  | 5,474 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=1 |  | 6,081 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=1 |  | 4,867 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=2 |  | 12,311 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=2 |  | 14,940 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=2 |  | 9,681 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=4 |  | 24,137 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=4 |  | 29,078 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=4 |  | 19,196 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=8 |  | 46,852 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=8 |  | 55,635 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=8 |  | 38,068 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=16 |  | 89,392 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=16 |  | 103,981 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=16 |  | 74,802 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=32 |  | 157,239 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=32 |  | 170,559 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=32 |  | 143,920 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=64 |  | 239,124 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=64 |  | 233,184 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=64 |  | 245,065 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=128 |  | 288,758 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=128 |  | 211,685 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=128 |  | 365,831 | MIPS | 1 | 0.0% |
| cpu.openssl | sha256 MB/s t=1 |  | 2,051 | MB/s | 1 | 0.0% |
| cpu.openssl | aes-256-gcm MB/s t=1 |  | 4,516 | MB/s | 1 | 0.0% |
| cpu.openssl | rsa4096 sign/s t=1 |  | 295 | sign/s | 1 | 0.0% |
| cpu.openssl | sha256 MB/s t=128 |  | 195,398 | MB/s | 1 | 0.0% |
| cpu.openssl | aes-256-gcm MB/s t=128 |  | 226,951 | MB/s | 1 | 0.0% |
| cpu.openssl | rsa4096 sign/s t=128 |  | 15,041 | sign/s | 1 | 0.0% |
| cpu.stress-ng | cpu bogo-ops/s t=1 |  | 1,716 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | cpu bogo-ops/s t=128 |  | 137,935 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | matrix bogo-ops/s t=1 |  | 3,545 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | matrix bogo-ops/s t=128 |  | 306,651 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | vecmath bogo-ops/s t=1 |  | 5,151 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | vecmath bogo-ops/s t=128 |  | 384,296 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | cache bogo-ops/s t=1 |  | 612,162 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | cache bogo-ops/s t=128 |  | 1,013,275 | bogo-ops/s | 1 | 0.0% |
| mem.bandwidth | copy GB/s t=1 |  | 26.5 | GB/s | 2 | 0.0% |
| mem.bandwidth | scale GB/s t=1 |  | 26.0 | GB/s | 2 | 0.0% |
| mem.bandwidth | add GB/s t=1 |  | 29.4 | GB/s | 2 | 0.0% |
| mem.bandwidth | triad GB/s t=1 |  | 29.5 | GB/s | 2 | 0.0% |
| mem.bandwidth | copy GB/s t=64 |  | 52.3 | GB/s | 2 | 0.0% |
| mem.bandwidth | scale GB/s t=64 |  | 51.8 | GB/s | 2 | 0.0% |
| mem.bandwidth | add GB/s t=64 |  | 58.1 | GB/s | 2 | 0.0% |
| mem.bandwidth | triad GB/s t=64 |  | 58.6 | GB/s | 2 | 0.0% |
| mem.bandwidth | copy GB/s t=128 |  | 50.8 | GB/s | 2 | 0.2% |
| mem.bandwidth | scale GB/s t=128 |  | 50.4 | GB/s | 2 | 0.0% |
| mem.bandwidth | add GB/s t=128 |  | 56.0 | GB/s | 2 | 0.0% |
| mem.bandwidth | triad GB/s t=128 |  | 56.4 | GB/s | 2 | 0.0% |
| mem.latency | latency ns @ 16 KiB |  | 0.97 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 32 KiB |  | 0.93 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 64 KiB |  | 2.26 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 128 KiB |  | 2.59 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 256 KiB |  | 2.75 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 512 KiB |  | 2.87 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 1024 KiB |  | 7.31 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 2048 KiB |  | 8.22 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 4096 KiB |  | 8.65 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 8192 KiB |  | 8.85 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 16384 KiB |  | 9.70 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 32768 KiB |  | 65.5 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 65536 KiB |  | 75.7 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 131072 KiB |  | 80.6 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 262144 KiB |  | 83.8 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 524288 KiB |  | 85.4 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 1048576 KiB |  | 86.2 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 2097152 KiB |  | 86.6 | ns | 1 | 0.0% |
| real.kernel_build | linux 6.6.60 defconfig vmlinux -j128 |  | 35.9 | s | 2 | 0.5% |
| real.ffmpeg | x264-medium 1080p fps |  | 187 | fps | 2 | 3.2% |
| real.ffmpeg | x265-medium 1080p fps |  | 56.6 | fps | 2 | 0.4% |
| real.ffmpeg | svt-av1-p8 1080p fps |  | 60.1 | fps | 2 | 0.8% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=1 |  | 126 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=2 |  | 65.1 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=4 |  | 34.2 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=8 |  | 19.0 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=16 |  | 11.3 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=32 |  | 7.69 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=64 |  | 6.15 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=128 |  | 5.74 | s | 1 | 0.0% |
| real.blender-BMW27 | BMW27 CPU render |  | 11.5 | s | 1 | 0.0% |
| real.blender-classroom | classroom CPU render |  | 73.3 | s | 1 | 0.0% |
| ai.llama-8b-gpu | pp512 | t=64 ngl=99 | 536 | t/s | 1 | 0.0% |
| ai.llama-8b-gpu | tg128 | t=64 ngl=99 | 67.2 | t/s | 1 | 0.0% |
| ai.llama-8b-gpu | pp512 @ depth 8192 | t=64 ngl=99 | 276 | t/s | 1 | 0.0% |
| ai.llama-8b-gpu | tg128 @ depth 8192 | t=64 ngl=99 | 52.6 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=1 ngl=0 | 2.91 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=2 ngl=0 | 5.65 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=4 ngl=0 | 10.3 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=8 ngl=0 | 15.7 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=16 ngl=0 | 17.7 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=32 ngl=0 | 17.9 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=64 ngl=0 | 16.7 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=128 ngl=0 | 14.6 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | pp512 | t=8 ngl=0 | 57.0 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | pp512 | t=16 ngl=0 | 108 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | pp512 | t=32 ngl=0 | 186 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | pp512 | t=64 ngl=0 | 273 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | pp512 | t=128 ngl=0 | 258 | t/s | 1 | 0.0% |
| ai.llama-32b-cpu | pp512 | t=64 ngl=0 | 59.3 | t/s | 1 | 0.0% |
| ai.llama-32b-cpu | tg64 | t=64 ngl=0 | 4.16 | t/s | 1 | 0.0% |
| ai.llama-32b-cpu | pp512 | t=128 ngl=0 | 53.0 | t/s | 1 | 0.0% |
| ai.llama-32b-cpu | tg64 | t=128 ngl=0 | 3.70 | t/s | 1 | 0.0% |
| ai.llama-32b-split | pp512 | t=64 ngl=44 | 89.9 | t/s | 1 | 0.0% |
| ai.llama-32b-split | tg64 | t=64 ngl=44 | 8.77 | t/s | 1 | 0.0% |
| ai.llama-prod | pp4096 | t=64 ngl=99 | 246 | t/s | 1 | 0.0% |
| ai.llama-prod | tg128 | t=64 ngl=99 | 14.0 | t/s | 1 | 0.0% |
| ai.llama-prod | pp4096 @ depth 32768 | t=64 ngl=99 | 153 | t/s | 1 | 0.0% |
| ai.llama-prod | tg128 @ depth 32768 | t=64 ngl=99 | 13.3 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | prompt t/s, 1 parallel x 2048 |  | 194 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | generation t/s total, 1 parallel x 128 |  | 13.9 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | prompt t/s, 2 parallel x 2048 |  | 269 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | generation t/s total, 2 parallel x 128 |  | 21.6 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | prompt t/s, 4 parallel x 2048 |  | 266 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | generation t/s total, 4 parallel x 128 |  | 26.4 | t/s | 1 | 0.0% |
| ai.whisper | encoder ms (gpu) |  | 331 | ms | 1 | 0.0% |
| ai.whisper | transcribe 220s speech, x realtime (gpu) |  | 35.7 | x realtime | 2 | 0.7% |
| ai.whisper | encoder ms (cpu) |  | 1,485 | ms | 1 | 0.0% |
| ai.whisper | transcribe 220s speech, x realtime (cpu) |  | 12.6 | x realtime | 2 | 0.6% |
| ai.stable-diffusion | SD1.5 512x512 20 steps (vulkan) |  | 10.6 | s | 2 | 2.8% |
| ai.stable-diffusion | SD1.5 512x512 20 steps (cpu) |  | 64.7 | s | 1 | 0.0% |
| ai.pytorch-cpu | matmul 4096 fp32 GFLOPS (cpu) |  | 2,469 | GFLOPS | 1 | 0.0% |
| ai.pytorch-cpu | matmul 1024 bf16 GFLOPS (cpu) |  | 1.26 | GFLOPS | 1 | 0.0% |
| ai.pytorch-cpu | resnet50 inference bs32 fp32 img/s (cpu) |  | 44.8 | img/s | 1 | 0.0% |
| ai.pytorch-cpu | resnet50 training bs32 fp32 img/s (cpu) |  | 20.6 | img/s | 1 | 0.0% |
| ai.pytorch-cpu | bert-base-size encoder bs32 seq128 fp32 seq/s (cpu) |  | 88.4 | seq/s | 1 | 0.0% |
| gpu.vkpeak | fp32-scalar |  | 12,888 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | fp32-vec4 |  | 10,019 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | fp16-scalar |  | 5,621 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | fp16-vec4 |  | 19,691 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | fp64-scalar |  | 2,943 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | fp64-vec4 |  | 2,926 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | int32-scalar |  | 3,469 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int32-vec4 |  | 3,195 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int16-scalar |  | 5,308 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int16-vec4 |  | 17,532 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int64-scalar |  | 1,089 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int64-vec4 |  | 923 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int8-dotprod |  | 39,282 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | copy-h2h |  | 19.6 | GBPS | 1 | 0.0% |
| gpu.vkpeak | copy-h2d |  | 20.5 | GBPS | 1 | 0.0% |
| gpu.vkpeak | copy-d2h |  | 21.6 | GBPS | 1 | 0.0% |
| gpu.vkpeak | copy-d2d |  | 387 | GBPS | 1 | 0.0% |
| disk.fio-models | seq read 1M QD32 MB/s | Samsung SSD 980 PRO with Heatsink 1TB | 6,568 | MB/s | 1 | 0.0% |
| disk.fio-models | seq write 1M QD32 MB/s | Samsung SSD 980 PRO with Heatsink 1TB | 5,156 | MB/s | 1 | 0.0% |
| disk.fio-models | rand read 4K QD1 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 22,288 | IOPS | 1 | 0.0% |
| disk.fio-models | rand read 4K QD1 p99 latency us | Samsung SSD 980 PRO with Heatsink 1TB | 43.0 | us | 1 | 0.0% |
| disk.fio-models | rand read 4K QD32x4 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 689,922 | IOPS | 1 | 0.0% |
| disk.fio-models | rand write 4K QD1 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 52,253 | IOPS | 1 | 0.0% |
| disk.fio-models | rand write 4K QD1 p99 latency us | Samsung SSD 980 PRO with Heatsink 1TB | 17.0 | us | 1 | 0.0% |
| disk.fio-models | rand write 4K QD32x4 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 441,613 | IOPS | 1 | 0.0% |
| disk.model-load | cold read Qwen2.5-32B-Instruct-Q4_K_M.gguf (19.85 GB) s |  | 8.45 | s | 2 | 0.7% |
| disk.model-load | cold read GB/s |  | 2.35 | GB/s | 2 | 0.9% |

## Power and temperature per test

| test | s | CPU W avg | CPU W max | Tctl max | CPU MHz avg | GPU W avg | GPU junction max | VRAM GB | CPU Wh |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| inventory | 2 | 139 | 139 | 46.4 | 2,878 | 29.0 | 41.0 | 0.00 | 0.07 |
| idle | 60 | 43.0 | 59.3 | 41.9 | 2,227 | 29.0 | 41.0 | 0.00 | 0.72 |
| cpu.sysbench | 60 | 189 | 280 | 56.0 | 3,134 | 29.0 | 40.0 | 0.00 | 3.16 |
| cpu.7zip | 219 | 201 | 280 | 73.4 | 2,710 | 29.0 | 40.0 | 0.00 | 12.2 |
| cpu.openssl | 40 | 196 | 280 | 74.4 | 2,850 | 28.6 | 40.0 | 0.00 | 2.19 |
| cpu.stress-ng | 121 | 182 | 280 | 73.4 | 2,822 | 28.9 | 40.0 | 0.00 | 6.14 |
| mem.bandwidth | 31 | 180 | 278 | 58.6 | 2,881 | 28.8 | 41.0 | 0.00 | 1.57 |
| mem.latency | 20 | 110 | 113 | 53.4 | 2,237 | 28.6 | 40.0 | 0.00 | 0.60 |
| real.kernel_build | 80 | 208 | 282 | 74.1 | 2,866 | 28.7 | 41.0 | 0.00 | 4.59 |
| real.ffmpeg | 70 | 217 | 280 | 78.4 | 2,375 | 28.6 | 41.0 | 0.00 | 4.24 |
| real.poker_evolve | 276 | 132 | 240 | 68.9 | 2,323 | 28.9 | 41.0 | 0.00 | 10.1 |
| real.blender-BMW27 | 12 | 242 | 271 | 55.9 | 2,622 | 29.0 | 39.0 | 0.00 | 0.78 |
| real.blender-classroom | 73 | 277 | 280 | 63.8 | 2,746 | 29.0 | 39.0 | 0.00 | 5.64 |
| ai.llama-8b-gpu | 53 | 81.1 | 112 | 65.2 | 2,232 | 119 | 118 | 6.10 | 1.19 |
| ai.llama-8b-cpu | 308 | 178 | 280 | 85.6 | 2,476 | 29.0 | 48.0 | 0.00 | 15.3 |
| ai.llama-32b-cpu | 146 | 251 | 281 | 72.6 | 3,072 | 29.0 | 41.0 | 0.00 | 10.2 |
| ai.llama-32b-split | 41 | 160 | 255 | 71.0 | 2,538 | 99.2 | 115 | 13.7 | 1.82 |
| ai.llama-prod | 367 | 124 | 260 | 63.0 | 2,333 | 106 | 118 | 14.1 | 12.6 |
| ai.llama-prod-parallel | 110 | 168 | 274 | 63.1 | 2,636 | 90.3 | 117 | 13.9 | 5.15 |
| ai.whisper | 65 | 228 | 281 | 70.1 | 2,633 | 55.3 | 114 | 2.00 | 4.13 |
| ai.stable-diffusion | 86 | 224 | 280 | 70.0 | 2,732 | 53.7 | 116 | 2.20 | 5.35 |
| ai.pytorch-cpu | 46 | 193 | 273 | 75.5 | 2,860 | 29.0 | 43.0 | 0.00 | 2.46 |
| gpu.vkpeak | 84 | 54.3 | 107 | 58.8 | 2,224 | 144 | 117 | 0.60 | 1.27 |
| disk.fio-models | 152 | 119 | 149 | 58.4 | 2,380 | 29.0 | 49.0 | 0.00 | 5.02 |
| disk.kv-cache | skipped: no directory /srv/kv-cache |||||||||
| disk.model-load | 39 | 113 | 130 | 57.0 | 2,244 | 29.0 | 42.0 | 0.00 | 1.23 |
| inventory | 2 | 132 | 133 | 57.0 | 3,079 | 29.0 | 41.0 | 0.00 | 0.08 |
