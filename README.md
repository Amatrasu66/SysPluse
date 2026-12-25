# SysPulse

A native Linux system monitor written in [Blood](https://github.com/anomalyco/blood).

![The SysPulse overview: CPU, memory and network traces on one strip with a shared clock, a storage bar, the busiest processes and a memory breakdown](docs/screenshots/overview.png)

SysPulse records CPU, memory and network on one strip with one clock, so you can see what happened together. It opens a real window on Wayland or X11, draws it on the GPU, and reads `/proc`, `/sys` and `statvfs` itself. It has no browser engine, runs no helper programs and never goes online.

It is free and open source under the [MIT License](LICENSE).

> **Status:** 0.3.0, early. Built and run on Ubuntu 24.04 in a cloud VM with a software GPU driver. **Not yet tested on Arch, Niri or real graphics hardware.** That VM has no temperature sensors, battery or graphics card, so those pages were tested with simulated files; [docs/testing.md](docs/testing.md) has the checklist for that.

## What it does

- **Overview:** CPU, memory and network traces on a shared clock, storage, the busiest processes and what memory is used for
- **CPU:** the full trace with its peak, every logical CPU, average clock and load average
- **Memory:** the full trace, a breakdown with swap, and how the figure is counted
- **GPU:** how busy the graphics card is, its clock and memory, and which programs use it
- **Processes:** search by name, PID or user (Ctrl+F) and sort by any column, including download and upload. Choose one to end it or force it to stop; SysPulse asks first.
- **Storage:** every mounted disk filesystem with its use, device and type, plus read and write speed for each disk
- **Network:** received data above the line and sent data below it, on one scale, for the interface you choose, and the programs moving the most
- **Sensors:** temperatures, fans, and the battery with its charge, power, time left and wear
- **Alerts:** a desktop notification when CPU, memory, a filesystem, a temperature or the battery passes the limit you set, and a list of what went off
- **Settings:** read the system every 1, 2 or 5 seconds. Your choices are kept for next time.

Point at any strip to read the exact values at that moment, on every trace at once. The sidebar keeps the main figures in view on every page.

When something can't be read, the page says so instead of showing zero. The header says whether the figures are live, paused or no longer updating. The pen at the end of each trace lifts while you are paused.

| | |
|---|---|
| ![CPU page](docs/screenshots/cpu.png) | ![Memory page](docs/screenshots/memory.png) |
| ![Processes page](docs/screenshots/processes.png) | ![Storage page](docs/screenshots/storage.png) |
| ![Network page](docs/screenshots/network.png) | ![Alerts page](docs/screenshots/alerts.png) |

These are captures of the running program at 2× scale, taken in the VM it was built in.

## Why

SysPulse is a small, readable system monitor that explains its own numbers, and a test of whether Blood, a young systems language, can carry a complete desktop application.

## Requirements

- Linux on x86-64, with a Wayland or X11 session and a Vulkan driver
- Blood **0.0.23**, exactly: Blood is pre-alpha and changes between releases
- Clang 19 or newer and LLD
- Development headers for Wayland, xkbcommon, XCB, FreeType, HarfBuzz and Fontconfig
- `git`, `curl` and `unzip` or `bsdtar`

On Arch Linux with Intel graphics these packages should cover it. The list comes from Blood's documentation and hasn't been tried on Arch yet:

```sh
sudo pacman -S --needed clang lld wayland libxkbcommon libxcb freetype2 harfbuzz fontconfig vulkan-intel git curl unzip
```

## Build and run

```sh
# Blood 0.0.23, installed under ~/.blood
curl -fsSLO https://raw.githubusercontent.com/anomalyco/blood/v0.0.23/tools/install/install.sh
sh install.sh --version 0.0.23
export PATH="$HOME/.blood/bin:$PATH"

git clone https://github.com/Amatrasu66/SysPluse.git
cd SysPluse
./tools/build.sh
./syspulse
```

`tools/build.sh` fetches two pinned dependencies into the project folder the first time (Blood's own `ui` sources and the official `wgpu-native` release, checked by commit and SHA-256), then builds `./syspulse`. It installs nothing system-wide. If your default `clang` is older than 19, set `SYSPULSE_CLANG=clang-19`.

If a build fails, for example because a header is missing, the next one can stop with "Resource temporarily unavailable" even after you fix the cause. Blood 0.0.23 kept a bad cache. Build with a new one: `./tools/build.sh --db .deps/cache`.

The binary finds `wgpu-native` inside the project folder, and its font in `assets/`, so keep that folder where you built it. You can start `syspulse` from anywhere, including through a link.

## How the figures are calculated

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

The first reading has nothing to compare with, so rates show "—" for well under a second. Strips keep the last 120 readings and leave a gap where there was no data.

## Architecture

```mermaid
flowchart LR
    K["/proc, /sys, kernel"] --> C[Collector<br/>background worker]
    C -- one snapshot --> S[State<br/>and histories]
    S -- one request --> C
    S --> V[Pages]
    V -- clicks, typing --> S
```

`core/` holds parsers, calculations and the collector, with no UI code. `app/` holds the window. `probe/` prints the same readings in a terminal. A reading runs on one background worker, and at most one is ever in flight, so a slow disk can't freeze the window. More in [docs/architecture.md](docs/architecture.md).

## Tests

```sh
blood check app core probe
blood test app core
blood lint app core probe
```

Last run in the cloud VM: 77 tests passed (56 data engine, 21 window), with no lint findings. The figures were also compared with `free`, `df`, `ps` and sysfs under load. See [docs/testing.md](docs/testing.md).

## Performance

Measured in the VM at the default size and 2-second refresh: about 3.8% of one CPU core (two 10-second runs) and 153 MB of resident memory. Drawing there runs on the CPU (Mesa llvmpipe), which accounts for nearly all of that time; expect different numbers with a real GPU. One reading of about 90 processes takes about 5 ms; most of that is finding which program owns each connection.

## Known limitations

- Network mounts are listed but not sized, because an unreachable server would block the reading.
- Download and upload per program count TCP only. QUIC, which many video sites use, is UDP and isn't included.
- For programs of other users, network and GPU use show as "—".
- GPU use isn't available with NVIDIA's own driver or Intel's newer `xe` driver.
- Desktop notifications need a notification service, such as mako or dunst.
- If no Vulkan driver is found, the graphics library aborts with its own error message.

The full list is in [docs/known-limitations.md](docs/known-limitations.md).

## Roadmap

1. Verify on Arch Linux with Niri and Intel graphics
2. Draw less often to lower idle use
3. GPU use on `xe`

## Contributing

You're welcome to use, change and share SysPulse, and to send changes back. [CONTRIBUTING.md](CONTRIBUTING.md) explains how. The design is described in [docs/spec/DESIGN_SPEC.md](docs/spec/DESIGN_SPEC.md) and planned work is in [tasks.md](tasks.md).

## License

SysPulse is released under the [MIT License](LICENSE). Contributions are accepted under the same terms.

The bundled typeface is [B612](https://github.com/polarsys/b612), made for reading aircraft cockpit displays. It has its own license, the [SIL Open Font License](assets/fonts/B612-OFL.txt). Blood's packages and `wgpu-native`, which the build downloads, keep theirs.
