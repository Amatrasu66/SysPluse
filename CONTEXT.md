# Context

What an agent needs to know about SysPulse before working on it.

## The project

SysPulse is a native system monitor and task manager for Linux and Windows, written in [Blood](https://github.com/anomalyco/blood) 0.0.23, a young systems language. It opens a real window drawn on the GPU, reads the system's figures directly, and never goes online. It is free and open source under the MIT License.

The repository is `Amatrasu66/SysPluse` on GitHub. The spelling `SysPluse` is the repository's real name; the program is SysPulse.

## Versions

Each version is a branch, and each branch starts from the one before it, so they form one line:

```text
main ── claude/syspulse-native-mvp ── version/0.4.0 ── version/0.5.0
        (0.1.0 to 0.3.0)
```

| Branch | Version | What it added |
|---|---|---|
| `main` | none | The project specification, and the agent files and merge procedure, so that a clone of `main` can start the merge |
| `claude/syspulse-native-mvp` | 0.1.0 to 0.3.0 | The Linux program: every page, ending processes, alerts, saved settings. Draft pull request [#1](https://github.com/Amatrasu66/SysPluse/pull/1). |
| `version/0.4.0` | 0.4.0 | A redesign: heat map, light theme, grouped sidebar |
| `version/0.5.0` | 0.5.0 | Windows, and a GitHub workflow that tests it there. Also these agent files and [docs/merging.md](docs/merging.md). |

`CHANGELOG.md` on the newest branch lists every version in detail. Until a version is merged, `main` doesn't have it.

## Merging

The owner can have a local Claude Code session test each version in order and merge the ones that pass: `/merge-versions`, described in [docs/merging.md](docs/merging.md). Outside that task, agents don't merge or push to `main`.

If your checkout has no `app/` or `core/` folder, you are on `main` before the versions were merged. The program and most documentation are on the version branches until then, so links to them don't work yet.

## Where it was tested

| Where | What |
|---|---|
| Ubuntu 24.04 in a cloud VM | Every version: build, tests, lint, the window on X11 and Wayland. No real GPU, battery or temperature sensors, so those were simulated. |
| GitHub's Windows Server 2025 VM | 0.5.0, after every push, by `.github/workflows/windows.yml` |
| Not yet | The owner's laptop, a Windows 10 or 11 PC, real graphics hardware |

The owner's laptop is a ThinkPad E560: Intel Core i5-6200U, Intel HD 520 graphics, 16 GB of memory, Arch Linux with the Niri Wayland compositor, Kitty and zsh, on a 1920×1080 TV. [docs/testing.md](docs/testing.md) has the checklist for it.

## Where things are

| Path | Holds |
|---|---|
| `core/` | Reading the system, calculations, alerts, settings, ending processes. No window code. |
| `app/` | The window: state, pages and drawing |
| `probe/` | The same readings printed in a terminal |
| `tools/` | Build scripts, `check-version.sh`, Windows test scripts |
| `docs/` | Install, user guide, metrics, architecture, development, testing, limitations |
| `docs/spec/` | The original specification the project was built from |
| `pkg/`, `.deps/` | Downloaded by the build, not committed. `pkg/` must stay unmodified. |

[docs/architecture.md](docs/architecture.md) describes each file. [handoff.md](handoff.md) lists what is easy to trip over in Blood 0.0.23.

## Commands

```sh
./tools/build.sh                     # build ./syspulse (Windows: tools\build.ps1)
blood check app core probe
blood test app core
blood lint app core probe            # must report 0 findings
tools/check-version.sh <checkout>    # all of the above, plus a short window test
```
