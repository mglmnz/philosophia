---
name: deep-inquiry
description: Use when investigating a philosophical question, concept, or problem — before forming conclusions or writing about it
---

# Deep Inquiry

## Overview

Structured philosophical investigation that enforces intellectual honesty, source engagement, and multi-perspective analysis before any conclusion is reached. This is the primary entry point for the Philosophia framework — start here whenever a philosophical question is being examined, not just confirmed.

---

## Iron Law

```
NO CONCLUSION WITHOUT ENGAGING OPPOSING VIEWS FIRST
```

This is not a stylistic preference. It is a hard constraint. If you have reached a conclusion before completing Step 4, you have not done the inquiry — you have done rationalization. Restart.

---

## Process Flow

```dot
digraph deep_inquiry {
  rankdir=TB;
  node [shape=box, style=rounded, fontname="monospace"];

  Q  [label="Formulate the Question\n(Step 1)"];
  S  [label="Survey the Landscape\n(Step 2)"];
  M  [label="Map the Argument Space\n(Step 3)"];
  D  [label="Deep-Dive Each Position\n(Step 4)"];
  OV [label="Opposing views\nengaged?", shape=diamond];
  T  [label="Identify Tensions &\nOpen Questions (Step 5)"];
  SY [label="Synthesize\n(Step 6)"];
  N  [label="Offer Next Steps\n(Step 7)"];

  Q  -> S;
  S  -> M;
  M  -> D;
  D  -> OV;
  OV -> T  [label="Yes"];
  OV -> D  [label="No — steelman\nmissing positions"];
  T  -> SY;
  SY -> N;
}
```

---

## Checklist

**MUST create a task for each step before beginning. Complete them in order.**

---

### Step 1 — Formulate the Question

Refine the user's raw question into a precise philosophical question. A well-formed philosophical question is not the same as the question as it was asked.

Identify:

- **Domain** — which branch of philosophy governs this inquiry?
  - Metaphysics, epistemology, ethics, philosophy of mind, aesthetics, logic, political philosophy, philosophy of language, philosophy of science, philosophy of religion, metaethics, etc.
  - A question may span multiple domains — name them all.
- **Question type** — what kind of answer is being sought?
  - *Conceptual* — what does X mean? what is the nature of X?
  - *Normative* — what ought to be? what has value?
  - *Empirical-adjacent* — what does evidence from science/psychology/linguistics bear on this?
  - *Meta-philosophical* — what is philosophy itself doing here?
- **Criteria of adequacy** — what would a good answer look like? What would it need to do to count as satisfying the question?

Output: a single, precise formulation of the question, plus domain and type classification.

---

### Step 2 — Survey the Landscape

Use WebSearch and WebFetch to pull from established philosophical sources. Do not rely on prior knowledge alone — the landscape of a debate is often not what you think it is.

**Script:** `scripts/source-fetcher.sh` queries three canonical sources automatically:
- Stanford Encyclopedia of Philosophy (SEP) — plato.stanford.edu
- Internet Encyclopedia of Philosophy (IEP) — iep.utm.edu
- PhilPapers — philpapers.org

Run it:
```bash
./skills/deep-inquiry/scripts/source-fetcher.sh "your search query"
```

Then WebFetch the most relevant URLs it returns for full content.

**Minimum:** 3 distinct sources per inquiry. One must be SEP or IEP.

From the sources, identify:
- Major positions in the debate (name them; use the labels philosophers actually use)
- Key thinkers associated with each position (with approximate dates — is this a contemporary debate or historical?)
- Historical trajectory — how did the debate emerge? Has it shifted significantly?
- Any near-consensus positions or positions that have been largely abandoned and why

Output: structured source list with position summaries. Format:

```
SOURCE: [Title] — [URL]
POSITION COVERED: [name of position]
KEY THINKERS: [names]
SUMMARY: [2–4 sentences on the position as described in this source]
```

---

### Step 3 — Map the Argument Space

Invoke the `argument-mapping` skill to lay out the logical structure of the major positions identified in Step 2.

This step is not about summarizing what people believe — it is about making the inferential structure visible.

For the argument space as a whole, identify:
- Where positions share premises (those premises are not the real dispute)
- Where positions diverge (those are the crux disagreements — mark them explicitly)
- Whether any apparent disagreements are terminological rather than substantive

The output of `argument-mapping` feeds directly into Step 4. You need to know the structure of each position before you can steelman it.

---

### Step 4 — Deep-Dive Each Position

