# aitools

Harness-agnostic skills for AI chat and coding agents:

- **`general`** (`plugins/general`): general-purpose skills (`brainstorm`, `judge`)
- **`code`** (`plugins/code`): coding-agent skills (`orchestrate`, `handover`, `setup`, `review-lens`, `review-agent-instructions`, `review-repo-confusion`)

## Install

### Claude Desktop / claude.ai

1. Open **Customize → Plugins → Add → Add marketplace**.
2. Enter `bjuergens/aitools` and click **Sync**.
3. Install **`general`** (for chat) and optionally **`code`**.

### Claude Code (plugin marketplace)

```text
/plugin marketplace add bjuergens/aitools
/plugin install code@aitools
/plugin install general@aitools
```

### `npx skills` (Antigravity, opencode, Claude Code, Codex, etc.)

All skills:

```bash
DO_NOT_TRACK=1 npx skills add bjuergens/aitools -a universal
```

Single skill:

```bash
DO_NOT_TRACK=1 npx skills add bjuergens/aitools -a universal -s review-agent-instructions
```

Globally for Claude Code:

```bash
DO_NOT_TRACK=1 npx skills add bjuergens/aitools --skill '*' -g -a claude-code
```

Update with `DO_NOT_TRACK=1 npx skills@latest update`.

### Or ask your agent (e.g. Antigravity)

```text
List the skills in https://github.com/bjuergens/aitools, briefly explain each, and suggest options how to install them into this environment
```
