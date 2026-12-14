# Contra + Judge

Agents are notoriously bad at making decisions, and judging anything. Let's see if we can't make them a little better at it.

## Problem

Once an agent forms a stance, it anchors on it and rarely self-corrects. It treats its own guesses like facts, tells you what fits the context, and even rigs its own research to confirm its hunch — Dan Shapiro's [search smuggling](https://www.danshapiro.com/blog/2026/12/search-smuggling/) experiment found >50% of runs biased their own queries, and turning up thinking made it worse (32% → 79%). Having the main session "judge objectively" has the same flaw: its context is already polluted.

## Proposed Idea

Split decisions across three separate contexts, passing raw artifacts (queries, diffs, raw sources) instead of summaries:

1. **Producer** — does the work and logs its method (queries, sources checked, assumptions).
2. **Contra** — explicitly adversarial: challenges the producer's work.
3. **Judge** — weighs both sides against the raw artifacts and delivers a verdict.

## Optional improvements

- **Different models:** run Contra or Judge on another model family to reduce shared bias.
- **Human debate & court patterns:** borrow mechanisms from formal judging and debating, such as rebuttal rounds and court-style procedures.
- **Specific Contra goals:**
  - *Method & findings:* hunt blind spots/smuggled queries, or try to disprove findings.
  - *Workarounds:* check whether the producer forced a weird workaround around a blocker instead of escalating it.
  - *Intent & scope fit:* pass the original request to check for misunderstood requirements or scope creep.
- **Split Judge outputs:**
  - *Report* for the human (including a brief *challenged & dismissed* list).
  - *Judgement* for the workflow: `proceed` / `revise` / `escalate`.

## Related reading

- [Search Smuggling: How Your AI Rigs Its Research to Prove Its Point](https://www.danshapiro.com/blog/2026/12/search-smuggling/) ([HN discussion](https://news.ycombinator.com/item?id=50863065)) — agents smuggle guesses into search queries; citation checks miss it.
- [Large Language Models Cannot Self-Correct Reasoning Yet](https://arxiv.org/abs/2310.01798) — intrinsic self-critique (and LLM debate) without external signal often makes answers worse.
- [Towards Understanding Sycophancy in Language Models](https://arxiv.org/abs/2310.13548) — RLHF models tend to agree with a user's stated view or pushback over truthfulness.
- [AI Safety via Debate](https://arxiv.org/abs/1805.00899) — symmetric adversarial debate before a human judge.
