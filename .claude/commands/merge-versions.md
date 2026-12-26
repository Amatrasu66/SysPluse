---
description: Test every SysPulse version not yet in main, oldest first, and merge each one that passes
argument-hint: "[--no-window]"
disable-model-invocation: true
---

The owner started this, so for this task you may merge into `main` and push to it. Nothing else changes: the rules in AGENTS.md still apply.

Context: @AGENTS.md and @CONTEXT.md

Follow @docs/merging.md from step 1 to step 6. Options from the owner: $ARGUMENTS

- Show the list of versions you found and ask once before merging the first. After that, don't ask again unless something fails.
- Merge one version at a time, oldest first, with a merge commit. Never squash or rebase.
- Merge a version only if `tools/check-version.sh` ends with `PASSED` on the merged result, and, for a version with the Windows workflow, its newest Windows run passed on that branch's newest commit.
- Run the check in the background or with a timeout of at least 15 minutes. It takes several minutes, and cutting it short isn't a failure of the version.
- At the first failure, conflict or refused push, stop. Leave `../SysPluse-merge` as it is, report what happened with the relevant lines of the log, and offer to fix the version on its own branch. Don't fix it during the merge.
- Never force-push, rewrite history, delete a branch, change or skip a test, or edit `pkg/`.
- End with the report described in step 6. Say what was tested and what wasn't.
