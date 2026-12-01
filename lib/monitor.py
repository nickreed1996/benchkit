#!/usr/bin/env python3
"""Samples power, temperature and clocks once a second into a CSV until killed.

Run as root (the RAPL energy counter is root-only on current kernels). Columns that a machine does not have
are left empty. usage: monitor.py OUT.csv
"""
import glob
import os
import signal
import sys
import time


def read(path, default=None):
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return default


def hwmon(name):
    for d in glob.glob("/sys/class/hwmon/hwmon*"):
        if read(d + "/name") == name:
            return d
    return None


def labelled(d, prefix, label):
    """Path of the <prefix>N_input whose label is `label`, e.g. temp1_input for Tctl."""
    if not d:
        return None
    for lab in glob.glob(f"{d}/{prefix}*_label"):
        if read(lab) == label:
            return lab.replace("_label", "_input")
    return None


def main():
    out = open(sys.argv[1], "a", buffering=1)
    rapl = "/sys/class/powercap/intel-rapl:0/energy_uj"
    rapl_max = int(read("/sys/class/powercap/intel-rapl:0/max_energy_range_uj", "0") or 0)
    k10 = hwmon("k10temp")
    tctl = labelled(k10, "temp", "Tctl")
    gpu = hwmon("amdgpu")
    gpu_power = None
    if gpu:
        gpu_power = gpu + "/power1_average" if os.path.exists(gpu + "/power1_average") else gpu + "/power1_input"
    gpu_edge = labelled(gpu, "temp", "edge")
    gpu_junction = labelled(gpu, "temp", "junction")
    gpu_mem_t = labelled(gpu, "temp", "mem")
    gpu_sclk = labelled(gpu, "freq", "sclk")
    gpu_busy = glob.glob("/sys/class/drm/card*/device/gpu_busy_percent")
    vram = glob.glob("/sys/class/drm/card*/device/mem_info_vram_used")
    nvme = [labelled(h, "temp", "Composite") for h in glob.glob("/sys/class/hwmon/hwmon*") if read(h + "/name") == "nvme"]
    freqs = glob.glob("/sys/devices/system/cpu/cpu[0-9]*/cpufreq/scaling_cur_freq")

    if out.tell() == 0:
        out.write("time,cpu_w,tctl_c,cpu_mhz_avg,cpu_mhz_max,load1,mem_used_gb,gpu_w,gpu_edge_c,gpu_junction_c,"
                  "gpu_mem_c,gpu_mhz,gpu_busy,vram_gb,nvme_max_c\n")
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    last_e, last_t = None, None
    while True:
        t = time.time()
        e = read(rapl)
        cpu_w = ""
        if e is not None:
            e = int(e)
            if last_e is not None:
                de = e - last_e
                if de < 0:
                    de += rapl_max
                cpu_w = f"{de / 1e6 / (t - last_t):.1f}"
            last_e, last_t = e, t
        mhz = [int(read(f, "0")) / 1000 for f in freqs]
        mem = {}
        for line in open("/proc/meminfo"):
            k, v = line.split(":")
            mem[k] = int(v.split()[0])
        used = (mem["MemTotal"] - mem["MemAvailable"]) / 1048576

        def num(path, scale):
            v = read(path) if path else None
            return f"{int(v) / scale:.1f}" if v not in (None, "") else ""

        nv = [float(num(p, 1000)) for p in nvme if p and num(p, 1000)]
        row = [f"{t:.1f}", cpu_w, num(tctl, 1000),
               f"{sum(mhz) / len(mhz):.0f}" if mhz else "", f"{max(mhz):.0f}" if mhz else "",
               read("/proc/loadavg").split()[0], f"{used:.1f}",
               num(gpu_power, 1e6), num(gpu_edge, 1000), num(gpu_junction, 1000), num(gpu_mem_t, 1000),
               num(gpu_sclk, 1e6), read(gpu_busy[0], "") if gpu_busy else "",
               num(vram[0], 1e9) if vram else "", f"{max(nv):.1f}" if nv else ""]
        out.write(",".join(row) + "\n")
        time.sleep(max(0.0, 1.0 - (time.time() - t)))


if __name__ == "__main__":
    main()
