# DESIGN_SPEC.md — SysPulse Visual & Interaction Design

Revised for 0.3.0. The recorder replaced the original blue card dashboard at the owner's request.

## Direction

A multi-channel chart recorder. Readings are pens on one strip with one clock, so what happened together lines up.

- **For:** someone asking "what is this computer busy with?", at a desk or across a room.
- **Character:** exact, unhurried, candid.
- **One system:** every reading is a name, a strip and a figure, in the same three columns on every page.
- **Signature:** the pen at the live edge of each trace. It lifts when readings pause.
- **Not:** a grid of cards, gradients, glows, sparklines as filler, decorative icons, uppercase labels.

## Color tokens

Neutral graphite. Pages sit on the panel, and live data sits in recessed wells.

- Panel: `#202223`
- Sidebar: `#191B1C`
- Well: `#121414`, ruled with `#272A2A`
- Raised (selection, hover): `#2E3132`
- Control outline: `#4A4F4E`
- Primary text: `#ECEEEC`
- Secondary text: `#AEB3B1`
- Muted: `#8F9593`
- Accent: `#5FD4C4`, the blue-green of a fluorescent display tube. Only for the leading trace and "Live".
- Warning: `#E5B454`
- Critical: `#F0727A`

Never use color alone to communicate status.

## Typography
- B612 for everything. It was made for cockpit displays, stays legible at a distance, and its digits share one width.
- One weight. Size and color carry the hierarchy.
- Sizes: 30 figures, 24 title, 21 rates, 17 headings, 14.5 body, 13 small. Nothing smaller.

## Window
- Normal native window with title bar and standard behavior.
- Resizable.
- Sensible initial size around 1180×760 logical pixels if supported.
- Do not force fullscreen.
- Do not implement custom frameless chrome in MVP.
- Respect Wayland compositor behavior.

## Navigation
Persistent left sidebar:
- SysPulse name.
- Overview
- CPU
- Memory
- GPU
- Processes
- Storage
- Network
- Sensors
- Alerts
- Settings at bottom.
- The current CPU, memory, GPU, process, storage and temperature figures, and the number of active alerts, beside their pages.

Main area:
- Page title and concise description.
- Status/last-updated area.
- Consistent grid.
- No horizontal scrolling at 1920×1080.

## Overview hierarchy
1. Header: page name, then hostname, OS, uptime and kernel. Live, paused or stalled on the right.
2. The recorder: CPU (tallest, in the accent), memory and network on one clock.
3. Storage, as a bar in the same columns. It has no clock because it barely moves.
4. Busiest processes beside what memory is used for.

## Detail pages
- CPU: overall/per-core utilization and history.
- Memory: used/available/total visualization and swap.
- Processes: search, sortable columns PID/process/user/state/CPU/memory/download/upload. Choosing a row replaces the note below the table with End and Force stop, and both ask first.
- GPU: busy strip, clock, memory and the programs using it. Says how the figure was obtained.
- Sensors: the hottest sensor as a strip, then every temperature, fans and the battery.
- Alerts: one row per rule with a limit and a switch, desktop notifications, then what went off.
- Storage: filesystem rows with usage bars and values, then disk activity with reads above the line and writes below.
- Network: interface selector, received above the line and sent below it on one scale, each labeled.
- Settings: refresh interval and About/version.

## Interaction
- Pointing at a strip draws one rule through every trace on that clock, with each value beside it and the time below.
- Navigation does not restart collectors.
- Collection continues at configured interval.
- Show stale state if collection is delayed.
- One collector failure must not break other pages.
- Search/sorting should be responsive.
- Explain less obvious metrics with help text/tooltips where supported.

## Charts
Use only current documented native drawing/chart APIs. If no chart widget exists, use supported custom drawing. Charts use actual rolling history, bounded to 60–120 points, with labels and units. If charts cannot be implemented reliably, show compact numeric history rather than fake smooth curves.

## Visual QA
- No clipped text, overlaps or horizontal overflow.
- Readable labels at 1920×1080.
- Long process names truncate safely.
- Empty/error/loading states are designed.
- Resizing works.
- Capture only genuine application screenshots; never present mockups as real screenshots.
