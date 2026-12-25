# SysPulse

A native Linux system monitor written in [Blood](https://github.com/anomalyco/blood).

![The SysPulse overview page: CPU, memory, storage and network cards, a CPU history chart, a memory breakdown, the busiest processes and system details](docs/screenshots/overview.png)

SysPulse opens a real desktop window on Wayland or X11, draws it on the GPU, and reads everything itself from `/proc`, `/sys` and `statvfs`. There is no browser engine, no helper program and no network access.

> **Status:** 0.1.0, early. Built and run on Ubuntu 24.04 in a cloud VM with a software GPU driver. **Not yet tested on Arch, Niri or real graphics hardware**; [docs/testing.md](docs/testing.md) has the checklist for that.

## What it does

- **Overview:** CPU, memory, storage and network at a glance, CPU history, a memory breakdown, the busiest processes, hostname, OS, kernel and uptime
- **CPU:** total use with history, every logical CPU, model, average clock and load average
- **Memory:** used, available, cached and swap, with history and an explanation of the calculation
- **Processes:** search by name, PID or user (Ctrl+F) and sort by any column. It is read-only: there is no kill button.
- **Storage:** every mounted disk filesystem with its usage, device and type
- **Network:** separate receive and send rates and history for the interface you choose
- **Settings:** refresh every 1, 2 or 5 seconds, or pause

When something can't be read, the page says so instead of showing zero. The header always tells you whether the figures are live, paused or no longer updating.

| | |
|---|---|
| ![CPU page](docs/screenshots/cpu.png) | ![Memory page](docs/screenshots/memory.png) |
| ![Processes page](docs/screenshots/processes.png) | ![Storage page](docs/screenshots/storage.png) |
| ![Network page](docs/screenshots/network.png) | ![Settings page](docs/screenshots/settings.png) |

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

The binary finds `wgpu-native` inside the project folder, so keep that folder where you built it.

## How the figures are calculated

| Figure | Source | Method |
|---|---|---|
| CPU % | `/proc/stat` | Busy ticks ÷ all ticks between two readings. Waiting for I/O counts as idle. |
| Process CPU % | `/proc/<pid>/stat` | CPU time used ÷ time passed. 100% is one logical CPU fully busy, so a threaded process can go higher. |
| Memory used | `/proc/meminfo` | Total − `MemAvailable`, so cache the kernel can take back isn't counted |
| Process memory | `/proc/<pid>/stat` | Resident pages. Shared pages count in every process that uses them. |
| Storage % | `/proc/self/mounts`, `statvfs` | Used ÷ (used + available to you), as `df` does it |
| Network rate | `/proc/net/dev` | Bytes ÷ time between two readings |

The first reading has nothing to compare with, so rates show "—" for well under a second. Charts keep the last 120 readings and leave a gap where there was no data.

## Architecture

```mermaid
flowchart LR
    K["/proc, /sys, statvfs"] --> C[Collector<br/>background worker]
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

Last run in the cloud VM: 54 tests passed (43 data engine, 11 window), with no lint findings. The figures were also compared with `free`, `df`, `ps` and sysfs under load. See [docs/testing.md](docs/testing.md).

## Performance

Measured in the VM at the default size and 2-second refresh: about 3.4% of one CPU core and 149 MB of resident memory. Drawing there runs on the CPU (Mesa llvmpipe), which accounts for nearly all of that time; expect different numbers with a real GPU. One reading of about 90 processes takes about 1 ms.

## Known limitations

- Network mounts are listed but not sized, because an unreachable server would block the reading.
- No GPU, temperature, battery, disk I/O or per-process network figures.
- Settings aren't saved between runs.
- If no Vulkan driver is found, the graphics library aborts with its own error message.

The full list is in [docs/known-limitations.md](docs/known-limitations.md).

## Roadmap

1. Verify on Arch Linux with Niri and Intel graphics
2. Draw less often to lower idle use
3. Disk I/O rates and temperatures
4. Remember settings

## Development

Work on a branch, keep `core/` free of UI code, and run the three commands above before committing. The specification is in [docs/spec/](docs/spec/), progress in [tasks.md](tasks.md) and the current state in [handoff.md](handoff.md).

## License

No license has been chosen yet, so all rights are reserved. The fetched dependencies keep their own licenses.
