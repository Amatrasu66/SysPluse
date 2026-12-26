# Tasks

## Done
- [x] Study Blood's documentation, agent skill and `ui` package; pin 0.0.23
- [x] Parsers and collectors for CPU, memory, network, storage, processes and system details
- [x] Terminal probe, compared with standard tools
- [x] Native window with ten pages, on X11 and Wayland
- [x] Starting, paused, stalled and unreadable states
- [x] Search, sorting, interface choice, refresh interval, Ctrl+F
- [x] Bounded histories, one background worker, clean exit
- [x] Tests, lint, screenshots and documentation
- [x] One-command build with pinned dependencies
- [x] Redesign around one recorder strip, one file per page, bundled B612
- [x] MIT License and contributing guide
- [x] GPU, sensors, battery, disk activity and network use per program
- [x] User, install, troubleshooting and development guides, and a changelog
- [x] Ending processes, alerts with notifications, pointer readouts, saved settings
- [x] Redesign around a heat map, with a light theme and a grouped sidebar
- [x] Windows: collectors, ending programs, notifications, and a workflow that builds and tests it

## Next
- [ ] Run the target machine checklist in [docs/testing.md](docs/testing.md)
- [ ] Run the Windows PC checklist in the same file
- [ ] An icon for `syspulse.exe`
- [ ] Stop drawing while minimised
- [ ] Redraw only when a reading arrives; the timers currently cause extra frames
- [ ] Lay out only the visible process rows (`v.list`)

## Later
- [ ] macOS: a new collector, then a build and test machine
- [ ] GPU use with Intel's `xe` driver
- [ ] Use `ui` as a normal dependency once a Blood release builds it on Linux
