---
name: kstack-feature-pr
description: Open a pull request for a kstack feature from review.md, then watch its checks and fix failures until they pass.
disable-model-invocation: true
---

# kstack-feature-pr

Find the paths, then read `review.md`. If it is missing, tell the user to run `/kstack-feature-build-verify`:

```sh
sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-context.sh"
```

Run everything below from the worktree.

## 1. Check

- `git status` is clean. If not, show the user what is uncommitted and ask.
- The branch has commits that main does not, and `git diff origin/HEAD...HEAD` contains only this feature. Look for secrets and leftover debug code.
- `review.md` still matches the code. If there are commits after the one in `artifacts/verification.md`, tell the user that they have not been verified.

## 2. Open it

1. Push with `git push -u origin HEAD`.
2. Use the first line of `review.md` as the title and the rest as the body. Links to `artifacts/` do not work on GitHub, because that folder is not in the repo. In a copy of the body, replace them with the result in words.
3. If the branch already has a pull request, update it. Otherwise run `gh pr create --title ... --body-file ...`.
4. Give the user the link, and list the screenshots worth attaching by hand.

## 3. Watch it

Run `gh pr checks --watch`, in the background if it is slow. Checks can take a moment to appear after a push. If there are still none after a few minutes, tell the user that the repo has no checks.

When a check fails:
1. Read its log with `gh run view <run-id> --log-failed`.
2. Find the cause. Fix it in the worktree, run the matching test locally, commit and push.
3. Watch again.

If main has moved on and there are conflicts, merge main into the branch, run the tests, and push. Do not force-push.

Stop and ask the user if the same check fails three times, if the failure has nothing to do with this feature, or if the fix would change the design. Never disable a check or skip a test to get a pass.

When everything passes, report the link and what you had to fix. **Do not merge the pull request.** After it is merged, the next step is `/kstack-feature-cleanup`.
