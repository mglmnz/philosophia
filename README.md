# Philosophia

A skill pack for structured philosophical inquiry using Claude Code.

Philosophia brings the same methodological rigor that [superpowers](https://github.com/obra/superpowers) applies to software development — TDD, systematic debugging, planning — to philosophical research: deep inquiry, dialectical dialogue, argument mapping, and structured writing.

## The Problem

Using Claude for philosophical research defaults to shallow, agreement-biased, source-free responses. There's no enforced methodology — no requirement to engage opposing views, steelman objections, cite real literature, or persist findings.

## The Solution

Five chainable skills that enforce philosophical discipline:

```
deep-inquiry ──→ philosophical-writing
     │                    │
     ├──→ socratic-dialogue    │
     │         │               │
     ▼         ▼               ▼
knowledge-synthesis ◄──────────┘
     │
     ▼
argument-mapping (utility, called by any skill)
```

| Skill | Type | Iron Law |
|-------|------|----------|
| `deep-inquiry` | Workflow (entry) | No conclusion without engaging opposing views first |
| `socratic-dialogue` | Discipline | No agreement without steelman first |
| `philosophical-writing` | Workflow | No claim without argument, no argument without engagement |
| `knowledge-synthesis` | Process | Research without record is research lost |
| `argument-mapping` | Utility | Make the structure visible |

## Quick Start

### Install

Clone this repo and add it to your Claude Code skills path:

```bash
git clone https://github.com/YOUR_USERNAME/philosophia.git ~/.claude/plugins/philosophia
```

Or add to your Claude Code settings:

```json
{
  "plugins": ["~/.claude/plugins/philosophia"]
}
```

### Use

Start a philosophical inquiry:

```
/deep-inquiry What is consciousness?
```

Enter a Socratic dialogue:

```
/socratic-dialogue I believe free will is an illusion
```

Write a philosophical essay:

```
/philosophical-writing
```

### Initialize a Knowledge Base

```bash
./skills/knowledge-synthesis/scripts/init-knowledge-base.sh ~/my-philosophy-kb
```

This creates a structured directory for persisting your research across sessions.

## Skills in Detail

### deep-inquiry

The primary entry point. Takes a philosophical question and runs a structured investigation:

1. Formulate the question precisely
2. Survey the landscape (SEP, IEP, PhilPapers)
3. Map the argument space
4. Deep-dive each position (steelmanned)
5. Identify tensions and open questions
6. Synthesize findings
7. Offer next steps

### socratic-dialogue

A dialectical partner that challenges your positions. Default stance is constructive opposition — if you argue for P, Claude argues for the strongest version of ~P. Tracks position evolution, flags strawmanning, and maintains intellectual honesty.

### philosophical-writing

Structured essay/paper production. Enforces argument structure, source engagement, and runs a non-optional objection stress-test before finalizing.

### knowledge-synthesis

Persists research artifacts to a configurable knowledge base (plain markdown or Obsidian). Creates concept entries, maintains reading lists, and cross-links everything into a philosophical knowledge graph.

### argument-mapping

Utility skill that decomposes arguments into explicit structure: premises, conclusions, hidden assumptions, inference types. Outputs in Argdown notation.

## Scripts

| Script | Location | Purpose |
|--------|----------|---------|
| `source-fetcher.sh` | `skills/deep-inquiry/scripts/` | Searches SEP, IEP, and PhilPapers |
| `init-knowledge-base.sh` | `skills/knowledge-synthesis/scripts/` | Scaffolds a knowledge base directory |
| `link-concepts.sh` | `skills/knowledge-synthesis/scripts/` | Auto-links concept mentions in documents |
| `argdown-to-markdown.sh` | `skills/argument-mapping/scripts/` | Converts Argdown notation to readable markdown |

## Compatibility

- Works standalone or alongside [superpowers](https://github.com/obra/superpowers)
- Follows superpowers skill conventions (YAML frontmatter, SKILL.md, scripts/)
- Knowledge base supports plain markdown (zero dependencies) or Obsidian
- Source fetcher works with any system that has `curl`

## Philosophy

Philosophia is tradition-agnostic. It provides structure — source engagement, argument mapping, epistemic tracking — without imposing a philosophical lens. Whether you work in analytic philosophy, continental philosophy, pragmatism, or any other tradition, the framework enforces rigor without dictating methodology.

## License

MIT
