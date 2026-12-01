# benchkit: 

- **cpu**: AMD Ryzen 9 5950X 16-Core Processor
- **memory**: 126 GB: 4 x 32 GB Unknown F4-4000C18-32GTZR @ 3600 MT/s
- **board**: Micro-Star International Co., Ltd. X570-A PRO (MS-7C37)
- **bios**: H.C0 (01/25/2021)
- **gpu**: AMD Radeon VII (RADV VEGA20)
- **gpu_pcie_link**: 8GT/s x16 (card max 8GT/s x16)
- **os**: Ubuntu 24.04.5 LTS
- **kernel**: 6.8.0-151-generic

## Notes

- 2026-12-01T05:45 GPU hang during ai.llama-prod at the stock 250 W limit (junction 120-123 C, edge ~55 C; amdgpu job timeout, reset failed). No ai.llama-prod numbers from that attempt; machine power-cycled. Tests before it (CPU, memory, real, ai.llama-8b, ai.llama-32b) ran at 250 W.
- 2026-12-01T16:55:54+00:00 GPU power cap 200 W (normally 250 W) for: ai_llama_prod ai_whisper ai_sd ai_torch gpu disk

| test | metric | params | median | unit | n | spread |
|---|---|---|---:|---|---:|---:|
| cpu.sysbench | events/s t=1 |  | 2,157 | events/s | 3 | 4.2% |
| cpu.sysbench | events/s t=32 |  | 35,297 | events/s | 3 | 0.3% |
| cpu.7zip | total MIPS t=1 |  | 7,197 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=1 |  | 8,205 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=1 |  | 6,188 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=2 |  | 15,721 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=2 |  | 19,060 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=2 |  | 12,382 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=4 |  | 30,551 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=4 |  | 36,939 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=4 |  | 24,164 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=8 |  | 57,304 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=8 |  | 67,640 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=8 |  | 46,969 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=16 |  | 98,180 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=16 |  | 106,571 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=16 |  | 89,788 | MIPS | 1 | 0.0% |
| cpu.7zip | total MIPS t=32 |  | 133,000 | MIPS | 1 | 0.0% |
| cpu.7zip | compress MIPS t=32 |  | 128,057 | MIPS | 1 | 0.0% |
| cpu.7zip | decompress MIPS t=32 |  | 137,943 | MIPS | 1 | 0.0% |
| cpu.openssl | sha256 MB/s t=1 |  | 2,355 | MB/s | 1 | 0.0% |
| cpu.openssl | aes-256-gcm MB/s t=1 |  | 5,792 | MB/s | 1 | 0.0% |
| cpu.openssl | rsa4096 sign/s t=1 |  | 319 | sign/s | 1 | 0.0% |
| cpu.openssl | sha256 MB/s t=32 |  | 64,210 | MB/s | 1 | 0.0% |
| cpu.openssl | aes-256-gcm MB/s t=32 |  | 77,922 | MB/s | 1 | 0.0% |
| cpu.openssl | rsa4096 sign/s t=32 |  | 4,877 | sign/s | 1 | 0.0% |
| cpu.stress-ng | cpu bogo-ops/s t=1 |  | 2,139 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | cpu bogo-ops/s t=32 |  | 47,431 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | matrix bogo-ops/s t=1 |  | 3,954 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | matrix bogo-ops/s t=32 |  | 79,651 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | vecmath bogo-ops/s t=1 |  | 6,380 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | vecmath bogo-ops/s t=32 |  | 133,801 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | cache bogo-ops/s t=1 |  | 950,197 | bogo-ops/s | 1 | 0.0% |
| cpu.stress-ng | cache bogo-ops/s t=32 |  | 2,166,094 | bogo-ops/s | 1 | 0.0% |
| mem.bandwidth | copy GB/s t=1 |  | 27.9 | GB/s | 2 | 0.4% |
| mem.bandwidth | scale GB/s t=1 |  | 26.4 | GB/s | 2 | 0.4% |
| mem.bandwidth | add GB/s t=1 |  | 30.2 | GB/s | 2 | 0.7% |
| mem.bandwidth | triad GB/s t=1 |  | 31.4 | GB/s | 2 | 0.3% |
| mem.bandwidth | copy GB/s t=16 |  | 27.9 | GB/s | 2 | 0.4% |
| mem.bandwidth | scale GB/s t=16 |  | 28.1 | GB/s | 2 | 0.0% |
| mem.bandwidth | add GB/s t=16 |  | 31.6 | GB/s | 2 | 0.0% |
| mem.bandwidth | triad GB/s t=16 |  | 31.7 | GB/s | 2 | 0.0% |
| mem.bandwidth | copy GB/s t=32 |  | 26.8 | GB/s | 2 | 0.0% |
| mem.bandwidth | scale GB/s t=32 |  | 27.0 | GB/s | 2 | 0.0% |
| mem.bandwidth | add GB/s t=32 |  | 30.6 | GB/s | 2 | 0.0% |
| mem.bandwidth | triad GB/s t=32 |  | 30.6 | GB/s | 2 | 0.0% |
| mem.latency | latency ns @ 16 KiB |  | 0.85 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 32 KiB |  | 0.86 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 64 KiB |  | 2.52 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 128 KiB |  | 2.53 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 256 KiB |  | 2.53 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 512 KiB |  | 2.59 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 1024 KiB |  | 8.21 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 2048 KiB |  | 8.90 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 4096 KiB |  | 9.40 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 8192 KiB |  | 9.66 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 16384 KiB |  | 9.79 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 32768 KiB |  | 10.2 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 65536 KiB |  | 49.0 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 131072 KiB |  | 65.1 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 262144 KiB |  | 73.3 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 524288 KiB |  | 74.6 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 1048576 KiB |  | 77.5 | ns | 1 | 0.0% |
| mem.latency | latency ns @ 2097152 KiB |  | 75.6 | ns | 1 | 0.0% |
| real.kernel_build | linux 6.6.60 defconfig vmlinux -j32 |  | 65.6 | s | 2 | 0.2% |
| real.ffmpeg | x264-medium 1080p fps |  | 224 | fps | 2 | 0.4% |
| real.ffmpeg | x265-medium 1080p fps |  | 88.2 | fps | 2 | 0.7% |
| real.ffmpeg | svt-av1-p8 1080p fps |  | 78.1 | fps | 2 | 0.9% |
| real.blender-BMW27 | BMW27 CPU render |  | 27.1 | s | 1 | 0.0% |
| real.blender-classroom | classroom CPU render |  | 181 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=1 |  | 99.0 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=2 |  | 51.6 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=4 |  | 27.8 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=8 |  | 15.3 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=16 |  | 9.35 | s | 1 | 0.0% |
| real.poker_evolve | generation (2000 bots x 100 plays) t=32 |  | 8.44 | s | 1 | 0.0% |
| ai.llama-8b-gpu | pp512 | t=16 ngl=99 | 499 | t/s | 1 | 0.0% |
| ai.llama-8b-gpu | tg128 | t=16 ngl=99 | 60.7 | t/s | 1 | 0.0% |
| ai.llama-8b-gpu | pp512 @ depth 8192 | t=16 ngl=99 | 263 | t/s | 1 | 0.0% |
| ai.llama-8b-gpu | tg128 @ depth 8192 | t=16 ngl=99 | 47.7 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=1 ngl=0 | 4.50 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=2 ngl=0 | 7.53 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=4 ngl=0 | 9.76 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=8 ngl=0 | 10.6 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=16 ngl=0 | 10.2 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | tg128 | t=32 ngl=0 | 9.58 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | pp512 | t=8 ngl=0 | 70.2 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | pp512 | t=16 ngl=0 | 114 | t/s | 1 | 0.0% |
| ai.llama-8b-cpu | pp512 | t=32 ngl=0 | 111 | t/s | 1 | 0.0% |
| ai.llama-32b-cpu | pp512 | t=16 ngl=0 | 25.8 | t/s | 1 | 0.0% |
| ai.llama-32b-cpu | tg64 | t=16 ngl=0 | 2.47 | t/s | 1 | 0.0% |
| ai.llama-32b-cpu | pp512 | t=32 ngl=0 | 25.0 | t/s | 1 | 0.0% |
| ai.llama-32b-cpu | tg64 | t=32 ngl=0 | 2.32 | t/s | 1 | 0.0% |
| ai.llama-32b-split | pp512 | t=16 ngl=44 | 88.0 | t/s | 1 | 0.0% |
| ai.llama-32b-split | tg64 | t=16 ngl=44 | 6.08 | t/s | 1 | 0.0% |
| ai.llama-32b-split | pp512 | t=16 ngl=99 | 24.8 | t/s | 1 | 0.0% |
| ai.llama-32b-split | tg64 | t=16 ngl=99 | 3.92 | t/s | 1 | 0.0% |
| ai.llama-prod | pp4096 | t=16 ngl=99 | 254 | t/s | 1 | 0.0% |
| ai.llama-prod | tg128 | t=16 ngl=99 | 12.3 | t/s | 1 | 0.0% |
| ai.llama-prod | pp4096 @ depth 32768 | t=16 ngl=99 | 154 | t/s | 1 | 0.0% |
| ai.llama-prod | tg128 @ depth 32768 | t=16 ngl=99 | 11.4 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | prompt t/s, 1 parallel x 2048 |  | 198 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | generation t/s total, 1 parallel x 128 |  | 11.9 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | prompt t/s, 2 parallel x 2048 |  | 276 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | generation t/s total, 2 parallel x 128 |  | 16.4 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | prompt t/s, 4 parallel x 2048 |  | 272 | t/s | 1 | 0.0% |
| ai.llama-prod-parallel | generation t/s total, 4 parallel x 128 |  | 20.1 | t/s | 1 | 0.0% |
| ai.whisper | encoder ms (gpu) |  | 332 | ms | 1 | 0.0% |
| ai.whisper | transcribe 220s speech, x realtime (gpu) |  | 37.4 | x realtime | 2 | 4.0% |
| ai.whisper | encoder ms (cpu) |  | 3,334 | ms | 1 | 0.0% |
| ai.whisper | transcribe 220s speech, x realtime (cpu) |  | 6.92 | x realtime | 2 | 0.1% |
| ai.stable-diffusion | SD1.5 512x512 20 steps (vulkan) |  | 10.3 | s | 2 | 3.0% |
| ai.stable-diffusion | SD1.5 512x512 20 steps (cpu) |  | 77.9 | s | 1 | 0.0% |
| ai.pytorch-cpu | matmul 4096 fp32 GFLOPS (cpu) |  | 1,298 | GFLOPS | 3 | 1.0% |
| gpu.vkpeak | fp32-scalar |  | 12,940 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | fp32-vec4 |  | 10,900 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | fp16-scalar |  | 6,075 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | fp16-vec4 |  | 21,601 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | fp64-scalar |  | 3,190 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | fp64-vec4 |  | 3,183 | GFLOPS | 1 | 0.0% |
| gpu.vkpeak | int32-scalar |  | 3,754 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int32-vec4 |  | 3,481 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int16-scalar |  | 5,628 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int16-vec4 |  | 18,666 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int64-scalar |  | 1,149 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int64-vec4 |  | 972 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | int8-dotprod |  | 42,646 | GIOPS | 1 | 0.0% |
| gpu.vkpeak | copy-h2h |  | 22.4 | GBPS | 1 | 0.0% |
| gpu.vkpeak | copy-h2d |  | 22.4 | GBPS | 1 | 0.0% |
| gpu.vkpeak | copy-d2h |  | 4.46 | GBPS | 1 | 0.0% |
| gpu.vkpeak | copy-d2d |  | 387 | GBPS | 1 | 0.0% |
| disk.fio-models | seq read 1M QD32 MB/s | Samsung SSD 980 PRO with Heatsink 1TB | 7,022 | MB/s | 1 | 0.0% |
| disk.fio-models | seq write 1M QD32 MB/s | Samsung SSD 980 PRO with Heatsink 1TB | 5,156 | MB/s | 1 | 0.0% |
| disk.fio-models | rand read 4K QD1 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 17,554 | IOPS | 1 | 0.0% |
| disk.fio-models | rand read 4K QD1 p99 latency us | Samsung SSD 980 PRO with Heatsink 1TB | 55.0 | us | 1 | 0.0% |
| disk.fio-models | rand read 4K QD32x4 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 294,309 | IOPS | 1 | 0.0% |
| disk.fio-models | rand write 4K QD1 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 35,714 | IOPS | 1 | 0.0% |
| disk.fio-models | rand write 4K QD1 p99 latency us | Samsung SSD 980 PRO with Heatsink 1TB | 24.0 | us | 1 | 0.0% |
| disk.fio-models | rand write 4K QD32x4 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 230,041 | IOPS | 1 | 0.0% |
| disk.model-load | cold read Qwen2.5-32B-Instruct-Q4_K_M.gguf (19.85 GB) s |  | 6.97 | s | 4 | 0.1% |
| disk.model-load | cold read GB/s |  | 2.85 | GB/s | 4 | 0.4% |
| ai.pytorch-cpu | matmul 1024 bf16 GFLOPS (cpu) |  | 1.28 | GFLOPS | 2 | 1.6% |
| ai.pytorch-cpu | resnet50 inference bs32 fp32 img/s (cpu) |  | 40.9 | img/s | 2 | 1.4% |
| disk.fio-kv-cache | seq read 1M QD32 MB/s | Samsung SSD 980 PRO with Heatsink 1TB | 6,759 | MB/s | 1 | 0.0% |
| disk.fio-kv-cache | seq write 1M QD32 MB/s | Samsung SSD 980 PRO with Heatsink 1TB | 5,171 | MB/s | 1 | 0.0% |
| disk.fio-kv-cache | rand read 4K QD1 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 17,088 | IOPS | 1 | 0.0% |
| disk.fio-kv-cache | rand read 4K QD1 p99 latency us | Samsung SSD 980 PRO with Heatsink 1TB | 53.0 | us | 1 | 0.0% |
| disk.fio-kv-cache | rand read 4K QD32x4 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 294,105 | IOPS | 1 | 0.0% |
| disk.fio-kv-cache | rand write 4K QD1 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 33,007 | IOPS | 1 | 0.0% |
| disk.fio-kv-cache | rand write 4K QD1 p99 latency us | Samsung SSD 980 PRO with Heatsink 1TB | 27.0 | us | 1 | 0.0% |
| disk.fio-kv-cache | rand write 4K QD32x4 IOPS | Samsung SSD 980 PRO with Heatsink 1TB | 229,398 | IOPS | 1 | 0.0% |
| ai.pytorch-cpu | resnet50 training bs32 fp32 img/s (cpu) |  | 16.2 | img/s | 1 | 0.0% |
| ai.pytorch-cpu | bert-base-size encoder bs32 seq128 fp32 seq/s (cpu) |  | 48.0 | seq/s | 1 | 0.0% |

