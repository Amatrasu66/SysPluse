# PRODUCT_SPEC.md — SysPulse Requirements

## Goal

Deliver a functional native Linux desktop system monitor, implemented primarily in Blood. The MVP must be genuinely useful, not a static mockup.

## MVP requirements

### Overview dashboard
- CPU utilization percentage.
- Per-core CPU utilization if reliable.
- Memory total, used, available and percentage.
- Swap total and used.
- Root and other mounted filesystem usage.
- Network receive/transmit rates for selected interface.
- System uptime.
- Hostname, kernel and OS identification where available.
- Top processes by CPU and memory.
- Last-updated indicator and per-collector error states.

### CPU
- Overall and per-core utilization.
- CPU model and logical CPU count where available.
- Frequency only if reliable source exists.
- Rolling history graph.
- First sample must be initializing, not a fabricated percentage.

### Memory
- Total, used, available and cached/buffered where meaningful.
- Swap usage.
- Prefer `MemAvailable` when present; never equate `MemFree` with available memory.
- Explain calculation.

### Processes
- PID, name/command, user if available, CPU%, memory and state.
- Search/filter and sort by CPU/memory.
- Handle processes disappearing between enumeration and read.
- Handle permission denied.
- No process termination controls in MVP.
- Parse `/proc/[pid]/stat` carefully: the command field is parenthesized and may contain spaces/parentheses.

### Storage
- Mounted filesystems: mount point, filesystem type, total, used, available and percentage.
- Exclude or classify pseudo filesystems.
- Handle inaccessible mounts and removable drives.
- Do not scan raw disks.
- Prefer a verified native filesystem statistics API such as `statvfs` or a documented Blood equivalent.

### Network
- Interface list and selection.
- RX/TX byte counters and rates.
- Handle interface appearance/disappearance and counter resets.
- Exclude loopback by default.
- Clearly label B/s, KiB/s or MiB/s.
- First sample is initializing, not fake throughput.

### Settings
- Refresh choices: 1s, 2s, 5s.
- Use 2s default if 1s polling is too expensive.
- Persist settings only through a reliable documented mechanism.

## Quality requirements
- UI stays responsive during collection.
- Collector failure does not crash the application.
- No fake production metrics.
- Clear unavailable, permission-limited, loading, stale and error states.
- Bounded history buffers.
- No excessive polling or unbounded tasks.
- Monotonic elapsed time for rate calculations where possible.
- Separate collection from rendering.
- Tests cover calculations and malformed/missing input.
- Application closes cleanly and stops background work.
- No network calls or telemetry.

## Acceptance criteria
1. A native window launches in a supported Linux GUI environment.
2. Dashboard displays real metrics.
3. CPU and network rates update correctly after two samples.
4. Memory values are internally consistent.
5. Process list loads, sorts and filters.
6. Storage page reports mounted filesystem capacity.
7. UI remains responsive.
8. Missing files, permissions and disappearing processes do not crash the app.
9. Unit tests for parsing and calculations pass.
10. Current documented Blood check/test/build commands succeed.
11. README explains dependencies, build, run and limitations.
12. No unverified features are marked complete.
