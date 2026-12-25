# aitools

This repo collects my AI tools: skills and guides for Claude Desktop, Claude Code, opencode, Antigravity and Codex. It's public, and people install skills via the Claude plugin marketplace or `npx skills add bjuergens/aitools` (see README.md).

## Layout

- `.claude-plugin/marketplace.json`: plugin marketplace exposing `general` and `code`. Omit `version` in manifests so git installs track commits automatically.
- `plugins/<bundle>/skills/<name>/SKILL.md`: one skill per folder under `plugins/general` (general/chat) or `plugins/code` (coding agents), each bundle with its own `.claude-plugin/plugin.json`. `plugins/extras/<name>/` holds single-skill plugins, installed one at a time (e.g. Claude-only skills). Helper scripts live under `scripts/` and reference docs under `references/` inside the skill folder.
- `notes/<bundle>/skills/<name>.md`: optional maintainer notes mirroring `plugins/<bundle>/skills/<name>/SKILL.md` (not named `SKILL.md`, so skill installers ignore them).
- `guides/<YYYY-MM-DD>_<subject>[.wip].guide.md`: written for humans, not for agents (kebab-case subject).
- `REVIEW.md`: read when reviewing, and only then. Do not read when implementing, as it will pollute implementers' context.

## Writing skills

- Write in English. Keep it short and plain: agents follow short files better.
- Prefer descriptive output when reporting up (observations, evidence, signals) and prescriptive instructions when directing subagents — keep upward suggestions optional unless explicitly asked for.
- Skills should work in every harness. Don't depend on tools or features that only one of them has; optional harness-specific extras (e.g. `argument-hint`) are fine as long as the skill still works well without them.
  - Exception: skills prefixed `antrop-` may use Claude-only features (e.g. claude.ai Artifacts).
- We don't aim to support legacy harnesses; target compatibility with current harness versions.
- Helper scripts target modern Linux (e.g. Ubuntu 26.04 LTS, CachyOS, AlmaLinux 10); macOS/Windows support isn't a goal.

## Skill notes

- Read the matching file under `notes/` (if it exists) before editing or reviewing a skill.
- Keep notes lean (rationale for non-obvious phrasing, cross-skill consistency). Reference whole skills, not specific lines or sections.
- Review notes like code comments: flag stale, redundant, or bloated notes.

## Validation

There are no tests or linters. After a change, re-read the skill and check that the frontmatter, the steps, any references to other skills, any matching note under `notes/`, and the plugin manifests still agree.

## Working style

- A question is not a call to action: research and answer instead of editing until I ask.

## AI markers

Start every comment and doc text you write with 🪄 (e.g. `<!-- 🪄 ... -->`, `# 🪄 ...`). Use 🪄💣 for a suspected bug, 🪄♻️ for a suggested refactoring, 🪄💀 for suspected dead code. Skill files themselves (`SKILL.md`) are exempt.

## Git

In antigravity and claude code local: Don't use git (no commits, pushes, history, or diffs) unless I ask — leave edits uncommitted in the checkout for review, and commit only when I say so. If a task needs git, ask me to confirm first.

In claude code cloud: always work on claude/* branch. commit/push as harness suggests. 
