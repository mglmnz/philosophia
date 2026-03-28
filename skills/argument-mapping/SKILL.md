---
name: argument-mapping
description: Use when analyzing the logical structure of a philosophical argument — extracting premises, conclusions, hidden assumptions, and evaluating validity
---

# Argument Mapping

## Core Principle

```
MAKE THE STRUCTURE VISIBLE
```

Arguments in natural language hide their structure. Connective tissue gets buried in prose. Implicit premises do real work without being named. This skill surfaces what is actually being claimed, what is being assumed, and whether the inference holds.

---

## What This Skill Does When Invoked

### Step 1 — Extract

Decompose the argument from natural language into its structural components:

- **Explicit premises** — what the argument directly asserts
- **Hidden/implicit premises** — unstated assumptions doing argumentative work (mark these clearly)
- **Intermediate conclusions** — sub-conclusions that serve as premises for further inferences
- **Final conclusion** — what the argument ultimately establishes
- **Inference type** — classify each inference move:
  - *Deductive* — conclusion follows necessarily from premises
  - *Inductive* — premises support conclusion with probability
  - *Abductive* — inference to the best explanation
  - *Analogical* — conclusion drawn by structural similarity to another case

### Step 2 — Evaluate

For each **premise**, ask:

- Contested or uncontested? (Would the argument's target accept it?)
- Empirical or conceptual? (A matter of fact, or a matter of meaning/logical relation?)
- What would it take to deny this premise? (What commits you to accepting it?)

For each **inference**, ask:

- Valid (deductive) / strong or weak (inductive)?
- Is the inference form identifiable? Common forms:
  - Modus ponens: P1 → P2; P1; therefore P2
  - Modus tollens: P1 → P2; ¬P2; therefore ¬P1
  - Disjunctive syllogism: P1 ∨ P2; ¬P1; therefore P2
  - Inference to best explanation: H best explains E; therefore H is likely true
  - Analogical: A and B share properties F, G; A has H; therefore B likely has H
- Any informal fallacies present? (equivocation, begging the question, false dichotomy, etc.)

### Step 3 — Output in Argdown Notation

Render the mapped argument in Argdown. This is the canonical output format for this skill.

**Example — Frank Jackson's Knowledge Argument:**

```argdown
[Consciousness is non-physical]
  <Knowledge Argument>
    (1) Mary knows all physical facts about color vision
    (2) Upon seeing red for the first time, Mary learns something new
    (3) What she learns is not a physical fact
      +> [implicit] Learning = gaining new propositional knowledge
    ----
    (4) There are non-physical facts about consciousness
      - <Ability Hypothesis>: Mary gains a new ability (knowing-how), not new propositional knowledge
      - <Acquaintance Hypothesis>: Mary gains acquaintance knowledge, which is compatible with physicalism
      - <New Knowledge, Old Fact>: Mary gains new knowledge that represents the same physical fact under a different mode of presentation
```

### Step 4 — Compare (when multiple arguments are present)

When mapping two or more arguments on the same question:

- **Shared premises** — where do the arguments agree? This narrows the real dispute.
- **Genuine disagreements** — which premises or inferences actually conflict?
- **Terminological confusion** — are apparent disagreements really disputes about word meanings?
- **Weight distribution** — which premise, if denied, collapses the argument? That is where the debate lives.

---

## Argdown Quick Reference

Argdown is a lightweight notation for argument structure. Key syntax:

| Syntax | Meaning |
|--------|---------|
| `[Claim]` | A statement or thesis |
| `<Argument Name>` | A named argument |
| `(1) ... (2) ...` | Numbered premises |
| `----` | Inference line (premises above, conclusion below) |
| `+>` | Support / entailment relation |
| `->` | Attack / undermining relation |
| `-` | Objection to the argument or premise above |
| `[implicit]` | Hidden / assumed premise (mark these explicitly) |
| Indentation | Nesting shows logical dependency |

A full argument block looks like:

```argdown
[Final Conclusion]
  <Argument Label>
    (1) Premise one
    (2) Premise two
      +> [implicit] Hidden assumption being used here
    ----
    (3) Intermediate conclusion
    (4) Further premise
    ----
    [Final Conclusion]
      - <Objection Name>: Statement of the objection
```

---

## Common Mistakes

- **Treating all premises as equally important.** Some premises are load-bearing; others are scene-setting. Identify which ones, if denied, collapse the argument.
- **Missing implicit premises.** The most philosophically interesting work often happens in what the argument assumes but does not say. These must be surfaced and flagged.
- **Confusing validity with soundness.** A valid argument has a conclusion that follows necessarily from its premises. A sound argument is valid *and* has true premises. These come apart — and the distinction matters.
- **Failing to distinguish genuine disagreements from terminological confusion.** Two philosophers may appear to disagree about consciousness, free will, or justice while actually disagreeing about what those words mean. Resolve the terminological question first.
- **Flattening inference types.** A deductive argument and an inductive argument have different standards of success. Do not evaluate an abductive inference by deductive standards.

---

## Usage Note

This is NOT a standalone workflow. It has no entry point and no checklist. Other skills invoke it inline when they need argument structure made explicit. Output is returned to the calling skill for further use.
