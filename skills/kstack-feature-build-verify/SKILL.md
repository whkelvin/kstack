---
name: kstack-feature-build-verify
description: Run a kstack feature's stack, prove that each functional requirement works with screenshots or output, and write a draft PR in review.md. Use after the tests pass.
---

# kstack-feature-build-verify

Find the paths, then read the acceptance criteria in `description.md`:

```sh
sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-context.sh"
```

## Steps

1. Start the app from the current code, and use only the addresses it prints. Other features may be running on other ports:

   ```sh
   sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-stack.sh" up
   ```

2. Go through every functional requirement as a user would. Use a browser tool for pages and `curl` for APIs. Passing tests are not proof here.
3. Save proof of each one in `<feature_dir>/artifacts/`, named after the requirement: `fr1-export-button.png`, `fr2-response.txt`. Open each screenshot and check that it shows what you claim.
4. Check the non-functional options that were ticked in `design.md`. Measure them where you can.
5. Try to break it: empty input, bad input, no permission, and doing things twice.
6. If something fails, fix it, run the tests again, and repeat the checks it affects.
7. Write `<feature_dir>/artifacts/verification.md`, then `<feature_dir>/review.md`.
8. Set the status in `build.md` to `done` only if every functional requirement passed. Leave the stack running for the user and give them the address.

Use made-up data. Keep real credentials and personal data out of the artifacts, because they may end up in a pull request.

## artifacts/verification.md

```markdown
# Verification: <Feature name>

Commit: <sha>

| Requirement | Result | What was done | Proof |
|---|---|---|---|
| FR1 | pass / fail / not checked | | [screenshot](fr1-export-button.png) |
```

Write "not checked" and the reason when something could not be proven. Never mark it as a pass.

## review.md

This is the draft pull request. The first line becomes its title.

```markdown
# <Short title, in the style of the repo's commits>

## Why
<The problem, and a link to the ticket.>

## What changed
<The main changes, in the order a reviewer should read them.>

## How it was verified
| Requirement | Result | Proof |
|---|---|---|
| FR1: <text> | pass | [screenshot](artifacts/fr1-export-button.png) |

Tests: <the command and its result>

## Risks and rollback
<What could go wrong, migrations, and how to undo this.>

## Not included
<Known gaps and follow-up work.>
```

Next step: the user reviews `review.md`, then runs `/kstack-feature-pr`.
