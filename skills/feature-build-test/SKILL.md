---
name: feature-build-test
description: Write unit and integration tests for a kstack feature, and run the tests affected by its code changes until they pass. Use after the feature is implemented, or after a later fix.
---

# kstack:feature-build-test

Find the paths, then read the acceptance criteria in `description.md`, and `design.md`:

```sh
sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-context.sh"
```

## Steps

1. Find the project's test tools, commands and conventions, and use them.
2. List the behavior to test. Every functional requirement needs at least one test. Add the edge cases and errors named in the design.
3. Write **unit tests** for logic, passing in fakes for dependencies.
4. Write **integration tests** for the places where parts meet, such as an API endpoint with a real database. Run them on their own test infrastructure, as described below.
5. Run the tests affected by the code changes: the new tests, and the existing tests that cover the changed code or anything that uses it. Use the test tool's own way of finding them if it has one. If you cannot tell what is affected, run the whole suite. Run the type checker and linter too, if the project has them.
6. Fix and repeat until everything passes, then commit.
7. Save the commit, the commands and their raw output to `<feature_dir>/artifacts/tests.txt`.
8. Set the status in `build.md` to `done` only if everything passed.

## Integration test infrastructure

Integration tests get their own databases and other services, separate from the local dev environment, so that every run starts clean.

- Do not use the feature's stack from `kstack-stack.sh`, its data, or any other running dev service.
- Use the project's existing test setup if it does this. Otherwise add one that suits the project, such as Testcontainers or a separate Compose file for tests with its own project name.
- Create the services fresh for each run, with no data kept from earlier runs, and remove them afterwards, even when tests fail.
- Let Docker pick free ports, because other features may be running tests at the same time.
- Each test sets up the data it needs and does not depend on the order the tests run in.

## Rules

- Test what the code does through its public interface, not how it does it.
- Take expected values from the requirements, not from running the code and copying its answer.
- Make sure each new test can fail. Break the code briefly, or check the test against the version before the feature.
- When a test fails, find out why. Fix the code if the code is wrong, and the test only if the test is wrong. Never skip, delete or loosen a test to make it pass.
- Check that the tests really ran. A run that found no tests, or skipped the integration tests, has not passed.
- If a test already failed before this feature, confirm that on main and report it. It does not block `done`.
- If you cannot get a test to pass, stop and report it with its output.

Next step: `/kstack:feature-review`.
