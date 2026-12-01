# shellcheck shell=bash
# What the machine is: CPU, memory layout, board, BIOS, GPU, disks, kernel, drivers, power settings.
group_inventory() {
    begin inventory
    local S=$RES/system
    mkdir -p "$S"
    lscpu > "$S/lscpu.txt"
    lscpu -e > "$S/lscpu-e.txt"
    sudo dmidecode > "$S/dmidecode.txt" 2>&1
    lspci -nn > "$S/lspci.txt"
    sudo lspci -vv > "$S/lspci-vv.txt" 2>&1
    cat /proc/meminfo > "$S/meminfo.txt"
    numactl -H > "$S/numa.txt" 2>&1
    lstopo-no-graphics --of console > "$S/topology.txt" 2>&1
    { uname -a; cat /etc/os-release; echo; cat /proc/cmdline; } > "$S/os.txt"
    { sudo nvme list; echo; lsblk -o NAME,MODEL,SIZE,FSTYPE,MOUNTPOINT; echo; df -h -x tmpfs -x squashfs; } > "$S/disks.txt" 2>&1
    vulkaninfo --summary > "$S/vulkan.txt" 2>&1
    sensors > "$S/sensors-start.txt" 2>&1
    grep -r . /sys/devices/system/cpu/vulnerabilities/ > "$S/vulnerabilities.txt" 2>&1
    {
        echo "scaling_driver: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_driver 2>/dev/null)"
        echo "governor: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)"
        echo "epp: $(cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference 2>/dev/null)"
        echo "boost: $(cat /sys/devices/system/cpu/cpufreq/boost 2>/dev/null)"
        echo "thp: $(cat /sys/kernel/mm/transparent_hugepage/enabled)"
        echo "swappiness: $(cat /proc/sys/vm/swappiness)"
        echo "gpu_power_cap_w: $(cat /sys/class/drm/card*/device/hwmon/hwmon*/power1_cap 2>/dev/null | head -1 | awk '{print $1/1e6}')"
        echo "gpu_perf_level: $(cat /sys/class/drm/card*/device/power_dpm_force_performance_level 2>/dev/null | head -1)"
    } > "$S/power-settings.txt"
    {
        gcc --version | head -1
        cmake --version | head -1
        python3 --version
        echo "mesa: $(dpkg-query -W -f '${Version}' mesa-vulkan-drivers 2>/dev/null)"
        echo "ffmpeg: $(ffmpeg -version | head -1)"
        echo "7zip: $(7z | sed -n 2p)"
        echo "sysbench: $(sysbench --version)"
        echo "fio: $(fio --version)"
        echo "openssl: $(openssl version)"
        for d in llama.cpp whisper.cpp sd.cpp vkpeak; do
            [ -d "$BUILD/$d/.git" ] && echo "$d: $(git -C "$BUILD/$d" describe --tags --always) $(git -C "$BUILD/$d" rev-parse HEAD)"
        done
        [ -x "$BUILD/venv/bin/python" ] && echo "torch: $("$BUILD/venv/bin/python" -c 'import torch; print(torch.__version__)')"
        [ -x "$BUILD/blender/blender" ] && echo "blender: $("$BUILD/blender/blender" --version 2>/dev/null | head -1)"
    } > "$S/software.txt" 2>&1
    cp "$KIT/versions.env" "$S/versions.env"
    python3 "$KIT/lib/sysinfo.py" "$S" > "$RES/system.json"
    log "  $(python3 -c "import json;d=json.load(open('$RES/system.json'));print(d['cpu'],'|',d['memory'],'|',d['gpu'])")"
    finish
}

# A minute of nothing: idle power and temperatures.
group_idle() {
    cooldown
    begin idle
    sleep 60
    finish
}
