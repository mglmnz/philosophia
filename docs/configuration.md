# Configuration

## Knowledge Base

The `knowledge-synthesis` skill persists research artifacts to a structured directory. Configuration is stored in `.philosophia/config.json`.

### First-Time Setup

Run the init script:

```bash
./skills/knowledge-synthesis/scripts/init-knowledge-base.sh [path]
```

Default path: `./philosophia-kb`

This creates:

```
philosophia-kb/
  .philosophia/
    config.json
  inquiries/
  dialogues/
  papers/
  concepts/
  argument-maps/
  reading-list.md
```

### Config Options

Edit `.philosophia/config.json`:

```json
{
  "kb_path": "./philosophia-kb",
  "format": "markdown",
  "linking": "relative",
  "auto_concept_linking": true
}
```

| Option | Values | Description |
|--------|--------|-------------|
| `kb_path` | any path | Where the knowledge base lives |
| `format` | `markdown`, `obsidian` | Link format and frontmatter style |
| `linking` | `relative` | How cross-references are built |
| `auto_concept_linking` | `true`, `false` | Auto-run `link-concepts.sh` after writing artifacts |

### Markdown Format (default)

Plain markdown with relative links. Works with any editor, any static site generator, any version control system.

```markdown
The [hard problem of consciousness](../concepts/hard-problem-of-consciousness.md)
resists [physicalist](../concepts/physicalism.md) reduction.
```

### Obsidian Format

Markdown with wikilinks and YAML frontmatter. Optimized for Obsidian or any PKM that understands wikilink syntax.

```markdown
The [[hard problem of consciousness]] resists [[physicalism|physicalist]] reduction.
```

To use with Obsidian, set `kb_path` to a directory inside your Obsidian vault.

## Source Fetcher

The `source-fetcher.sh` script queries three philosophical databases:

- **Stanford Encyclopedia of Philosophy** (SEP) — plato.stanford.edu
- **Internet Encyclopedia of Philosophy** (IEP) — iep.utm.edu
- **PhilPapers** — philpapers.org

No API keys required. The script uses public search endpoints.

### Customizing Timeouts

Default: 15 seconds per source, 2 retries. Edit `CURL_OPTS` in the script to adjust:

```bash
CURL_OPTS=(
  --silent
  --max-time 15
  --retry 2
  --retry-delay 1
  --user-agent "Mozilla/5.0 (compatible; PhilosophiaBot/1.0; research tool)"
  --location
  --compressed
)
```

## Argdown

The `argument-mapping` skill outputs in [Argdown](https://argdown.org/) notation. This is plain text that's readable without any tooling.

For visual argument maps, optionally install:

- [Argdown VS Code extension](https://marketplace.visualstudio.com/items?itemName=christianvoigt.argdown-vscode)
- [Argdown Obsidian plugin](https://github.com/amdecker/obsidian-argdown-plugin)

Without these, use the included converter:

```bash
./skills/argument-mapping/scripts/argdown-to-markdown.sh argument-map.argdown
```
