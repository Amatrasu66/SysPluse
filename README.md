# SysPulse

A native system monitor for Linux and Windows, written in [Blood](https://github.com/anomalyco/blood).

![The SysPulse overview: a sentence saying what is slowing the computer down, the programs using the most, and a heat map with one band for each logical CPU](docs/screenshots/overview.png)

SysPulse shows what is slowing your computer down. It says so in a sentence, lists the programs using the most, and draws each logical CPU as a band that heats up as it works. It opens a real window on Wayland, X11 or Windows, draws it on the GPU, and asks the system for its figures directly. It has no browser engine, runs no helper programs and never goes online.

It is free and open source under the [MIT License](LICENSE).

> **Status:** 0.5.0, early. Built and run on Ubuntu 24.04 and Windows Server 2025, both in cloud VMs with software graphics. **Not yet tested on Arch, Niri, a Windows PC or real graphics hardware.** Those VMs have no temperature sensors, battery or graphics card, so on Linux those pages were tested with simulated files, and on Windows only with sample data. [docs/testing.md](docs/testing.md) has the checklists for real hardware.

## What it does

- **Overview:** what is slowing the computer down, the programs using the most with a way to end them, and a heat map of every logical CPU over memory and network on one clock
- **CPU:** total use with its peak, the past of every logical CPU, average clock and load average
- **Memory:** a breakdown with swap, use over time, the programs holding the most, and how the figure is counted
- **GPU:** how busy the graphics card is, its clock and memory, and which programs use it
- **Processes:** search by name, PID or user (Ctrl+F) and sort by any column, including download and upload on Linux. Choose one to end it or force it to stop; SysPulse asks first.
- **Storage:** every mounted disk filesystem with its use, device and type, plus read and write speed for each disk
- **Network:** received data above the line and sent data below it, on one scale, for the interface you choose, and the programs moving the most
- **Sensors:** temperatures, and the battery with its charge, power and time left. On Linux also fans and battery wear.
- **Alerts:** a desktop notification when CPU, memory, a filesystem, a temperature or the battery passes the limit you set, and a list of what went off
- **Settings:** a dark or light theme, and reading the system every 1, 2 or 5 seconds. Your choices are kept for next time.

Point at any graph to read the exact values at that moment, on everything that shares its clock. The sidebar keeps the main figures in view on every page.

When something can't be read, the page says so instead of showing zero. The header says whether the figures are live, paused or no longer updating.

| | |
|---|---|
| ![Overview in the light theme](docs/screenshots/overview-light.png) | ![Reading out a moment by pointing at the heat map](docs/screenshots/pointer.png) |
| ![CPU page](docs/screenshots/cpu.png) | ![Memory page](docs/screenshots/memory.png) |
| ![Processes page](docs/screenshots/processes.png) | ![Storage page](docs/screenshots/storage.png) |
| ![Network page](docs/screenshots/network.png) | ![Alerts page](docs/screenshots/alerts.png) |

These are captures of the running program at 2× scale, taken in the Linux VM it was built in. On Windows it looks like this:

| | |
|---|---|
| ![Overview on Windows](docs/screenshots/windows-overview.png) | ![Ending a program on Windows](docs/screenshots/windows-processes.png) |

## Why

SysPulse is a small, readable system monitor that explains its own numbers, and a test of whether Blood, a young systems language, can carry a complete desktop application.

## Requirements

For Linux; Windows is [below](#windows).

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
git switch version/0.5.0   # only until 0.5.0 is merged into main
./tools/build.sh
./syspulse
```

### Windows

You need 64-bit Windows 10 or 11, Visual Studio Build Tools with the C++ workload, Clang 16 or newer, Git and Blood 0.0.23. Then, in PowerShell 7:

```powershell
git clone -c core.autocrlf=false -c core.eol=lf https://github.com/Amatrasu66/SysPluse.git
cd SysPluse
git switch version/0.5.0   # only until 0.5.0 is merged into main
pwsh -ExecutionPolicy Bypass -File tools\build.ps1
.\syspulse.exe
```

[Install on Windows](docs/install.md#install-on-windows) has the steps for Blood, and how to download a finished build instead.

Nothing is installed system-wide. [docs/install.md](docs/install.md) has every step, an application menu entry, updating and removing.

## Documentation

| Guide | For |
|---|---|
| [Install](docs/install.md) | Building, starting, updating and removing SysPulse |
| [User guide](docs/user-guide.md) | Every page, keyboard use, ending processes, alerts and the settings file |
| [How figures are calculated](docs/metrics.md) | What each number means and where it comes from |
| [Troubleshooting](docs/troubleshooting.md) | What a message means and what to do |
| [Known limitations](docs/known-limitations.md) | What SysPulse can't do, or hasn't been tested on |
| [Architecture](docs/architecture.md) | How the program is put together |
| [Development](docs/development.md) | Commands, version branches, and adding a figure, page or setting |
| [Testing](docs/testing.md) | What was tested and how, and the checklist for real hardware |
| [Merging versions](docs/merging.md) | Testing each version and merging it into `main`, by hand or with `/merge-versions` in Claude Code |
| [Changelog](CHANGELOG.md) | What changed in each version |

## Architecture

```mermaid
flowchart LR
    K["Linux: /proc, /sys<br/>Windows: Win32"] --> C[Collector<br/>background worker]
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

Last run: 101 tests passed on Linux and 99 on Windows, with no lint findings. The figures were also compared with `free`, `df`, `ps` and sysfs on Linux, and with Windows' own on Windows. See [docs/testing.md](docs/testing.md).

## Performance

Measured in the Linux VM at the default size and 2-second refresh: about 3.8% of one CPU core (two 10-second runs) and 153 MB of resident memory. Drawing there runs on the CPU (Mesa llvmpipe), which accounts for nearly all of that time; expect different numbers with a real GPU. One reading of about 90 processes takes about 5 ms; most of that is finding which program owns each connection.

In the Windows VM, also with software graphics, it used 11 to 17% of one logical processor and about 70 MB. One reading took about 3 ms.

## Known limitations

- On Windows there is no download and upload for each program, and no load average, fan speeds or battery wear.
- Network mounts are listed but not sized, because an unreachable server would block the reading.
- Download and upload per program count TCP only. QUIC, which many video sites use, is UDP and isn't included.
- On Linux, network and GPU use of other users' programs show as "—".
- On Linux, GPU use isn't available with NVIDIA's own driver or Intel's newer `xe` driver.
- On Linux, desktop notifications need a notification service, such as mako or dunst.
- If no Vulkan driver is found, the graphics library aborts with its own error message.

The full list is in [docs/known-limitations.md](docs/known-limitations.md).

## Roadmap

1. Verify on Arch Linux with Niri and Intel graphics, and on a Windows PC
2. Draw less often to lower idle use
3. GPU use on `xe`

## Contributing

You're welcome to use, change and share SysPulse, and to send changes back. [CONTRIBUTING.md](CONTRIBUTING.md) explains how. The design is described in [docs/spec/DESIGN_SPEC.md](docs/spec/DESIGN_SPEC.md) and planned work is in [tasks.md](tasks.md).

## License

SysPulse is released under the [MIT License](LICENSE). Contributions are accepted under the same terms.

The bundled typeface is [B612](https://github.com/polarsys/b612), made for reading aircraft cockpit displays. It has its own license, the [SIL Open Font License](assets/fonts/B612-OFL.txt). Blood's packages and `wgpu-native`, which the build downloads, keep theirs.
