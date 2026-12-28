---
name: kstack-feature-design
description: Design a kstack feature's APIs and database schema, and write design.md showing how each requirement is met. Use after description.md exists.
---

# kstack-feature-design

Find the paths, then read `description.md`. If it is missing, tell the user to run `/kstack-feature-explore`:

```sh
sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-context.sh"
```

## Steps

1. Trace the parts of the code this feature touches. Follow the patterns that are already there.
2. For any decision that is hard to reverse, such as a schema or a public API, sketch two options and recommend one.
3. Write `<feature_dir>/design.md`.
4. Check that every functional requirement appears in the coverage table. If one cannot be met, say so.
5. Ask the user to review the design and to choose which non-functional options apply to this feature.
6. Record their choices by ticking the boxes. Build only what is ticked.

## design.md

```markdown
# Design: <Feature name>

## Overview
<How it works, in a few sentences. Add a diagram if it helps.>

## API
### <METHOD> <path>
- **Purpose:**
- **Who can call it:**
- **Request:**
- **Response:**
- **Errors:**

## Database
<New and changed tables, columns, types, indexes and constraints. How the migration runs, and how to undo it.>

## Modules and dependencies
<Each new or changed module, its interface, and what is passed in to it: database, clock, HTTP clients, queues.>

## Decisions
| Decision | Chosen | Rejected | Why |
|---|---|---|---|

## Functional requirement coverage
| Requirement | How the design meets it |
|---|---|
| FR1 | |

## Options for non-functional requirements
<The author picks which of these are relevant.>

### NFR1: <requirement>
- [ ] **<Option>:** how it works, what it costs, when it is worth it
- [ ] **<Option>:** ...
```

Leave out sections that do not apply, such as Database when nothing is stored.

Next step: `/kstack-feature-build`.
