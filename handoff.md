# Handoff

**State:** `main` holds versions 0.1.0 to 0.4.0, the Linux program. Both merges were tested on the owner's Arch laptop before they were pushed: the build, `check`, 85 tests, `lint`, the terminal probe and an 8-second window test on Niri all passed. The Windows port, 0.5.0, is kept on the `windows` branch and isn't in `main`.

**Do next:** go through the hands-on checklist in [docs/testing.md](docs/testing.md) on the Arch laptop.

## Commands

```sh
./tools/build.sh                 # fetch pinned dependencies if missing, then build ./syspulse
blood check app core probe
blood test app core
blood lint app core probe
blood build --release syspulse.probe.main -o syspulse-probe && ./syspulse-probe
```

`blood test app` needs `pkg/`, which `./tools/fetch-blood-ui.sh` provides.

## Where things are

[docs/architecture.md](docs/architecture.md) lists every file. Start with `core/collect.blood` for what a reading does and `app/state.blood` for what the window knows.

## Easy to trip over

- Blood must be exactly 0.0.23. The version is pinned in `workspace.blood`, `tools/fetch-blood-ui.sh` and `BLOOD_VERSION` in `app/state.blood`; change them together.
- `pkg/` holds Blood's sources unmodified. Don't edit it.
- A `ui.StyleId` lasts one frame, so `Look` is rebuilt on every draw.
- Test ending a process only on one you started.
- `.deps/` must stay in place after building, because the binary loads `wgpu-native` from it. The font is loaded from `assets/fonts/` beside the binary.
- A canvas draws at most 256 strokes and 128 triangles. Each heat band is its own canvas, and the area under a trace is split over two.
- A control has no keyboard ring unless its style names it with `focus_for`.
- Colours come from `look.ink`, so both themes keep working. Don't write a colour in a page.
- Canvases ignore a background style. Put it on the box around them, as `strip_well` does.
- The layout linter doesn't notice a row wider than its table. `columns_for` has its own test.

## Versions

The owner asked for a separate branch for every version with major changes. The rules are in [docs/development.md](docs/development.md#versions-and-branches).

| Branch | Holds | In `main` |
|---|---|---|
| `claude/syspulse-native-mvp` | 0.1.0 to 0.3.0 | Yes |
| `version/0.4.0` | 0.4.0 | Yes |
| `windows` (same commits as `version/0.5.0`) | 0.5.0, the Windows port | No, by the owner's decision |

## Needs the owner's decision

- Whether and when to merge the Windows port from `windows` into `main`.
