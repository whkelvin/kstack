---
name: kstack-feature-build
description: Build a designed kstack feature from start to finish - plan, implement, test and verify. Use after design.md is approved. For a single step, use the matching kstack-feature-build-* skill.
---

# kstack-feature-build

Run these skills in order. Each has its own instructions, so load each one when you reach it:

1. **kstack-feature-build-plan** writes `build.md`.
   - **Simple feature:** carry on.
   - **Split into tasks:** show the user the plan and wait for their go-ahead.
2. **kstack-feature-build-execute** implements the plan.
3. **kstack-feature-build-test** writes the tests and runs them until they pass.
4. **kstack-feature-build-verify** proves each requirement in the running app and writes `review.md`.

If `build.md` already exists, read its status and continue from the first unfinished step.

If a later step finds a bug, fix it, then run the tests and verification again. If it shows that the design is wrong, stop and tell the user instead of quietly building something else.

At the end, report what was built, the test result, any requirement that is not proven, and the path to `review.md`. Do not open a pull request. That is `/kstack-feature-pr`.
