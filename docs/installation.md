# Installation

## Requirements

- [Claude Code](https://claude.ai/code) CLI or desktop app
- `curl` (for source fetching)
- `python3` (for concept linking script)
- `bash` (for all scripts)

## Install as a Claude Code Plugin

Clone the repository:

```bash
git clone https://github.com/YOUR_USERNAME/philosophia.git ~/.claude/plugins/philosophia
```

Claude Code will automatically discover skills in the `skills/` directory.

## Install Alongside Superpowers

If you already use [superpowers](https://github.com/obra/superpowers), Philosophia works alongside it without conflicts. Both follow the same skill conventions.

```bash
# Superpowers in its usual location
ls ~/.claude/plugins/superpowers/skills/

# Philosophia alongside it
ls ~/.claude/plugins/philosophia/skills/
```

## Make Scripts Executable

```bash
chmod +x ~/.claude/plugins/philosophia/skills/*/scripts/*.sh
```

## Verify Installation

After installing, ask Claude Code to list available skills. You should see:

- `deep-inquiry`
- `socratic-dialogue`
- `philosophical-writing`
- `knowledge-synthesis`
- `argument-mapping`

## Optional: Initialize a Knowledge Base

If you plan to persist research across sessions:

```bash
~/.claude/plugins/philosophia/skills/knowledge-synthesis/scripts/init-knowledge-base.sh ~/my-philosophy-kb
```

See [configuration.md](configuration.md) for knowledge base options.
