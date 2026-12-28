# kstack

My feature workflow for Claude Code. Each feature gets its own git worktree, tmux session, Docker stack and folder of documents, so several can be built at once.

## Install

```sh
claude plugin marketplace add whkelvin/kstack
claude plugin install kstack@kstack
```

Restart Claude Code. Plugin skills carry the plugin's name, so the first one is `/kstack:kstack-init`. The tables below leave out the `kstack:` part.

## Update

```sh
claude plugin update kstack@kstack
```

Then restart Claude Code. To update automatically, run `/plugin`, open **Marketplaces**, select `kstack` and turn on auto-update.

`plugin.json` has no `version` on purpose: every new commit on main then counts as an update.

Needs `git`, `tmux`, `nvim`, `docker` with Compose, `jq`, `gh`, and `ss` or `lsof`.

## Workflow

| Step | Skill | Output |
|---|---|---|
| Set up a repo, once | `/kstack-init` | `<repo>-workspace/` layout |
| Start a feature | `/kstack-feature-init [name]` | worktree, tmux session, Docker stack |
| Define it | `/kstack-feature-explore` | `description.md` |
| Design it | `/kstack-feature-design` | `design.md` |
| Build it | `/kstack-feature-build` | runs the four steps below |
| - plan | `/kstack-feature-build-plan` | `build.md` |
| - implement | `/kstack-feature-build-execute` | code |
| - test | `/kstack-feature-build-test` | tests |
| - verify | `/kstack-feature-build-verify` | `artifacts/`, `review.md` |
| Review it | `/kstack-feature-review` | TODO |
| Open the PR | `/kstack-feature-pr` | a pull request with passing checks |
| Clean up | `/kstack-feature-cleanup [name]` | |

## Layout

```
shop-workspace/
  features/
    2026-01-31-csv-export/
      artifacts/
      description.md
      design.md
      build.md
      review.md
  shop/                  the git repo
  worktree/
    csv-export/
```

`features/` is outside the git repo, so it is not backed up by pushing.

## Scripts

The steps that should work the same way every time are shell scripts in `scripts/`. You can run them without Claude.

| Script | Use |
|---|---|
| `kstack-init.sh [--fix] [--move] [path]` | Check or set up the layout |
| `kstack-feature-init.sh <name>` | Create the worktree, folder and tmux session |
| `kstack-stack.sh up\|down\|urls\|ps\|logs\|exec\|check` | Run a feature's copy of the app on free ports |
| `kstack-context.sh [name]` | Print a feature's paths |
| `kstack-feature-cleanup.sh <name> [--dry-run] [--discard]` | Remove containers, worktree and session |

Each app needs a `compose.kstack.yaml`. See [how to write one](skills/kstack-feature-init/references/compose.md).

## Archive

The skills from before kstack are in `archive/skills/`. Claude Code does not load them.
