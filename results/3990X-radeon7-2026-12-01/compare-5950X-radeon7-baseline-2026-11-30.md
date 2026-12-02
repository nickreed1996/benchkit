# 3990X-radeon7-2026-12-01 vs 5950X-radeon7-baseline-2026-11-30

- old: AMD Ryzen 9 5950X 16-Core Processor, 126 GB: 4 x 32 GB Unknown F4-4000C18-32GTZR @ 3600 MT/s, AMD Radeon VII (RADV VEGA20)
- new: AMD Ryzen Threadripper 3990X 64-Core Processor, 126 GB: 4 x 32 GB Unknown F4-4000C18-32GTZR @ 3600 MT/s (BIOS reports the 1800 MHz clock), AMD Radeon VII (RADV VEGA20)

Uplift > 1.00 means the new machine is better (for times: faster).

- old run note: 2026-12-01T05:45 GPU hang during ai.llama-prod at the stock 250 W limit (junction 120-123 C, edge ~55 C; amdgpu job timeout, reset failed). No ai.llama-prod numbers from that attempt; machine power-cycled. Tests before it (CPU, memory, real, ai.llama-8b, ai.llama-32b) ran at 250 W.
- old run note: 2026-12-01T16:55:54+00:00 GPU power cap 200 W (normally 250 W) for: ai_llama_prod ai_whisper ai_sd ai_torch gpu disk
- new run note: 2026-12-02T04:43:09+00:00 Threadripper 3990X, MSI TRX40 PRO 10G (no 10G card fitted), 4 x 32 GB G.Skill F4-4000C18 at DDR4-3600 (quad channel), 1 NUMA node (NPS1), one 980 PRO 1 TB, same Radeon VII. Memory checked first: stress-ng --vm 64 x 10 min with --verify, 0 failures.
- new run note: 2026-12-02T04:43:09+00:00 GPU capped at 200 W for the whole run (owner: the GPU always stays at 200 W). The baseline ran ai.llama-8b and ai.llama-32b at 250 W, so the GPU lines of those two tests are not like-for-like; everything else in the baseline ran at 200 W.
- new run note: 2026-12-02T04:46:49+00:00 GPU power cap 200 W (normally 200 W) for: inventory idle cpu mem real ai gpu disk
- new run note: 2026-12-02T05:09:44+00:00 Run stopped at ai.llama-8b-cpu: user ubuntu was not in the render/video groups, so Vulkan saw no GPU (ai.llama-8b-gpu failed) and Blender lacked libSM/libICE. Fixed both (setup.sh now handles them), removed the partial ai.* and real.blender entries, and reran real_blender ai gpu disk into this label. inventory/idle/cpu/mem/real results are from the first pass.
- new run note: 2026-12-02T05:13:00+00:00 GPU power cap 200 W (normally 200 W) for: real_blender ai gpu disk
- new run note: 2026-12-02T05:41:59+00:00 GPU power cap 200 W (normally 200 W) for: inventory
- new run note: 2026-12-02T05:42:49+00:00 inventory rerun after the GPU group fix so system.json names the GPU.

