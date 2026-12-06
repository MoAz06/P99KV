# usage: doctor.py [core]  (is this machine in a good state to measure on?)
import os
import sys
import time

CORE = sys.argv[1] if len(sys.argv) > 1 else "2"
CPU = f"/sys/devices/system/cpu/cpu{CORE}"
POWER = "/sys/class/power_supply"

problems = 0


def read(path):
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return "unknown"


def check(name, value, ok):
    global problems
    if not ok:
        problems += 1
    print(f"{'ok  ' if ok else 'WARN'} {name}: {value}")


def cpu_times():
    times = {}
    with open("/proc/stat") as f:
        for line in f:
            parts = line.split()
            if parts[0].startswith("cpu") and parts[0] != "cpu":
                numbers = [int(x) for x in parts[1:]]
                idle = numbers[3] + numbers[4]
                times[parts[0][3:]] = (sum(numbers) - idle, sum(numbers))
    return times


# laptops only, a desktop has no adapter here and then we skip the check
adapters = []
if os.path.isdir(POWER):
    adapters = [d for d in os.listdir(POWER) if read(f"{POWER}/{d}/type") == "Mains"]
if adapters:
    online = [read(f"{POWER}/{d}/online") for d in adapters]
    check("mains power", "yes" if "1" in online else "no, on battery", "1" in online)

# a charging battery heats up the laptop, so wait until it is full
if os.path.isdir(POWER):
    for d in os.listdir(POWER):
        if read(f"{POWER}/{d}/type") == "Battery":
            status = read(f"{POWER}/{d}/status")
            check("battery", f"{status}, {read(f'{POWER}/{d}/capacity')}%", status in ("Full", "Not charging"))

governor = read(f"{CPU}/cpufreq/scaling_governor")
check("governor", governor, governor == "performance")

epp = read(f"{CPU}/cpufreq/energy_performance_preference")
if epp != "unknown":
    check("energy preference", epp, epp == "performance")

clock = read("/sys/devices/system/clocksource/clocksource0/current_clocksource")
check("clocksource", clock, clock == "tsc")

load = read("/proc/loadavg").split()[0]
check("load average (1 min)", load, float(load) < 1.0)

# busy time over one second, for the core we pin to and the cores sharing it
siblings = read(f"{CPU}/topology/thread_siblings_list").replace("-", ",").split(",")
before = cpu_times()
time.sleep(1)
after = cpu_times()
for cpu in siblings:
    if cpu in before:
        busy = 100 * (after[cpu][0] - before[cpu][0]) / max(1, after[cpu][1] - before[cpu][1])
        check(f"cpu {cpu} busy", f"{busy:.1f}%", busy < 5)

HWMON = "/sys/class/hwmon"
if os.path.isdir(HWMON):
    for d in sorted(os.listdir(HWMON)):
        if read(f"{HWMON}/{d}/name") == "k10temp":
            print(f"info cpu temperature: {int(read(f'{HWMON}/{d}/temp1_input')) // 1000} C")

print(f"info boost: {read('/sys/devices/system/cpu/cpufreq/boost')}")
print(f"info smt: {read('/sys/devices/system/cpu/smt/control')}")
print(f"info isolated cpus: {read('/sys/devices/system/cpu/isolated') or 'none'}")

print("ready to measure" if problems == 0 else f"{problems} problem(s), fix them before trusting a number")
sys.exit(1 if problems else 0)
