# DESIGN_SPEC.md — SysPulse Visual & Interaction Design

Revised for 0.4.0. The heat map replaced the 0.3.0 recorder at the owner's request.

## Direction

- **Product:** a system monitor for someone whose computer feels slow, at a desk or across a room.
- **Character:** direct, warm where there is work, quiet everywhere else.
- **World:** a thermal camera pointed at the machine.
- **Moments:** Overview answers "what is slowing it down?" in a sentence, then shows it.
- **Signature:** the heat map. Each logical CPU is a band that goes from dark to amber as it works.
- **Not:** a grid of cards, gradients on surfaces, glows, sparklines as filler, uppercase labels.

## Color tokens

Surfaces are neutral graphite, so heat is the only color that stands out. Pages take colors from `look.ink`.

| Token | Dark | Light | For |
|---|---|---|---|
| Panel | `#161617` | `#F6F6F7` | What pages sit on |
| Sidebar | `#101011` | `#EBEBED` | |
| Well | `#1D1D1F` | `#FFFFFF` | Live data: heat maps, graphs, tables |
| Raised | `#303034` | `#D9D9DE` | Chosen |
| Hover | `#232326` | `#E6E6E9` | Under the pointer |
| Text, secondary, muted | `#EDEDED`, `#AAAAAF`, `#8C8C92` | `#1B1B1D`, `#515156`, `#68686E` | |
| Rules, outlines | `#2A2A2D`, `#46464B` | `#E4E4E7`, `#BDBDC3` | |
| Accent | `#F2A33A` | `#B35A00` | The one trace a page is about, and used memory |
| Live | `#57B88A` | `#1B7F4F` | |
| High, critical | `#F0803C`, `#F2646B` | `#B04A0C`, `#C0242E` | Always with the word |

The heat scale runs from idle to busy in 20 steps between five colors:

- Dark: `#26262A`, `#54301C`, `#9C4A18`, `#E8902C`, `#FFD88A`. Brighter is busier.
- Light: `#EDEDF0`, `#FBDDB0`, `#F5B04E`, `#C9540F`, `#7A1F0A`. Deeper is busier.

Never use color alone to communicate status.

## Typography
- B612 for everything. It was made for cockpit displays, stays legible at a distance, and its digits share one width.
- One weight. Size and color carry the hierarchy.
- Sizes: 30 figures, 26 the verdict, 20 titles and rates, 16 headings, 14 body, 13 small. Nothing smaller.

## Window
- Normal native window with title bar and standard behavior.
- Resizable.
- Sensible initial size around 1180×760 logical pixels if supported.
- Do not force fullscreen.
- Do not implement custom frameless chrome in MVP.
- Respect Wayland compositor behavior.

## Navigation
Persistent left sidebar, 240 wide, with a 16-point line icon and a live figure beside each page:
- Overview, Processes
- Hardware: CPU, Memory, GPU, Storage, Network, Sensors
- At the bottom: Alerts, Settings

Main area:
- Page title and concise description.
- Status/last-updated area.
- Consistent grid.
- No horizontal scrolling at 1920×1080.

## Overview hierarchy
1. Header: page name, then hostname, OS, uptime and kernel. Live, paused or stalled on the right.
2. The verdict: one sentence, with the reason under it.
3. The programs using the most, beside the heat map. Memory and network share the map's clock.
4. Storage, hottest sensor, graphics and battery in one row. What the computer doesn't have is left out.

## Detail pages
- CPU: total use as a graph, and every logical CPU as a heat band, in the same columns so both share a clock.
- Memory: a large bar of what it is used for, use over time, then the programs holding the most.
- Processes: search, sortable columns PID/process/user/state/CPU/memory/download/upload. Choosing a row replaces the note below the table with End and Force stop, and both ask first.
- GPU: busy strip, clock, memory and the programs using it. Says how the figure was obtained.
- Sensors: the hottest sensor as a strip, then every temperature, fans and the battery.
- Alerts: one row per rule with a limit and a switch, desktop notifications, then what went off.
- Storage: filesystem rows with usage bars and values, then disk activity with reads above the line and writes below.
- Network: interface selector, received above the line and sent below it on one scale, each labeled.
- Settings: theme, refresh interval and About/version.

## Interaction
- Pointing at a graph draws one line through everything on that clock. The figures beside it change to that moment, so nothing covers the data.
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
