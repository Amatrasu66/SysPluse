# ARCHITECTURE.md — SysPulse Technical Design

## Principle

Separate:
1. Linux data acquisition.
2. Metric parsing and calculation.
3. Application state and scheduling.
4. Native presentation.

UI must not parse `/proc` or `/sys` directly. Collectors return typed results; application state consumes snapshots; UI renders them.

## Logical modules

Use the simplest organization supported by current Blood tooling. Do not create empty placeholder files.

- `app/`: entry point, state, events/update loop.
- `collectors/`: CPU, memory, process, storage, network, system.
- `core/`: domain models, calculations, errors, history.
- `services/`: scheduler and configuration; alerts later.
- `ui/`: shell, sidebar, dashboard and detail pages.
- `tests/`: parser/calculation tests.

Validate package manifest and imports against current Blood guides/examples.

## Data model concepts

Create typed models appropriate to current Blood syntax:
- `CpuSnapshot`: elapsed time and aggregate/per-core counters.
- `CpuMetrics`: overall/per-core utilization, optional frequency.
- `MemoryMetrics`: total, available, used, swap total/used.
- `ProcessInfo`: PID, name, optional user, CPU%, memory bytes, state.
- `FilesystemInfo`: mount point, label/device, total, used, available, optional type.
- `NetworkInterfaceMetrics`: name, RX/TX counters and rates.
- `SystemInfo`: hostname, kernel, architecture, uptime.
- `SystemSnapshot`: collection time and independent collector results/errors.

Keep bytes/counters as integers internally. Format units only in UI.

## Linux data sources

### CPU
- `/proc/stat` for aggregate and per-CPU counters.
- `/proc/cpuinfo` for descriptive model information.
- Optional frequency: inspect `/sys/devices/system/cpu/cpu*/cpufreq/`; absence is normal.

### Memory
- `/proc/meminfo`.
- Prefer `MemAvailable`.
- Handle absent fields and units defensively.

### Processes
- Enumerate `/proc`.
- Numeric directory names are PIDs.
- `/proc/[pid]/stat` for counters/state; `/proc/[pid]/status` for memory/UID if needed.
- Carefully parse parenthesized `comm` field.
- Expect process exit races and permission errors.
- No root requirement.

### Storage
- Prefer verified `statvfs` or documented Blood filesystem API.
- `/proc/self/mounts` or equivalent for mount data.
- Do not use human-formatted `df` output as core implementation.

### Network
- `/proc/net/dev` or verified kernel interface.
- Compute rates from counter deltas / monotonic elapsed time.
- Handle interface name changes and counter resets.

### System
- `/proc/uptime`.
- `uname()` or documented equivalent.
- `/etc/os-release` for distribution.
- Hostname via documented API.

## Errors
Represent success, unavailable, permission denied, disappeared, parse error and I/O error distinctly. One collector failure must not fail the full snapshot. Do not silently convert parse errors to zero. Stale data must be marked.

## Sampling/concurrency
- Initial refresh on launch.
- 1s, 2s or 5s interval; 2s default if needed.
- Bounded history (e.g. 120 samples).
- Never block UI thread with procfs scans.
- Use only documented Blood concurrency.
- One bounded scheduler/worker model; no unbounded tasks.
- Stop background work on exit.

## Persistence
MVP may keep history in memory. SQLite is optional only if current Blood packages support it cleanly. Do not block MVP on persistence. Never persist process command lines by default.

## FFI
Prefer Blood built-ins. If essential capability is missing:
1. Search docs/packages/examples.
2. Confirm no supported API exists.
3. Consider a tiny C ABI binding only.
4. Document why.
5. Keep it narrow and testable.
6. Do not introduce a second app runtime.

## Validation
Use exact commands from current docs:
- `blood --version`
- relevant `blood guide ...` commands
- `blood check`
- `blood test`
- current documented build/run command.

Never assume old command syntax.
