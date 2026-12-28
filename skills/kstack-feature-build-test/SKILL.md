---
name: kstack-feature-build-test
description: Write unit and integration tests for a kstack feature and run them until they pass. Use after the feature is implemented.
---

# kstack-feature-build-test

Find the paths, then read the acceptance criteria in `description.md`, and `design.md`:

```sh
sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-context.sh"
```

## Steps

1. Find the project's test tools, commands and conventions, and use them.
2. List the behavior to test. Every functional requirement needs at least one test. Add the edge cases and errors named in the design.
3. Write **unit tests** for logic, passing in fakes for dependencies.
4. Write **integration tests** for the places where parts meet, such as an API endpoint with a real database. If they need running services, start the feature's stack and use the addresses it prints:

   ```sh
   sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-stack.sh" up
   ```

5. Run the new tests, then the whole suite, along with the type checker and linter if the project has them. Fix and repeat until everything passes.
6. Save the final output to `<feature_dir>/artifacts/tests.txt`, and commit the tests.

## Rules

- Test what the code does through its public interface, not how it does it.
- Take expected values from the requirements, not from running the code and copying its answer.
- Make sure each new test can fail. Break the code briefly, or check the test against the version before the feature.
- When a test fails, find out why. Fix the code if the code is wrong, and the test only if the test is wrong. Never skip, delete or loosen a test to make it pass.
- If a test already failed before this feature, confirm that on main and report it.
- If you cannot get a test to pass, stop and report it with its output.

Next step: `/kstack-feature-build-verify`.
