#!/usr/bin/env python3
"""Summarises a benchkit run, or compares two.

  report.py RESULTS_DIR                  -> RESULTS_DIR/summary.json and summary.md
  report.py --compare OLD_DIR NEW_DIR    -> NEW_DIR/compare-<old>.md and .json, and prints the table
"""
import csv
import json
import re
import statistics
import sys
from collections import OrderedDict
from pathlib import Path


def jsonl(path):
    if not path.exists():
        return []
    return [json.loads(line) for line in path.read_text().splitlines() if line.strip()]


def summarise(res: Path):
    metrics = OrderedDict()
    for m in jsonl(res / "metrics.jsonl"):
        key = (m["test"], m["metric"], m.get("params", ""))
        metrics.setdefault(key, {"unit": m["unit"], "better": m["better"], "values": []})["values"].append(m["value"])
    rows = []
    for (test, metric, params), d in metrics.items():
        v = d["values"]
        rows.append({"test": test, "metric": metric, "params": params, "unit": d["unit"], "better": d["better"],
                     "median": statistics.median(v), "min": min(v), "max": max(v), "n": len(v),
                     "spread_pct": (max(v) - min(v)) / statistics.median(v) * 100 if statistics.median(v) else 0})

    samples = []
    mon = res / "monitor.csv"
    if mon.exists():
        with mon.open() as f:
            for r in csv.DictReader(f):
                samples.append({k: (float(v) if v not in ("", None) else None) for k, v in r.items()})

    def stats(col, rows_, fn):
        vals = [r[col] for r in rows_ if r.get(col) is not None]
        return round(fn(vals), 1) if vals else None

    tests = []
    for t in jsonl(res / "tests.jsonl"):
        rows_ = [s for s in samples if t["start"] <= s["time"] <= t["end"]]
        dur = t["end"] - t["start"]
        cpu_avg = stats("cpu_w", rows_, statistics.mean)
        gpu_avg = stats("gpu_w", rows_, statistics.mean)
        tests.append({**t, "seconds": round(dur, 1),
                      "cpu_w_avg": cpu_avg, "cpu_w_max": stats("cpu_w", rows_, max),
                      "tctl_max": stats("tctl_c", rows_, max), "cpu_mhz_avg": stats("cpu_mhz_avg", rows_, statistics.mean),
                      "cpu_mhz_max": stats("cpu_mhz_max", rows_, max),
                      "gpu_w_avg": gpu_avg, "gpu_w_max": stats("gpu_w", rows_, max),
                      "gpu_junction_max": stats("gpu_junction_c", rows_, max), "gpu_mhz_avg": stats("gpu_mhz", rows_, statistics.mean),
                      "vram_gb_max": stats("vram_gb", rows_, max), "nvme_max_c": stats("nvme_max_c", rows_, max),
                      "cpu_wh": round(cpu_avg * dur / 3600, 2) if cpu_avg else None,
                      "gpu_wh": round(gpu_avg * dur / 3600, 2) if gpu_avg else None})
    system = json.loads((res / "system.json").read_text()) if (res / "system.json").exists() else {}
    return {"label": res.name, "system": system, "metrics": rows, "tests": tests,
            "forced": (res / "forced.txt").read_text().strip() if (res / "forced.txt").exists() else "",
            "notes": (res / "notes.txt").read_text().strip().splitlines() if (res / "notes.txt").exists() else []}


def fmt(x):
    if x is None:
        return ""
    if abs(x) >= 100:
        return f"{x:,.0f}"
    if abs(x) >= 10:
        return f"{x:.1f}"
    return f"{x:.2f}"