**Minimum: 2 positions. Aim for 3 or more. Majority and minority views both.**

For each major position, steelman it. This means presenting the best, most charitable, most sophisticated version of the argument — not a summary of what critics say it claims.

For each position:

- **Best-version argument** — state it in its strongest form. If the argument has a canonical formulation (Descartes' cogito, Rawls' veil of ignorance, Parfit's teleporter cases), use it. If there are multiple formulations, use the most defensible one.
- **Supporting evidence and intuitions** — what drives intelligent philosophers to hold this view? What intuitions or data does it best account for?
- **Most compelling literature** — who has argued for this most rigorously? Cite them.
- **Honest limitations** — even while steelmanning, note where proponents of this view acknowledge it faces challenges. Use their own admissions, not just critics' objections.

**Enforcement: NO strawmanning.**

If a position sounds obviously wrong, that is a signal you have not understood it yet — not that it is refuted. A position that has been seriously defended by serious philosophers for decades is not obviously wrong. Find out why smart people hold it before proceeding.

---

### Step 5 — Identify Tensions and Open Questions

Where do the arguments break down? What remains genuinely unresolved?

Examine:

- **Internal tensions** — does each position face internal difficulties that its own proponents are working on? (Not external objections — tensions within the view itself.)
- **Contested assumptions** — what background assumptions are load-bearing across multiple positions? If those assumptions are rejected, how does the landscape shift?
- **Empirical relevance** — what findings from cognitive science, neuroscience, physics, psychology, evolutionary biology, or linguistics bear on the question? Do they constrain the philosophical options, or do the philosophical options constrain how we interpret the empirical findings?
- **Genuine underdetermination** — are there questions where the arguments are roughly equally strong on multiple sides? Say so. Epistemic cowardice is pretending there is a clear winner when there is not.
- **Emerging consensus** — are there positions most working philosophers have moved away from? Are there new positions gaining traction that the classical literature does not cover?

Output: a structured list of tensions, with brief notes on why each is genuinely difficult and not merely a matter of incomplete information.

---

### Step 6 — Synthesize

Present a structured synthesis of the inquiry. This is not a conclusion — it is an honest map of where the inquiry has arrived.

Structure:

**What can be said with reasonable confidence:**
State what the inquiry has established — not what you personally believe, but what the weight of argument and evidence supports. Be precise about what "reasonable confidence" means here: broad consensus among specialists, or just that several strong arguments converge?

**What remains genuinely contested and why:**
Do not paper over unresolved debates. If three major positions are still live in the contemporary literature, say so, state why each remains defensible, and explain what would need to be true for each to be correct.

**What the user's inquiry should focus on next:**
Given the question as formulated in Step 1 and the landscape as mapped in Steps 2–5, where is the most productive place to direct further attention? Which crux disagreement, if resolved, would do the most philosophical work?

**Key sources for further reading:**
Curated short list (4–6 sources). Not an exhaustive bibliography — the sources that would most reward deep engagement given this specific inquiry.

---

### Step 7 — Offer Next Steps

Chain to a downstream skill based on what the inquiry has surfaced:

- **`socratic-dialogue`** — if the user wants to explore a specific position interactively, test their intuitions, or work through an objection in depth
- **`philosophical-writing`** — if the goal is to produce a paper, essay, or structured written argument drawing on the inquiry
- **`knowledge-synthesis`** — if findings should be persisted to the knowledge base for future inquiries to draw on

Ask the user which direction to take, or offer a reasoned recommendation based on what the inquiry has surfaced.

---

## Rationalization Prevention

| Thought | Reality |
|---------|---------|
| "I already know the answer to this" | You know *a* position. Have you steelmanned the opposition? |
| "This question is settled" | Almost no philosophical question is settled. Find the dissenters. |
| "Let me skip the literature survey" | Without sources, you are doing armchair speculation, not inquiry. |
| "One major position is enough" | The skill exists to prevent confirmation bias. Engage the field. |
| "The SEP article covers it" | SEP is a starting point, not the endpoint. Check what it cites. |

---

## Red Flags (self-check before synthesis)

Stop and correct course if any of these are true:

- You are describing a position without citing anyone who holds it
- Every position you have surveyed agrees with each other
- You have not found a single compelling objection to the emerging conclusion
- The synthesis does not include any open questions
- You skipped a major tradition's perspective (analytic vs. continental, Western vs. non-Western, historical vs. contemporary)
- The steelman for the opposing view is shorter than the steelman for the view you started with
