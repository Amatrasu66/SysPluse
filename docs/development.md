# Development

## Set up

Follow [Install](install.md) up to the build. It also fetches `pkg/`, which the window's tests need.

## Commands

```sh
./tools/build.sh                 # build ./syspulse
blood check app core probe       # types, ownership and services
blood test app core              # all tests
blood lint app core probe        # must report 0 findings

# The same readings in a terminal, for comparing with other tools
blood build --release syspulse.probe.main -o syspulse-probe && ./syspulse-probe
```

On Windows, `tools\build.ps1` takes the place of `build.sh`. The `blood` commands are the same; give the probe the name `syspulse-probe.exe`.

If your default Clang is older than 19, put `SYSPULSE_CLANG=clang-19` before the build script and `BLOOD_CC=clang-19` before other `blood` commands.

## Two systems, one source

Both systems build from the same files. `core/collect.blood` asks `std.os.target()` which one it is on and calls either the Linux parsers or `win_refresh`. Blood drops the other branch, so a Linux program contains no Windows calls and the other way round.

- Windows calls are declared in `core/windows.blood` and used in `core/win_collect.blood`. Reading fields out of the bytes they return is kept apart in `core/win_layout.blood`, so it can be tested on Linux too.
- If you read a new field, add its position to `tools/windows/layout.c`. Clang then checks it against the Windows SDK.
- Words that differ use `here(linux, windows)` from `app/words.blood`.
- A test that needs one system carries `@target(os: "linux")` or `@target(os: "windows")`.

### No Windows computer?

Every push to a `version/` branch starts the [Windows workflow](../.github/workflows/windows.yml) on GitHub's computers. One job runs the tests and compares the figures with Windows' own (`tools/windows/compare.ps1`). The other builds the program and uses its window (`tools/windows/use-window.ps1`). Pictures of every page and the program itself are in the run's `syspulse-windows` download for 7 days.

## Versions and branches

Every version with major changes gets its own branch, so each can be reviewed and returned to on its own.

| | |
|---|---|
| Branch name | `version/<number>`, for example `version/0.4.0` |
| Starts from | `main`. If the version before it isn't merged yet, start from that version's branch. |
| Holds | Everything for that version: code, tests and documentation |
| Ends as | Merged into `main` with a merge commit, never squashed. The owner decides when; [Merging versions](merging.md) is the procedure. |
| Afterwards | The branch stays, so the version can always be found |

Small fixes and documentation for a version that isn't merged go on its own branch. Fixes to a merged version get a patch version, such as `version/0.4.1`.

Versions 0.1.0 to 0.3.0 came before this rule and share one branch, `claude/syspulse-native-mvp`.

**Numbers.** Until 1.0, the middle number goes up for new features or a redesign, and the last for fixes.

### Start a version

```sh
git fetch origin
git switch -c version/0.4.0 origin/main
```

1. Change `VERSION` in `app/state.blood`.
2. Add a section for it at the top of `CHANGELOG.md`.
3. Commit in steps that each make sense alone, and push the branch.

### Before asking for a review

- [ ] `tools/check-version.sh .` ends with `PASSED`
- [ ] The window was run at 760×480 and at full size
- [ ] A fresh clone of the branch builds
- [ ] The Windows workflow passes, and its pictures look right
- [ ] `CHANGELOG.md`, the [user guide](user-guide.md) and any other page the change touches are up to date
- [ ] [Testing](testing.md) says what was tested, and what wasn't
- [ ] Screenshots show the real program
- [ ] No secrets, logs or build output are committed

## Common changes

### Add a figure

For Windows, do steps 1 and 2 in `core/win_layout.blood` and `core/win_collect.blood`, or say on the page that Windows doesn't give the figure.

1. Write a parser in `core/` that takes text and returns a value or a `CollectError`. Test it with normal, odd and broken text.
2. Add a field to `Snapshot` in `core/collect.blood` and fill it in `Collector.refresh`. Use a `Result` if the source can be unreadable.
3. Add the file to the in-memory `/proc` in `core/collect_tests.blood` and test a whole refresh.
4. Print it in `probe/main.blood` and compare it with another tool.
5. Show it on a page and add it to [How figures are calculated](metrics.md).

### Add a page

1. Add it to `Page`, `PAGES` and `Page.title` in `app/state.blood`.
2. Write `app/<name>.blood` with one function that draws it.
3. Call it from `draw` in `app/view.blood`, and give it a line in `subtitle`.
4. Give it a line in `sidebar_figure` in `app/reading.blood`.
5. Add what it should say to the page tests in `app/app_tests.blood`. They draw every page at three sizes and check its layout.

The smallest window has room for ten pages in the sidebar. An eleventh needs a new arrangement. Draw its icon in `app/icons.blood`.

### Add a setting

1. Add a field with its usual value to `Settings` in `core/settings.blood`, and handle it in `settings_text` and `parse_settings`.
2. Copy it in `State.restore` and `State.settings` in `app/state.blood`. Saving then happens by itself.
3. Add it to the table in the [user guide](user-guide.md#the-settings-file).

### Add an alert

1. Add it to `AlertKind`, `ALERT_KINDS`, `bounds`, `hold_s`, `index` and `AlertRules` in `core/alerts.blood`, and to `candidates`, where its message is written.
2. Name it for the settings file in `core/settings.blood`.
3. Label it in `rule_label` in `app/alerts.blood`.

## Easy to trip over

[handoff.md](../handoff.md) lists the surprises in Blood 0.0.23 and its `ui` package.
