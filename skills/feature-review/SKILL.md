---
name: feature-review
description: Review a built kstack feature by going through it end to end in the running app like a user would, prove each functional requirement with screenshots or output, and write a draft PR in review.md. Use after kstack:feature-build is done.
---

# kstack:feature-review

Find the paths, then read the acceptance criteria in `description.md`, and `design.md`. If the status in `build.md` is not `done`, tell the user to finish `/kstack:feature-build` first:

```sh
sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-context.sh"
```

## Steps

1. Start the app from the current code, and use only the addresses it prints. Other features may be running on other ports:

   ```sh
   sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-stack.sh" up
   ```

2. Go through the whole feature end to end as a user would, from where they would start to the result they want, covering every functional requirement. Use a browser tool for pages and `curl` for APIs. Passing tests are not proof here.
3. Save the evidence for each one in `<feature_dir>/artifacts/`, named after the requirement: `fr1-export-button.png`, `fr2-response.txt`. Open each screenshot and check that it shows what you claim.
4. Check the non-functional options that were ticked in `design.md`. Measure them where you can.
5. Try to break it: empty input, bad input, no permission, and doing things twice.
6. If something fails, fix it. Then use the kstack:feature-build-test skill to add a test that would have caught it and run the affected tests, and repeat the checks the fix affects. If it shows that the design is wrong, stop and tell the user.
7. Write `<feature_dir>/review.md`.
8. Report the result of each functional requirement, any that is not proven, and the path to `review.md`. Leave the stack running for the user and give them the address. Do not open a pull request.

Use made-up data. Keep real credentials and personal data out of the artifacts, because they may end up in a pull request.

## artifacts/

This folder holds only the evidence collected while checking: screenshots, raw terminal output, API responses, logs, and other data that proves the feature works. Save output as it came, without rewriting it. Do not write documents or summaries there. The results and conclusions go in `review.md`.

## review.md

This is the draft pull request. The first line becomes its title.

```markdown
# <Short title, in the style of the repo's commits>

## Why
<The problem, and a link to the ticket.>

## What changed
<The main changes, in the order a reviewer should read them.>

## How it was verified
Commit: <sha>

| Requirement | Result | What was done | Proof |
|---|---|---|---|
| FR1: <text> | pass / fail / not checked | | [screenshot](artifacts/fr1-export-button.png) |

Tests: <the command and its result, from artifacts/tests.txt>

## Risks and rollback
<What could go wrong, migrations, and how to undo this.>

## Not included
<Known gaps and follow-up work.>
```

Write "not checked" and the reason when something could not be proven. Never mark it as a pass.

Next step: the user reviews `review.md`, then runs `/kstack:feature-pr`.