| test | metric | params | old | new | unit | uplift |
|---|---|---|---:|---:|---|---:|
| cpu.sysbench | events/s t=1 |  | 2,157 | 821 | events/s | 0.38x |
| cpu.7zip | total MIPS t=1 |  | 7,197 | 5,474 | MIPS | 0.76x |
| cpu.7zip | compress MIPS t=1 |  | 8,205 | 6,081 | MIPS | 0.74x |
| cpu.7zip | decompress MIPS t=1 |  | 6,188 | 4,867 | MIPS | 0.79x |
| cpu.7zip | total MIPS t=2 |  | 15,721 | 12,311 | MIPS | 0.78x |
| cpu.7zip | compress MIPS t=2 |  | 19,060 | 14,940 | MIPS | 0.78x |
| cpu.7zip | decompress MIPS t=2 |  | 12,382 | 9,681 | MIPS | 0.78x |
| cpu.7zip | total MIPS t=4 |  | 30,551 | 24,137 | MIPS | 0.79x |
| cpu.7zip | compress MIPS t=4 |  | 36,939 | 29,078 | MIPS | 0.79x |
| cpu.7zip | decompress MIPS t=4 |  | 24,164 | 19,196 | MIPS | 0.79x |
| cpu.7zip | total MIPS t=8 |  | 57,304 | 46,852 | MIPS | 0.82x |
| cpu.7zip | compress MIPS t=8 |  | 67,640 | 55,635 | MIPS | 0.82x |
| cpu.7zip | decompress MIPS t=8 |  | 46,969 | 38,068 | MIPS | 0.81x |
| cpu.7zip | total MIPS t=16 |  | 98,180 | 89,392 | MIPS | 0.91x |
| cpu.7zip | compress MIPS t=16 |  | 106,571 | 103,981 | MIPS | 0.98x |
| cpu.7zip | decompress MIPS t=16 |  | 89,788 | 74,802 | MIPS | 0.83x |
| cpu.7zip | total MIPS t=32 |  | 133,000 | 157,239 | MIPS | 1.18x |
| cpu.7zip | compress MIPS t=32 |  | 128,057 | 170,559 | MIPS | 1.33x |
| cpu.7zip | decompress MIPS t=32 |  | 137,943 | 143,920 | MIPS | 1.04x |
| cpu.openssl | sha256 MB/s t=1 |  | 2,355 | 2,051 | MB/s | 0.87x |
| cpu.openssl | aes-256-gcm MB/s t=1 |  | 5,792 | 4,516 | MB/s | 0.78x |
| cpu.openssl | rsa4096 sign/s t=1 |  | 319 | 295 | sign/s | 0.92x |
| cpu.stress-ng | cpu bogo-ops/s t=1 |  | 2,139 | 1,716 | bogo-ops/s | 0.80x |
| cpu.stress-ng | matrix bogo-ops/s t=1 |  | 3,954 | 3,545 | bogo-ops/s | 0.90x |
| cpu.stress-ng | vecmath bogo-ops/s t=1 |  | 6,380 | 5,151 | bogo-ops/s | 0.81x |
| cpu.stress-ng | cache bogo-ops/s t=1 |  | 950,197 | 612,162 | bogo-ops/s | 0.64x |
| mem.bandwidth | copy GB/s t=1 |  | 27.9 | 26.5 | GB/s | 0.95x |
| mem.bandwidth | scale GB/s t=1 |  | 26.4 | 26.0 | GB/s | 0.98x |
| mem.bandwidth | add GB/s t=1 |  | 30.2 | 29.4 | GB/s | 0.97x |
| mem.bandwidth | triad GB/s t=1 |  | 31.4 | 29.5 | GB/s | 0.94x |
| mem.latency | latency ns @ 16 KiB |  | 0.85 | 0.97 | ns | 0.88x |
| mem.latency | latency ns @ 32 KiB |  | 0.86 | 0.93 | ns | 0.92x |
| mem.latency | latency ns @ 64 KiB |  | 2.52 | 2.26 | ns | 1.12x |
| mem.latency | latency ns @ 128 KiB |  | 2.53 | 2.59 | ns | 0.98x |
| mem.latency | latency ns @ 256 KiB |  | 2.53 | 2.75 | ns | 0.92x |
| mem.latency | latency ns @ 512 KiB |  | 2.59 | 2.87 | ns | 0.90x |
| mem.latency | latency ns @ 1024 KiB |  | 8.21 | 7.31 | ns | 1.12x |
| mem.latency | latency ns @ 2048 KiB |  | 8.90 | 8.22 | ns | 1.08x |
| mem.latency | latency ns @ 4096 KiB |  | 9.40 | 8.65 | ns | 1.09x |
| mem.latency | latency ns @ 8192 KiB |  | 9.66 | 8.85 | ns | 1.09x |
| mem.latency | latency ns @ 16384 KiB |  | 9.79 | 9.70 | ns | 1.01x |
| mem.latency | latency ns @ 32768 KiB |  | 10.2 | 65.5 | ns | 0.16x |
| mem.latency | latency ns @ 65536 KiB |  | 49.0 | 75.7 | ns | 0.65x |
| mem.latency | latency ns @ 131072 KiB |  | 65.1 | 80.6 | ns | 0.81x |
| mem.latency | latency ns @ 262144 KiB |  | 73.3 | 83.8 | ns | 0.87x |
| mem.latency | latency ns @ 524288 KiB |  | 74.6 | 85.4 | ns | 0.87x |
| mem.latency | latency ns @ 1048576 KiB |  | 77.5 | 86.2 | ns | 0.90x |
| mem.latency | latency ns @ 2097152 KiB |  | 75.6 | 86.6 | ns | 0.87x |
| real.ffmpeg | x264-medium 1080p fps |  | 224 | 187 | fps | 0.84x |
| real.ffmpeg | x265-medium 1080p fps |  | 88.2 | 56.6 | fps | 0.64x |
| real.ffmpeg | svt-av1-p8 1080p fps |  | 78.1 | 60.1 | fps | 0.77x |
| real.poker_evolve | generation (2000 bots x 100 plays) t=1 |  | 99.0 | 126 | s | 0.78x |
| real.poker_evolve | generation (2000 bots x 100 plays) t=2 |  | 51.6 | 65.1 | s | 0.79x |
| real.poker_evolve | generation (2000 bots x 100 plays) t=4 |  | 27.8 | 34.2 | s | 0.81x |
| real.poker_evolve | generation (2000 bots x 100 plays) t=8 |  | 15.3 | 19.0 | s | 0.81x |
| real.poker_evolve | generation (2000 bots x 100 plays) t=16 |  | 9.35 | 11.3 | s | 0.83x |
| real.poker_evolve | generation (2000 bots x 100 plays) t=32 |  | 8.44 | 7.69 | s | 1.10x |
| real.blender-BMW27 | BMW27 CPU render |  | 27.1 | 11.5 | s | 2.36x |
| real.blender-classroom | classroom CPU render |  | 181 | 73.3 | s | 2.47x |
| ai.llama-8b-cpu | tg128 | t=1 ngl=0 | 4.50 | 2.91 | t/s | 0.65x |
| ai.llama-8b-cpu | tg128 | t=2 ngl=0 | 7.53 | 5.65 | t/s | 0.75x |
| ai.llama-8b-cpu | tg128 | t=4 ngl=0 | 9.76 | 10.3 | t/s | 1.05x |
| ai.llama-8b-cpu | tg128 | t=8 ngl=0 | 10.6 | 15.7 | t/s | 1.48x |
| ai.llama-8b-cpu | tg128 | t=16 ngl=0 | 10.2 | 17.7 | t/s | 1.74x |
| ai.llama-8b-cpu | tg128 | t=32 ngl=0 | 9.58 | 17.9 | t/s | 1.87x |
| ai.llama-8b-cpu | pp512 | t=8 ngl=0 | 70.2 | 57.0 | t/s | 0.81x |
| ai.llama-8b-cpu | pp512 | t=16 ngl=0 | 114 | 108 | t/s | 0.95x |
| ai.llama-8b-cpu | pp512 | t=32 ngl=0 | 111 | 186 | t/s | 1.68x |
| ai.llama-prod-parallel | prompt t/s, 1 parallel x 2048 |  | 198 | 194 | t/s | 0.98x |
| ai.llama-prod-parallel | generation t/s total, 1 parallel x 128 |  | 11.9 | 13.9 | t/s | 1.17x |
| ai.llama-prod-parallel | prompt t/s, 2 parallel x 2048 |  | 276 | 269 | t/s | 0.98x |
| ai.llama-prod-parallel | generation t/s total, 2 parallel x 128 |  | 16.4 | 21.6 | t/s | 1.31x |
| ai.llama-prod-parallel | prompt t/s, 4 parallel x 2048 |  | 272 | 266 | t/s | 0.98x |
| ai.llama-prod-parallel | generation t/s total, 4 parallel x 128 |  | 20.1 | 26.4 | t/s | 1.31x |
| ai.whisper | encoder ms (gpu) |  | 332 | 331 | ms | 1.00x |
| ai.whisper | transcribe 220s speech, x realtime (gpu) |  | 37.4 | 35.7 | x realtime | 0.95x |
| ai.whisper | encoder ms (cpu) |  | 3,334 | 1,485 | ms | 2.25x |
| ai.whisper | transcribe 220s speech, x realtime (cpu) |  | 6.92 | 12.6 | x realtime | 1.83x |
| ai.stable-diffusion | SD1.5 512x512 20 steps (vulkan) |  | 10.3 | 10.6 | s | 0.98x |
| ai.stable-diffusion | SD1.5 512x512 20 steps (cpu) |  | 77.9 | 64.7 | s | 1.20x |
| ai.pytorch-cpu | matmul 4096 fp32 GFLOPS (cpu) |  | 1,298 | 2,469 | GFLOPS | 1.90x |
| ai.pytorch-cpu | matmul 1024 bf16 GFLOPS (cpu) |  | 1.28 | 1.26 | GFLOPS | 0.98x |
| ai.pytorch-cpu | resnet50 inference bs32 fp32 img/s (cpu) |  | 40.9 | 44.8 | img/s | 1.09x |
| ai.pytorch-cpu | resnet50 training bs32 fp32 img/s (cpu) |  | 16.2 | 20.6 | img/s | 1.28x |
| ai.pytorch-cpu | bert-base-size encoder bs32 seq128 fp32 seq/s (cpu) |  | 48.0 | 88.4 | seq/s | 1.84x |
| gpu.vkpeak | fp32-scalar |  | 12,940 | 12,888 | GFLOPS | 1.00x |
| gpu.vkpeak | fp32-vec4 |  | 10,900 | 10,019 | GFLOPS | 0.92x |
| gpu.vkpeak | fp16-scalar |  | 6,075 | 5,621 | GFLOPS | 0.93x |
| gpu.vkpeak | fp16-vec4 |  | 21,601 | 19,691 | GFLOPS | 0.91x |
| gpu.vkpeak | fp64-scalar |  | 3,190 | 2,943 | GFLOPS | 0.92x |
| gpu.vkpeak | fp64-vec4 |  | 3,183 | 2,926 | GFLOPS | 0.92x |
| gpu.vkpeak | int32-scalar |  | 3,754 | 3,469 | GIOPS | 0.92x |
| gpu.vkpeak | int32-vec4 |  | 3,481 | 3,195 | GIOPS | 0.92x |
| gpu.vkpeak | int16-scalar |  | 5,628 | 5,308 | GIOPS | 0.94x |
| gpu.vkpeak | int16-vec4 |  | 18,666 | 17,532 | GIOPS | 0.94x |
| gpu.vkpeak | int64-scalar |  | 1,149 | 1,089 | GIOPS | 0.95x |
| gpu.vkpeak | int64-vec4 |  | 972 | 923 | GIOPS | 0.95x |
| gpu.vkpeak | int8-dotprod |  | 42,646 | 39,282 | GIOPS | 0.92x |
| gpu.vkpeak | copy-h2h |  | 22.4 | 19.6 | GBPS | 0.88x |
| gpu.vkpeak | copy-h2d |  | 22.4 | 20.5 | GBPS | 0.91x |
| gpu.vkpeak | copy-d2h |  | 4.46 | 21.6 | GBPS | 4.85x |
| gpu.vkpeak | copy-d2d |  | 387 | 387 | GBPS | 1.00x |
| disk.fio-models | seq read 1M QD32 MB/s | Samsung SSD 980 PRO with Heatsink 1TB | 7,022 | 6,568 | MB/s | 0.94x |
| disk.fio-models | seq write 1M QD32 MB/s | Samsung SSD 980 PRO with Heatsink 1TB | 5,156 | 5,156 | MB/s | 1.00x |
| disk.fio-models | rand read 4K QD1 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 17,554 | 22,288 | IOPS | 1.27x |
| disk.fio-models | rand read 4K QD1 p99 latency us | Samsung SSD 980 PRO with Heatsink 1TB | 55.0 | 43.0 | us | 1.28x |
| disk.fio-models | rand read 4K QD32x4 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 294,309 | 689,922 | IOPS | 2.34x |
| disk.fio-models | rand write 4K QD1 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 35,714 | 52,253 | IOPS | 1.46x |
| disk.fio-models | rand write 4K QD1 p99 latency us | Samsung SSD 980 PRO with Heatsink 1TB | 24.0 | 17.0 | us | 1.41x |
| disk.fio-models | rand write 4K QD32x4 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 230,041 | 441,613 | IOPS | 1.92x |
| disk.model-load | cold read Qwen2.5-32B-Instruct-Q4_K_M.gguf (19.85 GB) s |  | 6.97 | 8.45 | s | 0.83x |
| disk.model-load | cold read GB/s |  | 2.85 | 2.35 | GB/s | 0.82x |
| cpu.sysbench | events/s t=all |  | 35,297 | 50,803 | events/s | 1.44x |
| cpu.7zip | total MIPS t=cores |  | 98,180 | 239,124 | MIPS | 2.44x |
| cpu.7zip | compress MIPS t=cores |  | 106,571 | 233,184 | MIPS | 2.19x |
| cpu.7zip | decompress MIPS t=cores |  | 89,788 | 245,065 | MIPS | 2.73x |
| cpu.7zip | total MIPS t=all |  | 133,000 | 288,758 | MIPS | 2.17x |
| cpu.7zip | compress MIPS t=all |  | 128,057 | 211,685 | MIPS | 1.65x |
| cpu.7zip | decompress MIPS t=all |  | 137,943 | 365,831 | MIPS | 2.65x |
| cpu.openssl | sha256 MB/s t=all |  | 64,210 | 195,398 | MB/s | 3.04x |
| cpu.openssl | aes-256-gcm MB/s t=all |  | 77,922 | 226,951 | MB/s | 2.91x |
| cpu.openssl | rsa4096 sign/s t=all |  | 4,877 | 15,041 | sign/s | 3.08x |
| cpu.stress-ng | cpu bogo-ops/s t=all |  | 47,431 | 137,935 | bogo-ops/s | 2.91x |
| cpu.stress-ng | matrix bogo-ops/s t=all |  | 79,651 | 306,651 | bogo-ops/s | 3.85x |
| cpu.stress-ng | vecmath bogo-ops/s t=all |  | 133,801 | 384,296 | bogo-ops/s | 2.87x |
| cpu.stress-ng | cache bogo-ops/s t=all |  | 2,166,094 | 1,013,275 | bogo-ops/s | 0.47x |
| mem.bandwidth | copy GB/s t=cores |  | 27.9 | 52.3 | GB/s | 1.88x |
| mem.bandwidth | scale GB/s t=cores |  | 28.1 | 51.8 | GB/s | 1.84x |
| mem.bandwidth | add GB/s t=cores |  | 31.6 | 58.1 | GB/s | 1.84x |
| mem.bandwidth | triad GB/s t=cores |  | 31.7 | 58.6 | GB/s | 1.85x |
| mem.bandwidth | copy GB/s t=all |  | 26.8 | 50.8 | GB/s | 1.90x |
| mem.bandwidth | scale GB/s t=all |  | 27.0 | 50.4 | GB/s | 1.87x |
| mem.bandwidth | add GB/s t=all |  | 30.6 | 56.0 | GB/s | 1.83x |
| mem.bandwidth | triad GB/s t=all |  | 30.6 | 56.4 | GB/s | 1.84x |
| real.poker_evolve | generation (2000 bots x 100 plays) t=cores |  | 9.35 | 6.15 | s | 1.52x |
| real.poker_evolve | generation (2000 bots x 100 plays) t=all |  | 8.44 | 5.74 | s | 1.47x |
| ai.llama-8b-gpu | pp512 | t=cores ngl=99 | 499 | 536 | t/s | 1.07x |
| ai.llama-8b-gpu | tg128 | t=cores ngl=99 | 60.7 | 67.2 | t/s | 1.11x |
| ai.llama-8b-gpu | pp512 @ depth 8192 | t=cores ngl=99 | 263 | 276 | t/s | 1.05x |
| ai.llama-8b-gpu | tg128 @ depth 8192 | t=cores ngl=99 | 47.7 | 52.6 | t/s | 1.10x |
| ai.llama-8b-cpu | tg128 | t=cores ngl=0 | 10.2 | 16.7 | t/s | 1.63x |
| ai.llama-8b-cpu | tg128 | t=all ngl=0 | 9.58 | 14.6 | t/s | 1.52x |
| ai.llama-8b-cpu | pp512 | t=cores ngl=0 | 114 | 273 | t/s | 2.41x |
| ai.llama-8b-cpu | pp512 | t=all ngl=0 | 111 | 258 | t/s | 2.33x |
| ai.llama-32b-cpu | pp512 | t=cores ngl=0 | 25.8 | 59.3 | t/s | 2.30x |
| ai.llama-32b-cpu | tg64 | t=cores ngl=0 | 2.47 | 4.16 | t/s | 1.68x |
| ai.llama-32b-cpu | pp512 | t=all ngl=0 | 25.0 | 53.0 | t/s | 2.12x |
| ai.llama-32b-cpu | tg64 | t=all ngl=0 | 2.32 | 3.70 | t/s | 1.59x |
| ai.llama-32b-split | pp512 | t=cores ngl=44 | 88.0 | 89.9 | t/s | 1.02x |
| ai.llama-32b-split | tg64 | t=cores ngl=44 | 6.08 | 8.77 | t/s | 1.44x |
| ai.llama-prod | pp4096 | t=cores ngl=99 | 254 | 246 | t/s | 0.97x |
| ai.llama-prod | tg128 | t=cores ngl=99 | 12.3 | 14.0 | t/s | 1.14x |
| ai.llama-prod | pp4096 @ depth 32768 | t=cores ngl=99 | 154 | 153 | t/s | 1.00x |
| ai.llama-prod | tg128 @ depth 32768 | t=cores ngl=99 | 11.4 | 13.3 | t/s | 1.16x |
