---
name: kstack-feature-init
description: Start a new feature in a kstack repo - creates the git worktree, feature folder and tmux session, and sets up a Docker Compose stack that can run beside other features. Use when the user wants to start work on a new feature.
argument-hint: "[feature-name]"
---

# kstack-feature-init

Feature name: `$ARGUMENTS`

If it is empty, make a short kebab-case name from the conversation, such as `csv-export`. If the conversation does not say what the feature is, ask.

## 1. Create the workspace

```sh
sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-feature-init.sh" <feature-name>
```

This creates, or keeps if already there:
- `worktree/<feature-name>`, on a new branch from the latest main
- `features/YYYY-MM-DD-<feature-name>/artifacts/`
- a tmux session named after the feature, with windows `claude` and `nvim`. The commands are typed in, and the user presses Enter to start them.

If it stops with an error, report it. Do not work around it by deleting a branch, worktree or tmux session.

## 2. Make sure the app can run

The app is described by `compose.kstack.yaml` at the root of the worktree. It is committed, so most features already have it.

If the script says it is missing, read [compose.md](references/compose.md) and write it in the new worktree. Then prove that it works:

```sh
sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-stack.sh" up --feature <feature-name>
```

Open the app at the address it prints and check that it responds. Then stop it with `down`. Commit the compose file on the feature branch, separately from feature work.

## 3. Report

Give the worktree path, the feature folder, the command to open the tmux session, and whether the stack runs. The next step is `/kstack-feature-explore`, run from the new session.
