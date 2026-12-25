# Handoff

**State:** version 0.1.0 works from end to end in a cloud VM. It has not been run on the target laptop. The work is on `claude/syspulse-native-mvp`, for review as a draft pull request.

**Do next:** build it on the Arch machine and go through the checklist in [docs/testing.md](docs/testing.md).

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

- `core/collect.blood`: what one reading does
- `app/main.blood`: the worker, the timers and shutdown
- `app/state.blood`: everything the window knows, and how messages change it
- `app/view.blood`, `overview.blood`, `pages.blood`: the pages
- `app/theme.blood`, `charts.blood`: colours, type, shared pieces and charts

## Easy to trip over

- Blood must be exactly 0.0.23. The version is pinned in `workspace.blood`, `tools/fetch-blood-ui.sh` and `BLOOD_VERSION` in `app/state.blood`; change them together.
- `pkg/` holds Blood's sources unmodified. Don't edit it.
- A `ui.StyleId` lasts one frame, so `Look` is rebuilt on every draw.
- `.deps/` must stay in place after building, because the binary loads `wgpu-native` from it.

## Needs the owner's decision

- The license
- Merging the pull request
