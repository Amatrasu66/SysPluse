# How figures are calculated

Every figure comes from the system on this computer. When one can't be read, SysPulse shows "—" or names the problem. It never fills in a zero.

## Sources and methods

The methods are the same on both systems unless the Windows table says otherwise.

### Linux

| Figure | Source | Method |
|---|---|---|
| CPU % | `/proc/stat` | Busy ticks ÷ all ticks between two readings. Waiting for I/O counts as idle. |
| Process CPU % | `/proc/<pid>/stat` | CPU time used ÷ time passed. 100% is one logical CPU fully busy, so a threaded process can go higher. |
| Memory used | `/proc/meminfo` | Total − `MemAvailable`, so cache the kernel can take back isn't counted |
| Process memory | `/proc/<pid>/stat` | Resident pages. Shared pages count in every process that uses them. |
| Storage % | `/proc/self/mounts`, `statvfs` | Used ÷ (used + available to you), as `df` does it |
| Network rate | `/proc/net/dev` | Bytes ÷ time between two readings |
| Program download, upload | The kernel's TCP connection list, `/proc/<pid>/fd` | Bytes acknowledged and received on the program's connections. TCP only, not counting this computer talking to itself. |
| Disk activity | `/proc/diskstats` | Bytes ÷ time. "Busy" is the share of time the disk had work. |
| GPU % | `gpu_busy_percent`, or `/proc/<pid>/fdinfo` | The driver's own figure on AMD. Elsewhere, the time your programs kept the busiest engine going. |
| Temperatures, fans | `/sys/class/hwmon` | As the sensor reports them |
| Battery | `/sys/class/power_supply` | Charge ÷ full charge. Time left is charge ÷ present power. |

### Windows

| Figure | Source | Method |
|---|---|---|
| CPU % | `NtQuerySystemInformation` | Time not idle ÷ all time, for each logical CPU |
| Average clock | Performance counter "% Processor Performance" | That percentage of the processor's base clock |
| Process CPU % | `NtQuerySystemInformation` | CPU time used ÷ time passed. 100% is one logical CPU fully busy. Task Manager divides that by the number of logical CPUs. |
| Memory used | `GlobalMemoryStatusEx` | Total − available, as in Task Manager |
| Process memory | `NtQuerySystemInformation` | Private working set, the figure Task Manager's Processes tab shows |
| Storage % | `GetDiskFreeSpaceEx` | Used ÷ (used + available to you) |
| Network rate | `GetIfEntry2` | Bytes ÷ time between two readings |
| Disk activity | `IOCTL_DISK_PERFORMANCE` | Bytes ÷ time. "Busy" is the share of time the disk wasn't idle. |
| GPU % and memory | Performance counters "GPU Engine" and "GPU Adapter Memory" | All programs added up for each engine, then the busiest engine |
| Temperatures | Performance counter "Thermal Zone Information" | As the firmware reports them |
| Battery | `CallNtPowerInformation` | Charge ÷ full charge. Time left is charge ÷ present power. |

The first reading has nothing to compare with, so rates show "—" for well under a second. Strips keep the last 120 readings and leave a gap where there was no data.

## Reading them

**Units.** Sizes use powers of 1024: 1 KiB is 1024 bytes, 1 MiB is 1024 KiB and 1 GiB is 1024 MiB. Rates are bytes per second, not bits.

**CPU.** The CPU page's percentage covers the whole computer, so one busy logical CPU out of four is 25%. In the process table, the same program shows 100%.

**Memory.** On Linux, `MemAvailable` is the kernel's estimate of what programs can still claim without swapping. Cache it can give back counts as available, so "used" is lower than in tools that count cache.

**Network per program (Linux).** SysPulse asks the kernel for its TCP connections and their byte counts, then finds which program holds each one. UDP isn't included, which leaves out QUIC. The total for an interface, from `/proc/net/dev`, does include everything, so it can be higher than its programs added together.

**GPU (Linux).** AMD cards report one figure for the whole card. For Intel's `i915` and similar drivers, SysPulse adds up the engine time of programs you can inspect and shows the busiest engine. Work done by other users' programs is missing from that sum.

**Battery.** Wear, on Linux, is today's full charge ÷ the charge when new. Time left assumes the power use of this moment, so it moves as the load does.

## Warning levels

These colour the figures on the pages. They are fixed, and separate from the [alerts](user-guide.md#alerts) you set.

| Figure | High | Critical |
|---|---|---|
| CPU | 85% | 95% |
| Memory | 80% | 92% |
| Filesystem | 80% | 92% |
| Temperature | 10 °C below the sensor's own critical limit | That limit, or 95 °C when it has none |
| Battery, while discharging | 15% or less | 7% or less |
