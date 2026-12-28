---
name: seed-skills
description: Copy the project-specific skills that fit a project, such as react-best-practices, from kstack into its .claude/skills folder. Use after kstack:init, or when a project starts using a new framework.
argument-hint: "[skill-name...]"
---

# kstack:seed-skills

Skills requested: `$ARGUMENTS`

kstack keeps skills that only suit some projects in `project-specific-skills/`. They do nothing until they are copied into a project.

## Steps

1. List the skills and whether this project already has them:

   ```sh
   sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-seed-skills.sh" list
   ```

   If it says this is not a kstack workspace, tell the user to run `/kstack:init` first, and stop.
2. Choose the skills:
   - **If the user named some,** use those.
   - **Otherwise,** find out what the project uses from its manifests and source files, such as `package.json`. In a monorepo, check each app. Choose a skill only if you can point to what makes it relevant. A package that is only installed because something else needs it does not count.
3. Copy the chosen skills that are `new`:

   ```sh
   sh "${CLAUDE_SKILL_DIR}/../../scripts/kstack-seed-skills.sh" copy <skill>...
   ```

4. If a chosen skill `differs`, either the project changed its copy or kstack has a newer one. Compare the two folders, tell the user what would change, and ask before running `copy --replace <skill>`.
5. Report which skills were copied and why, and which were left out. If nothing fits, say so and copy nothing.

Do not edit the skills while copying them, and do not commit them without asking. Tell the user to commit and merge them to main: new feature worktrees start from there, so they only get the skills after that.
