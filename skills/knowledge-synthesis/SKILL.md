---
name: knowledge-synthesis
description: Use when persisting philosophical research artifacts — inquiry notes, dialogue logs, papers, concept entries, reading lists — to a configurable knowledge base
---

# knowledge-synthesis

## Core Principle

```
RESEARCH WITHOUT RECORD IS RESEARCH LOST
```

Every philosophical session — a deep inquiry, a Socratic dialogue, a piece of writing — produces artifacts worth keeping. This skill is the terminal step that persists those artifacts to a structured knowledge base and wires them together into a growing philosophical graph.

Other skills chain into this one. It does not produce new philosophical content; it records what was produced.

---

## Knowledge Base Configuration

On first invocation, check whether `.philosophia/config.json` exists at the project root. If it does not, run `scripts/init-knowledge-base.sh` and then ask the user:

1. Where should the knowledge base live? (default: `./philosophia-kb`)
2. Which format: `markdown` or `obsidian`?

Save their answers to `.philosophia/config.json`:

```json
{
  "kb_path": "./philosophia-kb",
  "format": "markdown",
  "linking": "relative",
  "auto_concept_linking": true
}
```

**Supported formats:**

- **markdown** (default) — Plain markdown with relative links. Zero dependencies. Works with any editor, any static site generator, any version control system.
- **obsidian** — Markdown with wikilinks (`[[concept]]`), YAML frontmatter, and tags. Optimized for use with Obsidian or any PKM that understands wikilink syntax.

Once configured, do not ask again. Re-read `config.json` on every subsequent invocation.

---

## Artifact Types

| Artifact | Directory | Format | Typically created by |
|---|---|---|---|
| Inquiry notes | `inquiries/` | Structured markdown: question, positions, sources, synthesis, open questions | `deep-inquiry` |
| Dialogue logs | `dialogues/` | Position evolution timeline, concessions, tensions, insights | `socratic-dialogue` |
| Papers / essays | `papers/` | Full markdown with argument structure and sources | `philosophical-writing` |
| Concept entries | `concepts/` | Definition, related concepts, key thinkers, debates | Any skill |
| Reading list | `reading-list.md` | Source, status, notes, relevance | Any skill |
| Argument maps | `argument-maps/` | Argdown notation or rendered markdown | `argument-mapping` |

---

## Directory Structure

```
{kb_path}/
  .philosophia/
    config.json
  inquiries/
    YYYY-MM-DD-question-slug.md
  dialogues/
    YYYY-MM-DD-topic-slug.md
  papers/
    YYYY-MM-DD-title-slug.md
  concepts/
    consciousness.md
    qualia.md
    personal-identity.md
  reading-list.md
  argument-maps/
    topic-slug.argdown
```

**Naming convention:** all dated files use `YYYY-MM-DD-slug.md` where the slug is a kebab-case summary of the topic (e.g. `2025-11-14-hard-problem-of-consciousness.md`). Concept entries are not dated — they are living documents that get updated over time.

---

## Cross-linking

As the knowledge base grows, artifacts should link to concept entries and to each other. This creates a navigable philosophical graph rather than a pile of disconnected notes.

**Markdown format** uses relative links:

```markdown
The [hard problem of consciousness](../concepts/hard-problem-of-consciousness.md)
resists [physicalist](../concepts/physicalism.md) reduction.
```

**Obsidian format** uses wikilinks:

```markdown
The [[hard problem of consciousness]] resists [[physicalism|physicalist]] reduction.
```

After writing artifacts, run `scripts/link-concepts.sh` on each new file to automatically insert links to known concept entries. The script is non-destructive — it writes to stdout and skips already-linked mentions.

---

## Concept Entry Template

Every concept entry follows this structure:

```markdown
---
title: [Concept Name]
domain: [metaphysics|epistemology|ethics|mind|aesthetics|logic|political|language]
related: [list of related concept filenames without extension]
thinkers: [key philosophers associated with this concept]
created: YYYY-MM-DD
updated: YYYY-MM-DD
---

## Definition

[Precise definition, carefully distinguishing this concept from related concepts
that are easy to conflate. Aim for a definition that a careful reader would
endorse even if they disagree with particular positions on it.]

## Key Debates

[The major controversies in which this concept figures. Frame these as open
questions or as named disputes between positions, not as settled matters.]

## Positions

[Named positions and the philosophers who hold them. E.g.: "Eliminativism
(Churchland) holds that...", "Property dualism (Chalmers) holds that..."]

## Sources

[Key texts and articles. Use full citations where possible:
Author, Title, Year, Publisher/Journal.]

## Notes

[Personal observations, connections to other concepts or inquiries, open
questions that have emerged from engagement with this concept.]
```

---

## Checklist

Work through these steps in order. Do not skip steps.

1. **Check configuration** — Does `.philosophia/config.json` exist? If not, run `scripts/init-knowledge-base.sh` and walk the user through configuration before proceeding.

2. **Identify artifacts** — Survey what was produced in the current session. List each artifact by type before writing any of them. Confirm with the user if anything is ambiguous.

3. **Write artifacts** — Save each artifact to the appropriate directory with proper `YYYY-MM-DD-slug.md` naming. Use the artifact type's format (see table above).

4. **Extract concepts** — Read each artifact and identify the key philosophical concepts it engages with. For each concept:
   - If a concept entry already exists, update it with new information from this session (new positions found, new sources, new connections). Update the `updated` date in frontmatter.
   - If no entry exists, create one using the concept entry template.

5. **Cross-link** — Run `scripts/link-concepts.sh` on each newly written artifact file. Review the output and write the linked version to disk.

6. **Update reading list** — Add any new sources encountered during the session to `reading-list.md`. Avoid duplicates — scan the existing list first.

7. **Report** — Tell the user exactly what was persisted: file paths for each artifact, which concept entries were created vs. updated, which sources were added to the reading list.

---

## Common Mistakes

- **Forgetting to update existing concept entries.** When new information about a concept surfaces in a session, it belongs in the concept entry, not only in the session artifact. The concept entry is the authoritative record.

- **Creating duplicate concept entries under different names.** Before creating a new concept entry, scan the concepts directory for near-synonyms. "Phenomenal consciousness" and "qualia" may warrant separate entries, but check first.

- **Not updating the reading list.** Every source cited in an artifact should appear in `reading-list.md`. This is how the reading list stays complete.

- **Writing artifacts without date-slug naming.** Undated files make the chronology of inquiry opaque. Always include the date, even for concept entries that will be updated later (the `created` date goes in frontmatter).

- **Linking before writing.** Run the linker after artifacts are written, not before. The linker operates on the finished artifact text.

- **Running link-concepts.sh in-place without review.** The script writes to stdout intentionally. Review the diff before committing the linked version to disk.
