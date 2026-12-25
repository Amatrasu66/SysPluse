# DESIGN_SPEC.md — SysPulse Visual & Interaction Design

## Direction

A premium, restrained technical desktop utility. It should look like a carefully designed Linux application, not a generic SaaS admin template.

Keywords:
- Dark graphite surfaces.
- High information density without clutter.
- Clear typography and alignment.
- Subtle borders and restrained accent.
- Functional charts, not decorative charts.
- No glassmorphism overload, neon glow, excessive gradients or oversized rounded cards.
- Readable at 1920×1080 and smaller windows.

## Color tokens

Approximate values; validate contrast after rendering.

- App background: `#101216`
- Sidebar: `#15191F`
- Main surface: `#1A1F27`
- Elevated surface: `#202630`
- Border: `#2B3440`
- Primary text: `#E8ECF2`
- Secondary text: `#9AA6B2`
- Muted text: `#6F7B88`
- Primary accent: `#70A7FF`
- Normal: `#52C99A`
- Warning: `#E8B45B`
- Critical: `#EF6B73`

Never use color alone to communicate status.

## Typography
- Clean system sans-serif for UI.
- Tabular numerals for metrics.
- Monospaced text for PID and technical identifiers where appropriate.
- Strong hierarchy: page title, metric value, label, supporting detail.
- Avoid tiny labels; target a 40-inch 1080p TV viewing distance.

## Window
- Normal native window with title bar and standard behavior.
- Resizable.
- Sensible initial size around 1180×760 logical pixels if supported.
- Do not force fullscreen.
- Do not implement custom frameless chrome in MVP.
- Respect Wayland compositor behavior.

## Navigation
Persistent left sidebar:
- SysPulse mark/name.
- Overview
- CPU
- Memory
- Processes
- Storage
- Network
- Settings at bottom.

Main area:
- Page title and concise description.
- Status/last-updated area.
- Consistent grid.
- No horizontal scrolling at 1920×1080.

## Overview hierarchy
1. Header: Overview, subtitle, live/paused indicator, last update.
2. Four metric cards: CPU, memory, storage, network.
3. Prominent CPU history chart.
4. Memory history/breakdown.
5. Top processes table.
6. System information: hostname, kernel, uptime.

Metric cards show label, large current value, supporting context and sparkline only when real history exists.

## Detail pages
- CPU: overall/per-core utilization and history.
- Memory: used/available/total visualization and swap.
- Processes: search, sortable columns PID/process/CPU/memory/state; no kill button.
- Storage: filesystem rows with usage bars and values.
- Network: interface selector and separately labeled RX/TX rates.
- Settings: refresh interval and About/version.

## Interaction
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
