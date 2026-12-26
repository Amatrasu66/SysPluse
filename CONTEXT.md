# Context

What an agent needs to know about SysPulse before working on it.

## The project

SysPulse is a native system monitor and task manager for Linux, written in [Blood](https://github.com/anomalyco/blood) 0.0.23, a young systems language. It opens a real window drawn on the GPU, reads the system's figures directly, and never goes online. It is free and open source under the MIT License. A Windows port exists on its own branch, `windows`, and isn't part of `main`.

The repository is `Amatrasu66/SysPluse` on GitHub. The spelling `SysPluse` is the repository's real name; the program is SysPulse.

## Versions

Each version is a branch, and each branch starts from the one before it:

```text
main ── claude/syspulse-native-mvp ── version/0.4.0 ── version/0.5.0 = windows
        (0.1.0 to 0.3.0)
```

| Branch | Version | What it added | In `main` |
|---|---|---|---|
| `main` | 0.4.0 | The specification, these agent files and the merge procedure, then the merged Linux versions | — |
| `claude/syspulse-native-mvp` | 0.1.0 to 0.3.0 | The Linux program: every page, ending processes, alerts, saved settings | Yes |
| `version/0.4.0` | 0.4.0 | A redesign: heat map, light theme, grouped sidebar | Yes |
| `windows` and `version/0.5.0` | 0.5.0 | Windows, and a GitHub workflow that tests it there | No |

The owner keeps the Windows port off `main` for now. Don't merge `windows` or `version/0.5.0` into `main` unless the owner asks for it. `CHANGELOG.md` on `main` lists the merged versions; the one on `windows` also describes 0.5.0.

## Merging

The owner can have a local Claude Code session test each version in order and merge the ones that pass: `/merge-versions`, described in [docs/merging.md](docs/merging.md). Outside that task, agents don't merge or push to `main`.

## Where it was tested

| Where | What |
|---|---|
| Ubuntu 24.04 in a cloud VM | Every version: build, tests, lint, the window on X11 and Wayland. No real GPU, battery or temperature sensors, so those were simulated. |
| The owner's laptop, Arch Linux with Niri | 0.3.0 and 0.4.0, merged into `main`: build, `check`, tests, `lint`, the terminal probe and an 8-second window test, all passed. The hands-on checklist in [docs/testing.md](docs/testing.md) is still to do. |
| GitHub's Windows Server 2025 VM | 0.5.0 on `version/0.5.0`, by `.github/workflows/windows.yml` |
| Not yet | A Windows 10 or 11 PC |

The owner's laptop is a ThinkPad E560: Intel Core i5-6200U, Intel HD 520 graphics, 16 GB of memory, Arch Linux with the Niri Wayland compositor, Kitty and zsh, on a 1920×1080 TV.

## Where things are

| Path | Holds |
|---|---|
| `core/` | Reading the system, calculations, alerts, settings, ending processes. No window code. |
| `app/` | The window: state, pages and drawing |
| `probe/` | The same readings printed in a terminal |
| `tools/` | Build scripts and `check-version.sh` |
| `docs/` | Install, user guide, metrics, architecture, development, testing, limitations |
| `docs/spec/` | The original specification the project was built from |
| `pkg/`, `.deps/` | Downloaded by the build, not committed. `pkg/` must stay unmodified. |

[docs/architecture.md](docs/architecture.md) describes each file. [handoff.md](handoff.md) lists what is easy to trip over in Blood 0.0.23.

## Commands

```sh
./tools/build.sh                     # build ./syspulse
blood check app core probe
blood test app core
blood lint app core probe            # must report 0 findings
tools/check-version.sh <checkout>    # all of the above, plus a short window test
```
