#!/usr/bin/env python3
"""PyTorch throughput: matmul, ResNet-50 inference and training, a BERT-base-sized transformer encoder.

No downloads: models are randomly initialised (speed does not depend on the weights).
Prints tab-separated lines: metric, value, unit, better.  usage: torch_bench.py --device cpu|cuda
"""
import argparse
import sys
import time

import torch
import torchvision

ap = argparse.ArgumentParser()
ap.add_argument("--device", default="cpu")
args = ap.parse_args()
dev = torch.device(args.device)
tag = "cpu" if args.device == "cpu" else "gpu"
print(f"torch {torch.__version__}, threads {torch.get_num_threads()}, device {dev}", file=sys.stderr)
if args.device != "cpu":
    print(torch.cuda.get_device_name(0), file=sys.stderr)


def sync():
    if dev.type == "cuda":
        torch.cuda.synchronize()


def bench(fn, warmup, iters):
    for _ in range(warmup):
        fn()
    sync()
    best = float("inf")
    for _ in range(3):
        t = time.perf_counter()
        for _ in range(iters):
            fn()
        sync()
        best = min(best, (time.perf_counter() - t) / iters)
    return best


def out(metric, value, unit, better="higher"):
    print(f"{metric} ({tag})\t{value:.2f}\t{unit}\t{better}", flush=True)


big = dev.type == "cuda"
# Without native bf16 (AVX512_BF16 / AMX) PyTorch's CPU bf16 matmul runs on one core and takes minutes at 4096,
# so such CPUs get a small bf16 test: it still shows how slow bf16 is there.
cpu_bf16 = any(f in open("/proc/cpuinfo").read() for f in ("avx512_bf16", "amx_bf16"))
for dtype, name in ((torch.float32, "fp32"), (torch.bfloat16, "bf16"), (torch.float16, "fp16")):
    if dev.type == "cpu" and dtype == torch.float16:
        continue
    n = 8192 if big else 4096
    if dev.type == "cpu" and dtype == torch.bfloat16 and not cpu_bf16:
        n = 1024
    a = torch.randn(n, n, device=dev, dtype=dtype)
    b = torch.randn(n, n, device=dev, dtype=dtype)
    t = bench(lambda: a @ b, 2, 10 if big else 3)
    out(f"matmul {n} {name} GFLOPS", 2 * n**3 / t / 1e9, "GFLOPS")

bs = 64 if big else 32
x = torch.randn(bs, 3, 224, 224, device=dev)  # made outside inference_mode: training below uses it too
with torch.inference_mode():
    m = torchvision.models.resnet50(weights=None).to(dev).eval()
    t = bench(lambda: m(x), 2, 10 if big else 3)
    out(f"resnet50 inference bs{bs} fp32 img/s", bs / t, "img/s")

m = torchvision.models.resnet50(weights=None).to(dev).train()
opt = torch.optim.SGD(m.parameters(), lr=0.01)
y = torch.randint(0, 1000, (bs,), device=dev)
loss_fn = torch.nn.CrossEntropyLoss()


def step():
    opt.zero_grad(set_to_none=True)
    loss_fn(m(x), y).backward()
    opt.step()


t = bench(step, 1, 5 if big else 2)
out(f"resnet50 training bs{bs} fp32 img/s", bs / t, "img/s")

with torch.inference_mode():
    layer = torch.nn.TransformerEncoderLayer(768, 12, 3072, batch_first=True)
    enc = torch.nn.TransformerEncoder(layer, 12, enable_nested_tensor=False).to(dev).eval()
    seq = torch.randn(32, 128, 768, device=dev)
    t = bench(lambda: enc(seq), 2, 10 if big else 3)
    out("bert-base-size encoder bs32 seq128 fp32 seq/s", 32 / t, "seq/s")
