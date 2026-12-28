---
name: kstack-feature-cleanup
description: Remove a finished kstack feature's Docker containers, git worktree and tmux session. Keeps the branch and the feature folder.
argument-hint: "[feature-name]"
disable-model-invocation: true
---

# kstack-feature-cleanup

Feature name: `$ARGUMENTS`. If it is empty, get it from `sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-context.sh"`.

1. See what would be removed:

   ```sh
   sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-feature-cleanup.sh" <feature-name> --dry-run
   ```

2. Check that the feature is finished with `gh pr view <feature-name> --json state,url`. If the pull request is not merged, or there is none, tell the user and ask before going on.
3. Run the same command without `--dry-run`.

This removes the containers with their data volumes, the worktree, and the tmux session. It keeps the git branch and the documents in `features/`.

If it stops because of uncommitted changes, show them to the user. Use `--discard` only if they say those changes can be lost.

If you are running inside the feature's tmux session, the script leaves the session open. Give the user the command it prints.
