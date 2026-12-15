# Advocate, Critic & Judge

Agents are notoriously bad at making decisions, and judging anything. Let's see if we can't make them a little better at it.

## Problem

Once an agent forms a stance, it anchors on it and rarely self-corrects. It treats its own guesses like facts, tells you what fits the context, and even rigs its own research to confirm its hunch — Dan Shapiro's [search smuggling](https://www.danshapiro.com/blog/2026/12/search-smuggling/) experiment found >50% of runs biased their own queries, and turning up thinking made it worse (32% → 79%). Having the main session "judge objectively" has the same flaw: its context is already polluted.

## Proposed Idea

Let the Author do its regular work untouched, then split the decision across three separate contexts, passing raw artifacts (diffs, outputs, raw sources) instead of summaries:

1. **Advocate** — surfaces the strongest evidence *for* the Author's work and tradeoffs.
2. **Critic** — challenges the work: looks for flaws, blind spots, and overlooked risks.
3. **Judge** — checks both sides' claims against the raw artifacts and delivers a verdict.

Frame Advocate and Critic as evidence-gathering for the Judge (cite exact artifacts, note weaknesses), not a zero-sum contest to win.

## Optional improvements

- **Author session data:** pass the Author's session logs/transcript to Advocate and/or Critic (read-only), or fork from the Author's session so they can see the method, queries, and dead ends. Forking Critic risks inheriting anchoring.
- **Different models:** run Critic or Judge on another model family to reduce shared bias (keep the strongest model on Judge).
- **Human debate & court patterns:** borrow mechanisms from formal judging and debating, such as rebuttal rounds or court-style procedures.
- **Specific Critic goals:**
  - *Method & findings:* hunt blind spots/smuggled queries, or try to disprove findings.
  - *Workarounds:* check whether the Author forced a weird workaround around a blocker instead of escalating it.
  - *Intent & scope fit:* pass the original request to check for misunderstood requirements or scope creep.
- **Split Judge outputs:**
  - *Report* for the human (including a brief *challenged & dismissed* list).
  - *Judgement* for the workflow: `proceed` / `revise` / `escalate`.

## Related reading

- [Search Smuggling: How Your AI Rigs Its Research to Prove Its Point](https://www.danshapiro.com/blog/2026/12/search-smuggling/) ([HN discussion](https://news.ycombinator.com/item?id=50863065)) — agents smuggle guesses into search queries; citation checks miss it.
- [Large Language Models Cannot Self-Correct Reasoning Yet](https://arxiv.org/abs/2310.01798) — intrinsic self-critique (and LLM debate) without external signal often makes answers worse.
- [Towards Understanding Sycophancy in Language Models](https://arxiv.org/abs/2310.13548) — RLHF models tend to agree with a user's stated view or pushback over truthfulness.
- [AI Safety via Debate](https://arxiv.org/abs/1805.00899) — symmetric adversarial debate before a human judge.
- [Debating with More Persuasive LLMs Leads to More Truthful Answers](https://arxiv.org/abs/2402.06782) — two-sided debate improves with persuasive debaters; one-sided consultancy gets worse.
- [When and Why Does Multi-Agent Debate Fail and Does It Really Underperform?](https://arxiv.org/abs/2510.20963) — competitive debate causes "debate hacking"; non-zero-sum evidence-gathering (`ColMAD`) beats single agents.
- [LLMs Get Lost In Multi-Turn Conversation](https://arxiv.org/abs/2505.06120) — underspecified multi-turn chats drop 39% vs. single-turn and rarely recover from early wrong turns.
- [Monitoring Reasoning Models for Misbehavior and the Risks of Promoting Obfuscation](https://arxiv.org/abs/2503.11926) — monitoring chain-of-thought catches coding reward hacks that output-only checks miss.
- [Multi-Agents: What's Actually Working](https://cognition.com/blog/multi-agents-working) — production patterns with single-threaded writes: clean diff-only review and full-context forks.
