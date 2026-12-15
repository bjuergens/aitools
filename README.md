# aitools

Harness-agnostic tool for coding with AI agents.

## Install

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

Update with `DO_NOT_TRACK=1 npx skills update`.
