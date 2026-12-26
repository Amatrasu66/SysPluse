# Instructions for coding agents

These rules are for any AI coding agent working on SysPulse: Claude Code, Codex, Cursor or another. `CLAUDE.md` loads this file. [CONTEXT.md](CONTEXT.md) explains what the project is and where it stands.

## Before changing anything

- Read [CONTEXT.md](CONTEXT.md), [CONTRIBUTING.md](CONTRIBUTING.md) and [handoff.md](handoff.md).
- Blood must be exactly 0.0.23. Check with `blood --version`.
- Don't invent Blood syntax, imports, package names, compiler options or UI methods. Look them up in Blood's own sources and documentation.

## Branches

- Every version with major changes gets its own branch, `version/<number>`, starting from the newest version branch that isn't merged yet. Rules: [docs/development.md](docs/development.md#versions-and-branches).
- `windows` holds the Windows port, 0.5.0, and has the same commits as `version/0.5.0`. The owner keeps it off `main` for now: don't merge it unless the owner asks.
- Don't push to `main` or merge a pull request. The one exception is the merge task in [docs/merging.md](docs/merging.md), and only when the owner starts it in that session.
- Never force-push, rewrite pushed history or delete a branch.

## Every change

- Update the documentation and `CHANGELOG.md` in the same branch as the change.
- Before each commit, run the checks and look at what is staged:

  ```sh
  blood check app core probe
  blood test app core
  blood lint app core probe        # must report 0 findings
  git diff --check
  git status
  ```

  `tools/check-version.sh .` runs the build, these three and a short window test in one go.
- Stage no secrets, `.env` files, keys, logs, build output or personal data.
- Say only what really happened. If a test, build or launch didn't run, say so. Screenshots must show the real program.

## The program's own rules

- Show a figure only if it was read. Name the problem when it wasn't.
- Nothing goes online: no internet connections and no telemetry. The settings file is the only file it writes.
- Never end a process without asking first. When testing ending processes, end only ones you started yourself, and choose them by name, not by position in a list.
- Never read or store process command lines.
- Don't edit `pkg/`. It holds Blood's own sources, unmodified.
- Stay native. Don't switch to Electron, Tauri, GTK, Qt or a web view.

## On the owner's computer

- Don't use `sudo`, install system-wide packages or change system settings without asking. That includes the bootloader, kernel, display manager, compositor, firewall and network.
- Don't run destructive commands such as `rm -rf` on anything you didn't create, or format or wipe disks.
- Don't end the owner's processes or system processes.
- Don't publish releases, change repository visibility or change account settings.
