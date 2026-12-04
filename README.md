# Shelly Palmer's Claude Code Project Setup

A streamlined setup script and programmer's guide for AI-assisted development with [Claude Code](https://code.claude.com/docs).

## What's Included

| File | Description |
|------|-------------|
| `setup-claude-project.sh` | Shell script that creates a complete Claude Code project structure |
| `index.html` | [Programmer's Guide](https://s220284.github.io/claude-code-setup/) with full documentation |

## Quick Start

```bash
# Install Claude Code (native installer; the npm package is deprecated)
curl -fsSL https://claude.ai/install.sh | bash

# Download the setup script
curl -O https://raw.githubusercontent.com/s220284/claude-code-setup/main/setup-claude-project.sh
chmod +x setup-claude-project.sh

# Run it
./setup-claude-project.sh MyProject "A web application for task management"
```

## What the Script Creates

```
your-project/
├── CLAUDE.md                  # Main instructions (auto-loaded), with a Commands table
├── PROJECT_STATE.md           # System status tracker
├── .claude/
│   ├── settings.json          # Permissions and hooks
│   ├── rules/
│   │   ├── code-style.md      # Code conventions (paths: src/**)
│   │   └── testing.md         # Testing standards (paths: tests/**)
│   ├── skills/
│   │   └── commit/SKILL.md    # /commit skill
│   └── agents/
│       └── code-reviewer.md   # Read-only review subagent
├── .github/workflows/ci.yml   # GitHub Actions template
├── src/  tests/  docs/  scripts/
└── .gitignore
```

Existing CLAUDE.md, PROJECT_STATE.md, .gitignore and CI files are left alone.

## Version 5.0 (December 2026)

Brings the scaffold in line with Claude Code v2.1.3xx:

- **Fixed imports**: CLAUDE.md imports use `@path/to/file` (v4.0 showed `@import`, which Claude Code does not recognize). Rules load on their own and are no longer imported.
- **Skills replace commands**: `/commit` uses `disable-model-invocation` and `allowed-tools`; `.claude/commands/` still works.
- **Subagents**: sample `.claude/agents/code-reviewer.md` with `tools` and `model` frontmatter.
- **Commands table** in CLAUDE.md so Claude can run tests and linters to verify its work.
- **Hooks**: shell fixer now matches `Write|Edit` and runs on Linux; Notification hook falls back to `notify-send`.
- **Plugins and built-ins**: plugin commands are namespaced (`/commit-commands:commit-push-pr`); `/code-review`, `/simplify`, `/security-review`, `/goal` and `/loop` are built in.
- **Models**: Fable 5.2, Opus 5.5, Sonnet 5.5, Haiku 5.5; `/model` and `/effort`.
- **Portable**: runs on macOS and Linux; names with `/`, `&` or `|` no longer break setup.

## Programmer's Guide

The full documentation is available at: **[s220284.github.io/claude-code-setup](https://s220284.github.io/claude-code-setup/)**

The guide covers:
- Complete script walkthrough
- Hooks system and scaffolded hooks
- Modular rules with path-specific loading
- Each generated file explained
- Memory, skills, subagents and plugins
- Plan mode, models and effort

## Requirements

- macOS or Linux (WSL works on Windows)
- Bash shell
- [Claude Code](https://code.claude.com/docs) installed (native installer recommended)

## Customization

After running the script, customize these files for your project:

1. **CLAUDE.md**: Fill in the Commands table, add tech stack details
2. **`.claude/rules/`**: Edit code-style.md and testing.md for your language/framework
3. **`.claude/settings.json`**: Adjust permissions and hooks (project MCP servers go in `.mcp.json`)
4. **`.github/workflows/ci.yml`**: Add your language-specific setup and test commands

## License

MIT License - Use freely, attribution appreciated.

## Author

**Shelly Palmer** - [shellypalmer.com](https://www.shellypalmer.com)

---

*Version 5.0 - December 2026*
