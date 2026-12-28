---
name: kstack-feature-build-execute
description: Implement the tasks in a kstack feature's build.md, using subagents for parallel work and tracking progress in the file. Use after build.md exists.
---

# kstack-feature-build-execute

Find the paths, then read `description.md`, `design.md` and `build.md`. If `build.md` is missing, use the kstack-feature-build-plan skill first:

```sh
sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-context.sh"
```

All code changes happen in the feature's worktree, never in the main repo folder.

## Running the plan

**Simple plan:** build it yourself.

**Split plan:** work through the phases in order. For each phase:

1. Mark its tasks `in progress` in `build.md`.
2. Start one subagent per task. Start the tasks of a parallel phase together.
3. When they finish, read each diff yourself. Check it against the task, then run the task's "Done when" check.
4. Commit each finished task separately and mark it `done`.
5. Start the next phase only when every task in this one is done. If a task is stuck, mark it `blocked`, note why, and tell the user.

You are the only one who edits `build.md` and commits. The subagents share one worktree, so having them do it would cause conflicts.

## What to tell each subagent

- The paths to the worktree, `description.md`, `design.md` and `build.md`, and its task number.
- Change only the files listed for the task. If another file has to change, stop and report it.
- Do not commit, switch branches, stash, or edit `build.md`.
- Follow the dependency rule below.
- Report what changed, the check that was run and its output, and anything that differs from the design.

## Dependency rule

Every module receives its dependencies from outside, so tests can pass in fakes. This covers databases, HTTP clients, queues, file storage, the clock, random values and configuration.

- Pass them in as constructor or function parameters, using the style the codebase already has.
- Create the real ones in one place, where the app starts.
- Do not create a client, read the environment or call the system clock inside business logic.
- Plain parameters are enough. Do not add a dependency injection framework unless the project already uses one.

Next step: `/kstack-feature-build-test`.
