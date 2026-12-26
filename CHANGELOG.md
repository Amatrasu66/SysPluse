# Changelog

Newest first. Each version from 0.4.0 on has its own branch; see [Versions and branches](docs/development.md#versions-and-branches).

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
