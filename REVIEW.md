# Review

The review produces a report. Act on findings only when explicitly asked to.

When reviewing changes to skills or instructions:

- For an updated skill, flag:
  - any change in behaviour
  - any change in scope
  - whether it became more specific or more general
  - whether it became leaner or longer
- For each change, give a verdict: better, neutral or worse, with a one-line reason.
- Flag added content that doesn't earn its place.
- Check that the skill works in Claude Code, opencode and Antigravity.
- Check that references to other skills or files still exist.

AI markers (🪄, 🪄💣 bug, 🪄♻️ refactor, 🪄💀 dead code):

- Treat 🪄 text as unverified
- Flag AI-written comments or docs that lack the marker.
- Flag 🪄 text that is stale, redundant or bloated
- For 🪄💣/♻️/💀 markers, summarize them for user
