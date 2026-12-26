# Working on SysPulse

@AGENTS.md

## For Claude Code

- `/merge-versions` tests every version that isn't in `main` yet, oldest first, and merges each one that passes. It follows [docs/merging.md](docs/merging.md). Run it only when the owner types it.
- Long commands: the build and tests take a few minutes on the owner's laptop. Run them in the background or with a long timeout rather than cutting them short.
