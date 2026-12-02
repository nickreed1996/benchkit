#!/usr/bin/env python3
"""Short machine summary (system.json) from the files tests/inventory.sh wrote. usage: sysinfo.py SYSTEM_DIR"""
import json
import re
import sys
from pathlib import Path

S = Path(sys.argv[1])


def text(name):
    p = S / name
    return p.read_text(errors="replace") if p.exists() else ""


def field(blob, key):
    m = re.search(rf"^\s*{re.escape(key)}:\s*(.+)$", blob, re.M)
    return m.group(1).strip() if m else ""


lscpu = text("lscpu.txt")
dmi = text("dmidecode.txt")
sections = dmi.split("\n\n")
dimms = []
for sec in sections:
    if re.search(r"^Memory Device$", sec, re.M) and re.search(r"^\s*Size: \d+ [GM]B", sec, re.M):
        dimms.append({k: field(sec, k) for k in ("Size", "Locator", "Bank Locator", "Speed", "Configured Memory Speed",
                                                  "Manufacturer", "Part Number", "Rank")})
board = next((s for s in sections if "Base Board Information" in s), "")
bios = next((s for s in sections if "BIOS Information" in s), "")

gpu_link = ""
lspci_vv = text("lspci-vv.txt")
for block in lspci_vv.split("\n\n"):
    if re.search(r"VGA compatible controller|3D controller|Display controller", block.split("\n")[0]):
        name = block.split("\n")[0].split(": ", 1)[-1]
        cap = re.search(r"LnkCap:.*?Speed ([\d.]+GT/s).*?Width (x\d+)", block)
        sta = re.search(r"LnkSta:\s*Speed ([\d.]+GT/s).*?Width (x\d+)", block)
        if "llvmpipe" not in name:
            gpu_link = f"{sta.group(1)} {sta.group(2)} (card max {cap.group(1)} {cap.group(2)})" if sta and cap else ""
            break

vk = text("vulkan.txt")
gpus = [g for g in re.findall(r"deviceName\s*=\s*(.+)", vk) if "llvmpipe" not in g]
mem_total_gb = int(re.search(r"MemTotal:\s+(\d+)", text("meminfo.txt")).group(1)) / 1048576
os_txt = text("os.txt")
power = dict(line.split(": ", 1) for line in text("power-settings.txt").splitlines() if ": " in line)
dimm_desc = ""
if dimms:
    d0 = dimms[0]
    speed = d0["Configured Memory Speed"]
    # Some BIOSes (MSI TRX40) report the memory clock as the configured speed: 1800 for DDR4-3600.
    cfg, rated = (re.match(r"(\d+)", s or "") for s in (d0["Configured Memory Speed"], d0["Speed"]))
    if cfg and rated and abs(2 * int(cfg.group(1)) - int(rated.group(1))) <= 2:
        speed = f"{2 * int(cfg.group(1))} MT/s (BIOS reports the {cfg.group(1)} MHz clock)"
    dimm_desc = f"{len(dimms)} x {d0['Size']} {d0['Manufacturer']} {d0['Part Number']} @ {speed}"

out = {
    "cpu": field(lscpu, "Model name"),
    "sockets": field(lscpu, "Socket(s)"),
    "cores_per_socket": field(lscpu, "Core(s) per socket"),
    "threads": field(lscpu, "CPU(s)"),
    "cpu_max_mhz": field(lscpu, "CPU max MHz"),
    "l3": field(lscpu, "L3 cache"),
    "numa_nodes": field(lscpu, "NUMA node(s)"),
    "memory": f"{mem_total_gb:.0f} GB: {dimm_desc}",
    "dimms": dimms,
    "board": f"{field(board, 'Manufacturer')} {field(board, 'Product Name')}",
    "bios": f"{field(bios, 'Version')} ({field(bios, 'Release Date')})",
    "gpu": ", ".join(gpus),
    "gpu_pcie_link": gpu_link,
    "kernel": os_txt.split()[2] if os_txt else "",
    "os": (re.search(r'PRETTY_NAME="(.+)"', os_txt) or [None, ""])[1],
    "power_settings": power,
    "software": text("software.txt").strip().splitlines(),
}
print(json.dumps(out, indent=2))
