# aitools

This repo collects my AI tools: skills, agent definitions and scripts for Claude Code, opencode and Antigravity. It's public, and people install the skills with `npx skills add bjuergens/aitools` (see README.md).

## Layout

- `skills/<name>/SKILL.md`: one skill per folder.
- `agents/`, `scripts/`: other shared material.
- `guides/<YYYY-MM-DD>_<subject>[.wip].guide.md`: written for humans, not for agents (kebab-case subject).
- `REVIEW.md`: read when reviewing, and only then. Do not read when implementing, as it will pollute implementers' context.

## Writing skills

- Write in English. Keep it short and plain: agents follow short files better.
- Skills must work in every harness. Don't depend on tools or features that only one of them has.

## Validation

There are no tests or linters. After a change, re-read the skill and check that the frontmatter, the steps and any references to other skills still agree.

## Git

Don't use git (no commits, no history, no diffs) unless I ask. If a task needs git, ask me to confirm first.
