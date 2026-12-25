# MILESTONES.md — Implementation Order

## Priority
A working, verifiable native application is more valuable than many unfinished screens. Follow this order.

## Phase 0 — Blood and environment reconnaissance
1. Inspect current official Blood repository, agent skill, guides and UI examples.
2. Record exact Blood version and APIs.
3. Inspect Claude Code's current OS/toolchain.
4. Verify Clang, Vulkan, `wgpu-native` and native UI dependencies.
5. Build/run official native UI example if the environment supports GUI.
6. Record any limitation caused by remote/headless execution.

Gate: establish whether native UI can be built in the current environment. Do not pretend a headless compile proves the app launches on the user's Arch desktop.

## Phase 1 — Project and data engine
1. Initialize/inspect repository and create feature branch.
2. Create valid Blood project using current conventions.
3. Implement pure parsers/calculations.
4. CPU, memory, uptime, network, storage, process collectors.
5. Tests with fixture inputs.
6. Optional diagnostic CLI if useful.

Gate: tests pass and diagnostic values plausibly match Linux tools. Those tools may be comparison references, not the app's core implementation.

## Phase 2 — Native UI
1. Real native window.
2. Sidebar/navigation.
3. Overview.
4. Connect real metric snapshots.
5. CPU and memory history.
6. Processes, storage and network pages.
7. Loading/unavailable/stale/error states.

Gate: app launches in an actual GUI-capable environment and displays actual metrics.

## Phase 3 — Reliability and polish
1. Refresh settings.
2. Bounded history.
3. Background tasks stop on close.
4. Handle missing files, permissions, vanished processes/interfaces.
5. Check idle resource use.
6. Verify 1920×1080 and smaller window layout if a display is available.
7. Genuine screenshots.

## Phase 4 — GitHub quality
1. README with actual commands.
2. Screenshots and architecture diagram.
3. Dependencies and limitations.
4. `.gitignore`.
5. Run final check/test/build.
6. Inspect `git diff`, status and commit history.
7. Push feature branch.
8. Open a draft PR if repository permissions allow; do not merge it.

## Scope fallback
1. Native window and overview.
2. Real CPU and memory.
3. Network and uptime.
4. Storage.
5. Processes.
6. Charts.
7. Remaining settings/pages.

Do not replace real data with hardcoded values. Keep the default build launchable.

## Definition of done
A phase is complete only with build/test/run evidence. Source code alone is not proof. A headless build is not proof that the native UI launched on the user's ThinkPad.
