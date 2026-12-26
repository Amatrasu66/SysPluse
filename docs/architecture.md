# Architecture

SysPulse is one native program. A background worker reads the system's figures, and a window draws them. It runs on Linux and Windows from one source.

- [The parts](#the-parts)
- [One reading](#one-reading)
- [Windows](#windows)
- [What a message does](#what-a-message-does)
- [Ending a process](#ending-a-process)
- [Alerts and notifications](#alerts-and-notifications)
- [Settings](#settings)
- [Files](#files)
- [Choices](#choices)
- [Privacy and safety](#privacy-and-safety)

## The parts

This is the Linux side. On Windows only the top box changes.

```mermaid
flowchart TB
    subgraph Linux
        FS["/proc, /sys, statvfs"]
        NL["TCP list over netlink"]
        BUS["Notification service over D-Bus"]
        PROC["Processes"]
    end
    subgraph core["core/ (no window code)"]
        COL[Collector and parsers]
        AL[Alert rules]
        NO[Notifier]
        SI[Signals]
        SE[Settings file]
    end
    subgraph app["app/ (the window)"]
        ST[State and histories]
        PG[Pages and strips]
    end
    FS --> COL
    NL --> COL
    COL -- Snapshot --> ST
    ST --> PG
    PG -- messages --> ST
    ST --> AL
    AL -. alerts .-> NO
    NO --> BUS
    ST -- after you confirm --> SI
    SI --> PROC
    ST <--> SE
```

| Path | Package | Job |
|---|---|---|
| `core/` | `syspulse.core` | Parsers, calculations, collector, alerts, settings and signals. Knows nothing about the window. |
| `app/` | `syspulse.app` | State, pages, strips, event loop and entry point |
| `probe/` | `syspulse.probe` | Prints the same readings in a terminal, for comparing with other tools |
| `pkg/` | Blood's `ui`, `abi`, `verify` | Fetched unmodified by `tools/fetch-blood-ui.sh`; not committed |
| `tools/` | | Build script and pinned downloads |
| `assets/` | | The B612 font |

## One reading

```mermaid
sequenceDiagram
    participant W as Window
    participant T as Worker
    participant K as Kernel
    W->>T: Read (channel holds one)
    T->>K: Read files, ask for TCP list
    K-->>T: Text and counters
    T->>T: Compare with the last counters
    T-->>W: Snapshot (channel holds one)
    W->>W: Add to histories, check alerts, redraw
```

1. Every 1, 2 or 5 seconds the window puts one job in a channel that holds one item. If the worker is still busy, it asks for nothing.
2. The worker owns the `Collector`, which keeps the previous counters. It reads every source and sends back one `Snapshot`.
3. The window looks for the answer every 30 ms while one is due, adds it to the histories and redraws.
4. Closing the window closes both channels. The worker sees that and ends, and `main` waits for it.

The first reading has nothing to compare with, so a second follows 0.6 seconds later.

Sources that can fail are `Result`s inside the `Snapshot`, so an unreadable one reaches its page as a named problem and the others still show.

On a system with one CPU, Blood's task pool has a single slot that only a waiting task gives up. There the window waits up to 50 ms for the answer instead of just looking.

## Windows

`Collector.refresh` in `core/collect.blood` is the fork. On Windows it calls `win_refresh`, which fills the same `Snapshot`, so everything after that point is shared: alerts, histories, pages and settings.

| Part | Linux | Windows |
|---|---|---|
| Readings | `/proc`, `/sys`, `statvfs`, netlink | Win32 calls and performance counters |
| End | `SIGTERM` through a pidfd | `WM_CLOSE` to the program's windows |
| Force stop | `SIGKILL` through a pidfd | `TerminateProcess` on a handle |
| Notification | D-Bus | `Shell_NotifyIcon`; its icon goes away after 10 seconds |
| Settings | `~/.config/syspulse/settings` | `%APPDATA%\SysPulse\settings` |
| Drawing | Vulkan through `wgpu-native` | Direct3D 12, inside Blood's `ui` |
| Failing to start | Message in the terminal | Message box |

`std.os.target()` is known while building, so the branch for the other system isn't in the program.

Windows returns structures, not text. `core/win_layout.blood` reads their fields by position and needs no Windows to be tested. `tools/windows/layout.c` compares those positions with the Windows SDK.

## What a message does

Clicks, typing, timers and pointer movement all become a `Msg`. `handle` in `app/main.blood` does whatever touches the computer: it takes the worker's answers, sends signals and saves settings. `update` in `app/state.blood` changes only the `State`. `draw` in `app/view.blood` turns the `State` into a window and changes nothing.

This is why nearly everything can be tested without opening a window.

## Ending a process

A PID can be given to another process between a click and a signal, so `Signals.Live`:

1. refuses PID 1, or on Windows a process Windows depends on
2. opens a handle on the process, with `pidfd_open` or `OpenProcess`
3. checks that its start time is the one that was on screen
4. acts on the handle, not the number. End on Windows sends its message to the windows that belong to the PID, while the handle keeps that PID from being given away.

## Alerts and notifications

`AlertWatch.check` looks at each new `Snapshot`. An alert goes off once its figure has stayed past the limit long enough, then waits until the figure is more than 3 points back.

Alerts are listed in the window at once. Notifications are given to the worker as a job of their own, so a slow notification service can't freeze the window. The worker writes one D-Bus call to the session bus itself and gives up after 2 seconds.

## Settings

`State.settings` gathers the choices worth keeping. After each message, `handle` compares them with what they were before and saves if they differ. The file is written beside the old one and renamed over it, so a crash can't leave half a file. A line that can't be understood keeps its usual value.

## Files

### `core/`

| File | Holds |
|---|---|
| `collect` | `Collector`, `Snapshot` and one whole refresh |
| `cpu`, `memory`, `network`, `storage`, `process`, `system` | Parsers and figures for those sources |
| `disk_io`, `sensors`, `gpu` | The same for disks, temperatures, fans, batteries and graphics cards |
| `sockets` | The kernel's TCP connections, over netlink |
| `alerts` | Rules, and deciding when one goes off |
| `notify` | The D-Bus call to the notification service |
| `signal` | Ending a process |
| `settings` | Reading and writing the settings file |
| `history` | The last 120 readings of one figure |
| `format` | Numbers as text: "2.4 MiB/s", "1 h 46 min" |
| `error` | The reasons a source can't be read |
| `linux`, `statvfs` | C calls on Linux |
| `windows` | C calls on Windows |
| `win_layout` | Fields inside the structures Windows returns |
| `win_collect` | One whole refresh on Windows |

### `app/`

| File | Holds |
|---|---|
| `main` | The worker, timers, font, signals, saving and shutdown |
| `state` | Everything the window knows, and how messages change it |
| `view` | Sidebar, header and choosing the page |
| `reading` | What each source says in one line: its figure, context and warning level |
| `verdict` | The sentence Overview opens with |
| `strip` | Heat bands, traces, the time axis, the pointer readout and shared column widths |
| `icons` | The sidebar's line icons |
| `panels` | The large plot detail pages open with, pickers and program lists |
| `words` | Text that differs between Linux and Windows |
| `theme` | Both themes' colours, the heat scale, type and small pieces |
| `overview`, `cpu`, `memory`, `gpu`, `processes`, `storage`, `network`, `sensors`, `alerts`, `settings` | One page each |

`reading` is the only place that decides what counts as high or critical, so the sidebar, the overview and the detail pages can't disagree.

Files ending in `_tests` hold the tests.

## Choices

**Blood's own `ui` package.** It opens a native Wayland, X11 or Windows window and draws with Vulkan or Direct3D 12. Nothing here uses GTK, Qt or a web view.

**`ui` as workspace members.** The usual way is `Dep { source: .Blood }`. In 0.0.23 that fails on Linux: Blood compiles downloaded packages with inline assembly turned off, and `ui`'s Linux host needs one `__asm__` directive. The compiler trusts a workspace's own members, so the same sources, unmodified and pinned to the v0.0.23 commit, build from `pkg/`. This should go away once a Blood release fixes it.

**Few C calls on Linux.** Blood 0.0.23's standard library has no public way to get a filesystem's size, open a netlink or Unix socket, or signal a process. `core/statvfs.blood` and `core/linux.blood` call libc for those. Everything else is file reading.

**Services for the host.** Files, the clock, disk sizes, connections, signals and notifications are Blood services. Tests swap in an in-memory `/proc`, a hand-driven clock, and made-up disks and connections, and run whole refreshes.

**Time on the x axis is real time.** Samples are placed by when they were taken, so changing the interval or pausing doesn't distort a strip.

## Privacy and safety

SysPulse never goes online. On Linux it opens two kinds of local socket: one to the kernel, for the list of TCP connections, and one to your desktop's session bus, for notifications. The connection list is used to add up bytes; addresses are neither shown nor kept.

It writes one file, the settings file, holding the theme, refresh rate, sort order, chosen network interface and alert rules. It doesn't read process command lines at all, only names.

It runs with your own rights and never asks for more.
