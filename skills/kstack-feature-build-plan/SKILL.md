---
name: kstack-feature-build-plan
description: Break a kstack feature's design into tasks and write build.md, showing what must be done in sequence and what can be done in parallel. Use after design.md is approved.
---

# kstack-feature-build-plan

Find the paths, then read `description.md` and `design.md`. If `design.md` is missing, tell the user to run `/kstack-feature-design`:

```sh
sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-context.sh"
```

## Is it simple?

It is simple if one agent can build it in one sitting, or if splitting it would only create tasks that wait for each other. Write a short `build.md` with one task and `Type: simple`.

Otherwise, split it.

## Splitting the work

Split so that each task is easy to check. Running tasks in parallel is a bonus.

Two tasks can run in parallel only if all of these are true:
- Neither needs the other's code or decisions.
- They do not change the same files, database schema or shared types.
- Each can be tested without the other.

Settle what tasks share first: API contracts, types, schema, and module interfaces. That is usually the first phase, done by one agent. Joining the parts together and testing the whole is usually the last.

## build.md

```markdown
# Build plan: <Feature name>

**Type:** simple | split
**Status:** planned | building | testing | verifying | done

## Order
Phase 1 (sequence): T1
Phase 2 (parallel): T2, T3
Phase 3 (sequence): T4

## Tasks

### T1: <name>
- **Status:** todo | in progress | done | blocked
- **Requirements:** FR1, FR2
- **Blocked by:** none
- **Files:** <every file or folder this task may change>
- **Build:** <what to make, and the interfaces it must follow>
- **Done when:** <a check that passes or fails>

## Notes
<Anything that differed from the design, and why.>
```

Before you finish, check that:
- every functional requirement and every ticked non-functional option belongs to a task
- no two tasks in the same parallel phase list the same file

Running this skill on its own ends here. Next step: `/kstack-feature-build-execute`.
