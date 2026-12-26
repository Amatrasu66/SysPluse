# Changelog

Newest first. Each version from 0.4.0 on has its own branch; see [Versions and branches](docs/development.md#versions-and-branches).

## 0.5.0 (not merged yet)

SysPulse runs on Windows as well as Linux, from the same source.

### Added
- Windows 10 and 11, 64-bit: every page, both themes, alerts with notifications, ending programs and saved settings. Tested on Windows Server 2025 so far, not on a PC.
- `tools/build.ps1`, which builds `syspulse.exe`
- `tools/check-version.sh`, which builds and tests any version's checkout and says whether it passed
- Instructions for AI coding agents (`AGENTS.md`, `CLAUDE.md`, `CONTEXT.md`), and a `/merge-versions` command for Claude Code that tests each unmerged version in order and merges the ones that pass ([docs/merging.md](docs/merging.md))
- A GitHub Actions workflow that builds SysPulse on Windows, runs the tests, compares the figures with Windows' own, and uses the window as a person would. Each run offers the program for download.

### Changed
- Longer program names stay readable on Overview in a narrow window
- Disk names on Storage no longer run onto a second line

### Not available on Windows
- Download and upload for each program, load average, fan speeds, GPU clock and battery wear. [Known limitations](docs/known-limitations.md#windows) says why.

## 0.4.0 (not merged yet)

A redesign. Every page and feature from 0.3.0 is still there.

### Added
- A heat map on Overview and CPU: one band for each logical CPU, over time
- A sentence on Overview that says what is slowing the computer down
- Choosing a program on Overview opens it ready to end
- A light theme, chosen in Settings and remembered
- The programs holding the most memory, on Memory
- Icons, a Hardware group and the network speed in the sidebar
- A ring around the control the keyboard is on

### Changed
- Amber on graphite instead of blue-green, and heat colours behind busy CPU figures in tables
- Pointing at a graph changes the figures beside it instead of covering the graph
- Graphs start short and grow, so the first minutes fill them
- The breakdown of memory moved from Overview to the top of Memory
- The GPU page says why there is no figure instead of drawing an empty graph
- Drawing uses a little more CPU, about 9% of one logical CPU at 1-second refresh with a software graphics driver, up from 6.5%

## 0.3.0 (not merged yet)

### Added
- End or force stop a process, with a question first
- GPU page: use, clock, memory and the programs using it
- Sensors page: temperatures, fans and battery
- Disk read and write speed on Storage
- Download and upload per program, over TCP
- Alerts for CPU, memory, filesystems, temperature and battery, with desktop notifications
- Exact values when you point at a strip
- Settings kept between runs
- A user guide, install guide, troubleshooting, development guide and this changelog

### Changed
- The process table has Download and Upload columns, and drops columns in a new order when narrow
- One reading takes about 5 ms instead of 1 ms, because it finds which program owns each connection

## 0.2.0

### Added
- The recorder design: CPU, memory and network on one strip with one clock
- Main figures in the sidebar
- MIT License and contributing guide

### Fixed
- Closing the window just as it opened reported that it couldn't open
- The build stops at once when Clang is too old

## 0.1.0

First version: Overview, CPU, Memory, Processes, Storage, Network and Settings pages in a native window on Wayland and X11.
