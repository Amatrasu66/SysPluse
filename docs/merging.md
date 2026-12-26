# Merging versions into main

Each version of SysPulse waits on its own branch until it is merged into `main`. This page is the procedure for testing them one by one and merging each one that passes. A Claude Code session follows it when you type `/merge-versions`, and a person can follow it by hand.

> **The Windows port stays off `main`.** By the owner's decision, 0.5.0 is kept on the `windows` branch (the same commits as `version/0.5.0`). This procedure leaves out `version/0.5.0` and `windows` unless the owner says otherwise. 0.3.0 and 0.4.0 were merged with it on 27 December 2026.

- [What you need](#what-you-need)
- [Start it](#start-it)
- [What happens](#what-happens)
- [When it stops](#when-it-stops)
- [Rules](#rules)
- [The steps in detail](#the-steps-in-detail)

## What you need

- **Linux.** Versions before 0.5.0 build only on Linux, so the merge runs there. Windows is checked by GitHub instead; see step 4.
- Everything [Install](install.md#install-on-linux) asks for: Blood 0.0.23, Clang 19 or newer, and the libraries. Check with `blood --version` and `clang --version`.
- **A desktop session**, Wayland or X11, so that the window can be opened. Without one, the window test is skipped and the report says so.
- **Permission to push to `main`** on GitHub.
- **GitHub CLI, recommended.** With `gh` signed in (`gh auth login`), each version is merged through a pull request, and the Windows results can be read. Without it, the session asks you to check the Windows results yourself, then pushes to `main` directly.
- **Time.** Each version takes a few minutes to build and test on a laptop.

## Start it

Open a terminal and run:

```sh
git clone https://github.com/Amatrasu66/SysPluse.git
cd SysPluse
claude
```

Then type `/merge-versions`. To skip the window test, for example over SSH, type `/merge-versions --no-window`.

`main` holds this procedure, the agent files and `tools/check-version.sh` before any version is merged, so a fresh clone of `main` is enough. The rest of the documentation linked here arrives with the versions. When it has finished, run `git pull` in your checkout to bring it up to date.

## What happens

1. The session lists the versions that aren't in `main`, oldest first, and asks you once to go ahead.
2. It merges the oldest one into a copy of `main` in a separate folder, `../SysPluse-merge`. Your own checkout isn't touched.
3. It builds and tests that merged copy with `tools/check-version.sh`: build, `blood check`, `blood test`, `blood lint`, one reading in the terminal, and the window open for 8 seconds.
4. For a version with the Windows workflow (0.5.0 and later), it also needs GitHub's newest Windows run for that branch to have passed.
5. If everything passed, it merges the version into `main` and pushes. Then it does the same for the next version.
6. After the last version, it removes the "only until … is merged into main" lines from the install instructions, deletes the merge folder and reports what it did.

Nothing is merged unless every step for that version passed.

## When it stops

The session stops, explains why and leaves everything as it is when:

- your checkout has uncommitted changes, or `../SysPluse-merge` already exists
- Blood isn't 0.0.23
- a version doesn't start from the one before it
- a merge has conflicts
- any check fails, or the Windows run failed, didn't run on the newest commit, or can't be read
- `main` changed on GitHub while it was working
- a push is refused

Versions merged before the stop stay merged. To continue, fix the cause and type `/merge-versions` again; it starts from the first version that isn't merged yet.

A failing version isn't fixed during the merge. The session reports what failed and offers to fix it on that version's branch, as a separate change you decide on.

## Rules

- **Merge commits only.** Each version keeps its own commits, and the next version branch builds on them. A squash or rebase merge would give `main` copies of those commits, and every later version would conflict with them.
- **In order.** A version is merged only after the one before it.
- **Test what lands on `main`.** The tests run on the merged result, not only on the branch.
- **Never** force-push, rewrite history, delete a branch, skip or change a test to make it pass, or edit `pkg/`.
- **Version branches stay** after merging, so each version can still be found.

## The steps in detail

`$repo` is your checkout of `main`, and `$merge` is `../SysPluse-merge`.

### 1. Prepare

```sh
cd "$repo"
git status --porcelain              # must print nothing
git fetch origin --prune
blood --version                     # must say 0.0.23
gh auth status                      # optional
```

List the versions that aren't merged: `claude/syspulse-native-mvp` first if it is in the list, then the `version/*` branches by number.

```sh
git branch -r --no-merged origin/main | sed 's/^ *//' \
  | grep -E '^origin/(claude/syspulse-native-mvp|version/)' \
  | grep -vx 'origin/version/0.5.0'      # the Windows port stays off main; see the note at the top
```

Sort them with `sort -V` on the version number. Then check the line: the first must contain `origin/main`, and each one must contain the one before it.

```sh
git merge-base --is-ancestor <older> <newer> && echo ok
```

Show the list with each branch's newest commit, and ask once to go ahead.

### 2. Make the merge folder

```sh
git worktree add --detach "$merge" origin/main
```

It works on a detached copy of `main`, so no local branch changes.

### 3. Merge one version

For the next branch `B`, whose version is `X`:

```sh
cd "$merge"
git merge --no-ff --no-edit -m "Merge SysPulse X from B" "origin/B"
```

If it reports conflicts: `git merge --abort`, then stop and list the files.

### 4. Test

```sh
"$repo/tools/check-version.sh" "$merge"            # add --no-window if asked
```

The script comes from your checkout, because older versions don't have it. It must end with `PASSED`. If it doesn't, stop and report the failing steps with the end of each log it names.

If the branch has `.github/workflows/windows.yml`, check GitHub's Windows run:

```sh
gh run list --workflow windows.yml --branch B --limit 1 --json headSha,status,conclusion,url
```

`headSha` must equal `git rev-parse origin/B`, and it must be `completed` with `success`. If it is still running, wait for it with `gh run watch`. Without `gh`, ask the owner to open the workflow on GitHub's Actions page and say whether the newest run for `B` passed on that commit.

### 5. Merge on GitHub

With `gh`:

```sh
gh pr list --base main --head B --state open --json number,isDraft
gh pr create --base main --head B --title "SysPulse X" --body "<this version's CHANGELOG section>"   # if there is none
gh pr ready <number>                                                                              # if it is a draft
gh pr merge <number> --merge --match-head-commit "$(git rev-parse origin/B)"
git fetch origin
git diff --quiet HEAD origin/main && echo same     # what GitHub merged must match what was tested
git checkout --detach origin/main
```

If `git diff` shows a difference, `main` changed meanwhile: stop.

Without `gh`:

```sh
git push origin HEAD:main
```

This is refused if `main` moved on GitHub, because it isn't a force push. Then stop. GitHub marks the open pull request for `B` as merged by itself.

Go back to step 3 for the next version.

### 6. Finish

After the last version, in `$merge`, which now matches `origin/main`:

1. In `README.md` and `docs/install.md`, delete each line that ends with `# only until <version> is merged into main`.
2. In `handoff.md`, under "Needs the owner's decision", remove the item about merging.
3. Check, commit and push:

   ```sh
   git diff --check
   git commit -am "Remove the branch switch now that every version is merged"
   git push origin HEAD:main
   ```

4. Remove the folder and report:

   ```sh
   cd "$repo"
   git worktree remove "$merge"
   ```

The report lists, for each version: its commit, the result of each check, the Windows run, and the pull request or merge commit. It also says what wasn't tested, such as the window when there was no desktop session, and that the checklists for real hardware in [Testing](testing.md) are still to do.
