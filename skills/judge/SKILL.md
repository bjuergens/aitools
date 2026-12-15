---
name: judge
description: 'Use when invoked directly ("/judge"), or when the user asks to judge or evaluate a finished result, decision, research, or change ("judge the result of X"). Spawns fresh Advocate, Critic, and Judge subagents against raw artifacts and returns a verdict and report. Reports only; edits no repo files.'
argument-hint: <what to judge, optional if clear from context>
---

# judge

Evaluate finished work using three fresh read-only subagents (Advocate, Critic, Judge). Report the verdict; don't edit repo files.

## 1. Inputs

Collect the original user request (quote the relevant user messages verbatim — don't paraphrase) and the raw artifacts to judge (file paths, diffs, outputs, raw sources, or the finished chat result verbatim if not in a file). If the target isn't clear from context, ask one short question first.

Pass everything by path or verbatim — never your own summary, defense, or opinion (your session context may be anchored). If this session is the Author and the harness exposes or can export its session log to a temp file outside the repo as a grepable file, attach its path read-only by default (unless the user opts out); otherwise proceed without it.

## 2. Advocate & Critic

Run two fresh read-only subagents in parallel with the original request, raw artifacts, and session log path (if available):

- **Advocate**: surface the strongest verifiable evidence *for* the result and its tradeoffs.
- **Critic**: challenge the result — look for flaws, blind spots, process flaws (biased queries, dead ends, skipped checks), forced workarounds, or intent/scope mismatch.

Tell both: gather evidence to help the Judge decide, not to win a debate. Cite exact artifacts (`file:line`, diff hunks, outputs, URLs, log lines), grep the session log as needed without reading it in full (to avoid context pollution), don't speculate about unstated intent, note weak spots in your own case and what wasn't checked, and give no verdict.

## 3. Judge

Run a third fresh read-only subagent with the original request, raw artifacts, session log path (if available), and the verbatim outputs of Advocate and Critic. Never judge in the main session.

Judge checks claims directly against the raw artifacts and cited log lines (don't read the full log), discounts unsupported rhetoric, and returns:

```
## Verdict
`proceed` (good to go) / `revise` (fixable gaps) / `escalate` (needs a human decision or missing info) — <1–2 lines why>
## Key evidence
- For: …
- Against: …
## Challenged & dismissed
- <claim> — <why rejected>
## Not verified
- <gaps or checks still needed>
```

## 4. Report

First state what inputs Advocate, Critic, and Judge worked with (artifacts and session log path — or note if no session log was available). Then return the Judge's output directly without rewriting or defending against it. Don't apply changes unless asked.
