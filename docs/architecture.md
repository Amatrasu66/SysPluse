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
| `reading.blood` | What each source says in one line: its figure, context and warning level |
| `strip.blood` | Traces, the pen, the time axis and the shared column widths |
| `theme.blood` | Colours, type and small pieces |
| `view.blood` | Sidebar, header and choosing the page |
| `overview`, `cpu`, `memory`, `processes`, `storage`, `network`, `settings` | One page each |

`Reading` is the only place that decides what counts as high or critical, so the sidebar, the overview and the detail pages can't disagree.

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

**One C call.** Blood 0.0.23's standard library has no public way to get a filesystem's size, so `core/statvfs.blood` calls libc's `statvfs`. Everything else is file reading.

**Services for the host.** Files, the clock and disk sizes are Blood services. Tests swap in an in-memory `/proc`, a hand-driven clock and made-up disks, and run whole refreshes.

**Time on the x axis is real time.** Samples are placed by when they were taken, so changing the interval or pausing doesn't distort a strip.

## Privacy

SysPulse makes no network connections and writes no files. It doesn't read process command lines at all, only names.
