# Handoff

**State:** version 0.5.0 works from end to end in cloud VMs, on Ubuntu and on Windows Server 2025. It has not been run on the target laptop or on a Windows PC. The work is on `version/0.5.0`, which starts from `version/0.4.0`, which starts from `claude/syspulse-native-mvp` (0.1.0 to 0.3.0, open as a draft pull request).

**Do next:** build it on the Arch machine and go through the checklist in [docs/testing.md](docs/testing.md). The same file has one for a Windows PC.

Agents start with [AGENTS.md](AGENTS.md) and [CONTEXT.md](CONTEXT.md).

## Commands

```sh
./tools/build.sh                 # fetch pinned dependencies if missing, then build ./syspulse
tools/check-version.sh .         # build, check, test, lint, probe and a window test; ends PASSED or FAILED
blood check app core probe
blood test app core
blood lint app core probe
blood build --release syspulse.probe.main -o syspulse-probe && ./syspulse-probe
```

`blood test app` needs `pkg/`, which `./tools/fetch-blood-ui.sh` provides.

On Windows, `tools\build.ps1` builds. Without a Windows computer, push to a `version/` branch and read the Windows workflow's run on GitHub.

## Where things are

[docs/architecture.md](docs/architecture.md) lists every file. Start with `core/collect.blood` for what a reading does and `app/state.blood` for what the window knows.

## Easy to trip over

- Blood must be exactly 0.0.23. The version is pinned in `workspace.blood`, `tools/fetch-blood-ui.sh` and `BLOOD_VERSION` in `app/state.blood`; change them together.
- Name packages by folder in `blood test app core`. With their full names, `blood test` ends with an error even when every test passes.
- Call Windows only through `WinSys`, and only inside `if std.os.target() is .Windows`. A Linux call outside such a branch breaks the Windows build, and the other way round.
- Windows structures are read by position. `tools/windows/layout.c` must list every position used.
- `pkg/` holds Blood's sources unmodified. Don't edit it.
- A `ui.StyleId` lasts one frame, so `Look` is rebuilt on every draw.
- Test ending a process only on one you started.
- On Linux, `.deps/` must stay in place after building, because the binary loads `wgpu-native` from it. The font is loaded from `assets/fonts/` beside the binary.
- A canvas draws at most 256 strokes and 128 triangles. Each heat band is its own canvas, and the area under a trace is split over two.
- A control has no keyboard ring unless its style names it with `focus_for`.
- Colours come from `look.ink`, so both themes keep working. Don't write a colour in a page.
- Canvases ignore a background style. Put it on the box around them, as `strip_well` does.
- The layout linter doesn't notice a row wider than its table. `columns_for` has its own test.

## Versions

The owner asked for a separate branch for every version with major changes. This one is `version/0.5.0`. The rules are in [docs/development.md](docs/development.md#versions-and-branches).

## Needs the owner's decision

- Merging 0.3.0, then 0.4.0, then 0.5.0. `/merge-versions` in a local Claude Code session does it, following [docs/merging.md](docs/merging.md), and removes the `git switch version/0.5.0` lines afterwards.
