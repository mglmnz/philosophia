---
name: philosophical-writing
description: Use when producing a philosophical essay, paper, or analysis — when the user wants to write about a philosophical topic with proper argument structure and source engagement
---

# Philosophical Writing

Structured essay/paper production that enforces argumentative rigor, source engagement, and self-adversarial review.

## Iron Law

```
NO CLAIM WITHOUT ARGUMENT, NO ARGUMENT WITHOUT ENGAGEMENT
```

Every substantive claim must be supported by argument. Every argument must engage with at least one serious objection or alternative view.

## Process Flow

```dot
digraph philosophical_writing {
  rankdir=LR;
  node [shape=box, style=rounded];

  thesis    [label="Define thesis"];
  map       [label="Map argument structure\n(invoke argument-mapping)"];
  sources   [label="Gather sources"];
  draft     [label="Draft by section"];
  approve   [label="User approval?", shape=diamond];
  stress    [label="Objection stress-test"];
  revise    [label="Revise", shape=diamond];
  style     [label="Style check"];
  output    [label="Output"];
  persist   [label="knowledge-synthesis"];

  thesis -> map -> sources -> draft -> approve;
  approve -> stress [label="yes"];
  approve -> draft  [label="no"];
  stress  -> revise;
  revise  -> style  [label="passed"];
  revise  -> draft  [label="failed"];
  style   -> output -> persist;
}
```

## Checklist

Steps must be completed in order. Create a task for each.

### 1. Define the Thesis

What is the central claim? Is it descriptive, normative, or conceptual? What would convince a skeptical but fair-minded reader?

If the user does not yet have a thesis, chain back to `deep-inquiry` or `socratic-dialogue` before proceeding.

### 2. Map the Argument Structure

Invoke `argument-mapping`:

- Premises → intermediate conclusions → thesis
- Identify most controversial premises (these need the most defense)
- Identify weakest inferences (these need the most support)

### 3. Gather Sources

WebSearch for relevant literature. Enforce:

- Every major claim references at least one existing philosopher's treatment
- No floating claims — every claim must be situated in existing discourse
- Sources are for engagement, not appeal to authority

### 4. Draft by Section

Present each section for user approval before moving on:

- **Introduction**: Question, stakes, thesis preview, roadmap
- **Background/Context**: Historical or conceptual setup
- **Argument sections**: One per major premise or line of reasoning
- **Objections and replies**: Strongest objections, steelmanned, then addressed
- **Conclusion**: What was established, what remains open, implications

### 5. Objection Stress-Test

Non-optional self-adversarial pass. Ask:

- Can I construct a devastating objection the paper does not address?
- Is there a major position in the literature I have not engaged with?
- Would a specialist find any section superficial?

If yes to any: revise before proceeding.

### 6. Style Enforcement

Philosophical writing standards:

- Precision over eloquence
- Define key terms explicitly on first use
- Signal argumentative structure ("I will argue that...", "One might object that...", "In reply...")
- No rhetorical questions as arguments
- No appeal to authority as proof
- Distinguish between "X argued that" (attribution) and "it is the case that" (assertion)

### 7. Output

Produce the final document in markdown. Chain to `knowledge-synthesis` to persist.

## Rationalization Prevention

| Thought | Reality |
|---------|---------|
| "The objections section can be brief" | It's the most important section. Weak objection handling = weak paper. |
| "This source is close enough" | Misrepresenting a source is worse than no source. Verify the claim. |
| "The argument is obvious" | If it were obvious, you wouldn't need to write it. Make it explicit. |
| "This draft is good enough" | Did the stress-test pass? If not, it's not done. |

## Red Flags

- A section has claims without supporting argument
- An argument has no engagement with objections
- Sources are cited only for agreement, never for engagement with disagreement
- The stress-test was skipped or treated as a formality
- Key terms are used without definition
