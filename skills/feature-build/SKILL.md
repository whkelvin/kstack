---
name: feature-build
description: Build a designed kstack feature from start to finish - plan, implement and test. Use after design.md is approved. For a single step, use the matching kstack:feature-build-* skill.
---

# kstack:feature-build

Run these skills in order. Each has its own instructions, so load each one when you reach it:

1. **kstack:feature-build-plan** writes `build.md`.
   - **Simple feature:** carry on.
   - **Split into tasks:** show the user the plan and wait for their go-ahead.
2. **kstack:feature-build-execute** implements the plan.
3. **kstack:feature-build-test** writes the unit and integration tests, and runs the tests affected by the changes until they pass.

If `build.md` already exists, read its status and continue from the first unfinished step.

If a later step finds a bug, fix it, then run the affected tests again. If it shows that the design is wrong, stop and tell the user instead of quietly building something else.

At the end, report what was built, the test result, and any test that still fails. Do not go through the app as a user here. That is the next step: `/kstack:feature-review`.
