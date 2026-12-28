---
name: init
description: Check that a git repo is set up for the kstack feature workflow, and fix the folder layout if it is not. Use once per repo, before kstack:feature-init.
argument-hint: "[path-to-repo]"
---

# kstack:init

Every kstack repo sits in a workspace folder. For a repo called `shop`:

```
shop-workspace/
  features/                    one folder per feature, outside git
    2026-01-31-csv-export/
      artifacts/               screenshots, test output, API responses
      description.md
      design.md
      build.md
      review.md
  shop/                        the git repo
  worktree/                    one git worktree per feature
    csv-export/
```

## Steps

1. Check the repo. This changes nothing:

   ```sh
   sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-init.sh" [path-to-repo]
   ```

2. If it prints `ready`, say so and skip to the end.
3. Otherwise tell the user what is missing, and fix it:
   - **No git repo, or no `features/` or `worktree/`:** run it again with `--fix`.
   - **Wrong parent folder:** ask first, naming the old and new paths. Moving a repo breaks open editors, running processes and saved paths. If they agree, run it again with `--move`.
   - **No first commit:** ask the user what to commit. Do not commit files for them without asking.
4. Run the check again and report the result. After a move, tell the user to restart Claude Code from the new path.

Once the repo is ready, suggest `/kstack:seed-skills`, which copies in skills that fit the project.
