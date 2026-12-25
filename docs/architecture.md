# Architecture

## Packages

| Path | Package | Job |
|---|---|---|
| `core/` | `syspulse.core` | Parsers, calculations, collector, text formatting. No UI. |
| `app/` | `syspulse.app` | State, pages, strips, event loop, entry point |
| `probe/` | `syspulse.probe` | Prints two readings in a terminal, for comparing with other tools |
| `pkg/` | Blood's `ui`, `abi`, `verify` | Fetched unmodified by `tools/fetch-blood-ui.sh`; not committed |

## Inside `app/`

| File | Holds |
|---|---|
| `main.blood` | The worker, the timers, the font and shutdown |
| `state.blood` | Everything the window knows, and how messages change it |
| `panels.blood` | The large plot detail pages open with, pickers and program lists |
| `reading.blood` | What each source says in one line: its figure, context and warning level |
| `strip.blood` | Traces, the pen, the time axis, the pointer readout and the shared column widths |
| `theme.blood` | Colours, type and small pieces |
| `view.blood` | Sidebar, header and choosing the page |
| `overview`, `cpu`, `memory`, `gpu`, `processes`, `storage`, `network`, `sensors`, `alerts`, `settings` | One page each |

`Reading` is the only place that decides what counts as high or critical, so the sidebar, the overview and the detail pages can't disagree.

## Inside `core/`, beyond the parsers

| File | Holds |
|---|---|
| `disk_io`, `sensors`, `gpu` | Parsers and figures for those sources |
| `sockets` | The kernel's TCP connection list, over netlink |
| `signal` | Ending a process |
| `alerts` | Rules, and deciding when one goes off |
| `notify` | One D-Bus call to the desktop's notification service |
| `settings` | The settings file |
| `linux` | The C calls those need |

## One reading

1. Every 1, 2 or 5 seconds the window puts one request in a channel that holds one item. If a reading is still running, it asks for nothing.
2. The worker owns the `Collector`, which keeps the previous counters. It reads every source and sends back one `Snapshot`.
3. The window looks for the answer every 30 ms while one is due, adds it to the histories and redraws.
4. Closing the window closes both channels. The worker sees that and ends, and `main` waits for it.

Each part of a `Snapshot` is a `Result`, so an unreadable source reaches the page as a named problem and the others still show.

On a system with one CPU, Blood's task pool has a single slot that only a waiting task gives up. There the window waits up to 50 ms for the answer instead of just looking.

## Choices

**Blood's own `ui` package.** It opens a native Wayland or X11 window and draws with Vulkan through `wgpu-native`. Nothing here uses GTK, Qt or a web view.

**`ui` as workspace members.** The usual way is `Dep { source: .Blood }`. In 0.0.23 that fails on Linux: Blood compiles downloaded packages with inline assembly turned off, and `ui`'s Linux host needs one `__asm__` directive. The compiler trusts a workspace's own members, so the same sources, unmodified and pinned to the v0.0.23 commit, build from `pkg/`. This should go away once a Blood release fixes it.

**Few C calls.** Blood 0.0.23's standard library has no public way to get a filesystem's size, open a netlink or Unix socket, or signal a process. `core/statvfs.blood` and `core/linux.blood` call libc for those. Everything else is file reading.

**Ending the right process.** A PID can be reused between a click and a signal. `Signals.Live` opens a handle on the process (`pidfd_open`), checks that its start time is the one that was on screen, and signals the handle. PID 1 is always refused.

**Notifications go through the worker.** The worker takes one job at a time, a reading or a batch of notifications, so a slow notification service can't freeze the window. It gives up after 2 seconds.

**Alerts settle before they repeat.** A rule goes off once and can go off again only after the figure moves 3 points back past its limit.

**Services for the host.** Files, the clock and disk sizes are Blood services. Tests swap in an in-memory `/proc`, a hand-driven clock and made-up disks and connections, and run whole refreshes.

**Time on the x axis is real time.** Samples are placed by when they were taken, so changing the interval or pausing doesn't distort a strip.

## Privacy

SysPulse never goes online. It opens two kinds of local socket: one to the kernel, for the list of TCP connections, and one to your desktop's session bus, for notifications. The connection list is used to add up bytes; addresses are neither shown nor kept.

It writes one file, `~/.config/syspulse/settings`, holding the refresh rate, sort order, chosen network interface and alert rules. It doesn't read process command lines at all, only names.