## Power and temperature per test

| test | s | CPU W avg | CPU W max | Tctl max | CPU MHz avg | GPU W avg | GPU junction max | VRAM GB | CPU Wh |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| inventory | 1 | 74.5 | 74.5 | 45.4 | 3,322 | 23.0 | 36.0 | 0.00 | 0.03 |
| idle | 60 | 28.0 | 52.0 | 41.8 | 2,283 | 23.1 | 36.0 | 0.00 | 0.47 |
| cpu.sysbench | 60 | 98.2 | 142 | 60.4 | 3,452 | 23.0 | 35.0 | 0.00 | 1.64 |
| cpu.7zip | 117 | 102 | 142 | 69.8 | 3,146 | 23.1 | 35.0 | 0.00 | 3.32 |
| cpu.openssl | 40 | 97.5 | 142 | 66.0 | 3,302 | 23.0 | 34.0 | 0.00 | 1.09 |
| cpu.stress-ng | 120 | 94.7 | 138 | 65.4 | 3,275 | 23.2 | 34.0 | 0.00 | 3.17 |
| mem.bandwidth | 40 | 95.3 | 126 | 53.4 | 3,372 | 23.4 | 34.0 | 0.00 | 1.05 |
| mem.latency | 16 | 52.9 | 64.6 | 49.2 | 2,393 | 23.5 | 34.0 | 0.00 | 0.23 |
| real.kernel_build | 136 | 126 | 142 | 67.2 | 3,821 | 23.4 | 34.0 | 0.00 | 4.77 |
| real.ffmpeg | 53 | 125 | 140 | 68.1 | 3,803 | 23.3 | 34.0 | 0.00 | 1.84 |
| real.blender-BMW27 | 27 | 129 | 133 | 60.2 | 3,896 | 23.6 | 34.0 | 0.00 | 0.98 |
| real.blender-classroom | 181 | 133 | 135 | 63.8 | 3,915 | 23.2 | 34.0 | 0.00 | 6.72 |
| real.poker_evolve | 212 | 75.2 | 132 | 73.9 | 2,561 | 23.0 | 34.0 | 0.00 | 4.42 |
| ai.llama-8b-gpu | 56 | 37.9 | 56.0 | 49.6 | 2,380 | 137 | 120 | 6.10 | 0.59 |
| ai.llama-8b-cpu | 251 | 102 | 142 | 77.4 | 2,958 | 23.1 | 45.0 | 0.00 | 7.09 |
| ai.llama-32b-cpu | 244 | 121 | 132 | 60.9 | 3,531 | 23.1 | 35.0 | 0.00 | 8.24 |
| ai.llama-32b-split | 154 | 57.6 | 117 | 56.4 | 2,527 | 112 | 123 | 17.0 | 2.47 |
| ai.llama-prod | 346 | 56.8 | 113 | 54.1 | 2,637 | 108 | 119 | 14.1 | 5.46 |
| ai.llama-prod-parallel | 119 | 77.7 | 118 | 57.1 | 2,969 | 79.6 | 115 | 14.7 | 2.57 |
| ai.whisper | 99 | 105 | 123 | 57.5 | 3,114 | 38.5 | 115 | 2.00 | 2.91 |
| ai.stable-diffusion | 99 | 96.5 | 122 | 56.2 | 2,887 | 47.5 | 114 | 2.20 | 2.64 |
| ai.pytorch-cpu | 1140 | 57.5 | 109 | 58.0 | 2,403 | 24.1 | 38.0 | 0.00 | 18.2 |
| gpu.vkpeak | 82 | 30.8 | 49.2 | 43.9 | 2,348 | 140 | 116 | 4.80 | 0.70 |
| disk.fio-models | 147 | 61.2 | 88.9 | 51.9 | 2,604 | 24.0 | 44.0 | 0.00 | 2.50 |
| disk.model-load | 23 | 58.1 | 64.3 | 54.4 | 2,485 | 24.0 | 35.0 | 0.00 | 0.38 |
| ai.pytorch-cpu | 31 | 70.5 | 121 | 55.2 | 2,804 | 24.1 | 34.0 | 0.00 | 0.60 |
| disk.fio-kv-cache | 147 | 61.2 | 89.1 | 54.2 | 2,646 | 24.3 | 34.0 | 0.00 | 2.50 |
| disk.model-load | 18 | 58.4 | 82.7 | 54.9 | 2,532 | 24.1 | 33.0 | 0.00 | 0.29 |
| ai.pytorch-cpu | 53 | 85.4 | 122 | 55.0 | 2,973 | 24.1 | 33.0 | 0.00 | 1.26 |