def write_summary(res: Path):
    s = summarise(res)
    (res / "summary.json").write_text(json.dumps(s, indent=1))
    sy = s["system"]
    lines = [f"# benchkit: {s['label']}", ""]
    for k in ("cpu", "memory", "board", "bios", "gpu", "gpu_pcie_link", "os", "kernel"):
        if sy.get(k):
            lines.append(f"- **{k}**: {sy[k]}")
    if s["forced"]:
        lines += ["", f"**Run with --force; the machine was not quiet:** {s['forced']}"]
    if s["notes"]:
        lines += ["", "## Notes", ""] + [f"- {n}" for n in s["notes"]]
    lines += ["", "| test | metric | params | median | unit | n | spread |", "|---|---|---|---:|---|---:|---:|"]
    for r in s["metrics"]:
        lines.append(f"| {r['test']} | {r['metric']} | {r['params']} | {fmt(r['median'])} | {r['unit']} | {r['n']} | "
                     f"{r['spread_pct']:.1f}% |")
    lines += ["", "## Power and temperature per test", "",
              "| test | s | CPU W avg | CPU W max | Tctl max | CPU MHz avg | GPU W avg | GPU junction max | VRAM GB | CPU Wh |",
              "|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|"]
    for t in s["tests"]:
        if t["status"] == "skip":
            lines.append(f"| {t['test']} | skipped: {t.get('reason', '')} |||||||||")
            continue
        lines.append(f"| {t['test']} | {t['seconds']:.0f} | {fmt(t['cpu_w_avg'])} | {fmt(t['cpu_w_max'])} | {fmt(t['tctl_max'])} | "
                     f"{fmt(t['cpu_mhz_avg'])} | {fmt(t['gpu_w_avg'])} | {fmt(t['gpu_junction_max'])} | {fmt(t['vram_gb_max'])} | "
                     f"{fmt(t['cpu_wh'])} |")
    (res / "summary.md").write_text("\n".join(lines) + "\n")
    print(f"wrote {res / 'summary.md'}: {len(s['metrics'])} metrics, {len(s['tests'])} tests")


def compare(old: Path, new: Path):
    a, b = summarise(old), summarise(new)
    old_rows = {(r["test"], r["metric"], r["params"]): r for r in a["metrics"]}
    # Thread-count metrics: "t=32" on the old machine and "t=128" on the new are different keys; the all-thread
    # figure is matched as "t=all" (and the physical-core count as "t=cores"), so like is compared with like.
    def maxkey(rows, sysinfo):
        nt = sysinfo.get("threads", "?")
        try:
            nc = str(int(sysinfo.get("cores_per_socket")) * int(sysinfo.get("sockets")))
        except (TypeError, ValueError):
            nc = "?"
        out = {}
        for r in rows:
            for n, word in ((nt, "all"), (nc, "cores")):
                if not str(n).isdigit():
                    continue
                pat = re.compile(rf"t={n}(?!\d)")
                if pat.search(r["metric"]) or pat.search(r["params"]):
                    out[(r["test"], pat.sub(f"t={word}", r["metric"]), pat.sub(f"t={word}", r["params"]))] = r
        return out
    a_all = maxkey(a["metrics"], a["system"])
    b_all = maxkey(b["metrics"], b["system"])
    out = []
    for r in b["metrics"]:
        key = (r["test"], r["metric"], r["params"])
        if key in old_rows:
            out.append((key, old_rows[key], r))
    for key, r in b_all.items():
        if key in a_all and key not in old_rows:
            out.append((key, a_all[key], r))
    lines = [f"# {b['label']} vs {a['label']}", "",
             f"- old: {a['system'].get('cpu')}, {a['system'].get('memory')}, {a['system'].get('gpu')}",
             f"- new: {b['system'].get('cpu')}, {b['system'].get('memory')}, {b['system'].get('gpu')}", "",
             "Uplift > 1.00 means the new machine is better (for times: faster).", ""]
    for label, run in (("old", a), ("new", b)):
        lines += [f"- {label} run note: {n}" for n in run["notes"]]
    lines += ["",
             "| test | metric | params | old | new | unit | uplift |", "|---|---|---|---:|---:|---|---:|"]
    data = []
    for (test, metric, params), o, n in out:
        if not o["median"] or not n["median"]:
            continue
        up = n["median"] / o["median"] if n["better"] == "higher" else o["median"] / n["median"]
        data.append({"test": test, "metric": metric, "params": params, "old": o["median"], "new": n["median"],
                     "unit": n["unit"], "uplift": up})
        lines.append(f"| {test} | {metric} | {params} | {fmt(o['median'])} | {fmt(n['median'])} | {n['unit']} | {up:.2f}x |")
    stem = f"compare-{a['label']}"
    (new / f"{stem}.md").write_text("\n".join(lines) + "\n")
    (new / f"{stem}.json").write_text(json.dumps({"old": a["label"], "new": b["label"], "rows": data}, indent=1))
    print("\n".join(lines))


if __name__ == "__main__":
    if sys.argv[1] == "--compare":
        compare(Path(sys.argv[2]), Path(sys.argv[3]))
    else:
        write_summary(Path(sys.argv[1]))
