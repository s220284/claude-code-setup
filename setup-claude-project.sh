#!/bin/bash
#
# Claude Code Project Setup Script v5.0
# Creates CLAUDE.md and supporting files for new projects
#
# Usage: ./setup-claude-project.sh [project_name] [project_description]
#
# Example:
#   ./setup-claude-project.sh MyApp "A web application for task management"
#   ./setup-claude-project.sh  # Interactive mode
#
# Version: 5.0.0
# Updated: December 2026
# Changes: correct @path imports (rules are no longer imported), skills replace
#   commands, a sample subagent in .claude/agents/, namespaced plugin commands,
#   built-in /code-review, /simplify, /goal, /loop and /schedule, portable sed
#   (macOS and Linux)
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Claude Code Project Setup v5.0${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Get project name
if [ -n "$1" ]; then
    PROJECT_NAME="$1"
else
    echo -e "${YELLOW}Enter project name:${NC}"
    read -r PROJECT_NAME
fi

if [ -z "$PROJECT_NAME" ]; then
    echo -e "${RED}Error: Project name is required${NC}"
    exit 1
fi

# Get project description
if [ -n "$2" ]; then
    PROJECT_DESC="$2"
else
    echo -e "${YELLOW}Enter project description (one line):${NC}"
    read -r PROJECT_DESC
fi

if [ -z "$PROJECT_DESC" ]; then
    PROJECT_DESC="A Claude Code managed project"
fi

# Get current date
CURRENT_DATE=$(date +"%Y-%m-%d")

# Portable in-place replace (works with BSD sed on macOS and GNU sed on Linux).
# Escapes characters that are special in a sed replacement.
replace_in_file() {
    local file="$1" token="$2" value="$3"
    local escaped
    escaped=$(printf '%s' "$value" | sed -e 's/[\/&|]/\\&/g')
    sed "s|$token|$escaped|g" "$file" > "$file.tmp" && mv "$file.tmp" "$file"
}

# Determine project directory
if [ -d "$PROJECT_NAME" ]; then
    PROJECT_DIR="$PROJECT_NAME"
    echo -e "${YELLOW}Directory '$PROJECT_NAME' exists. Setting up Claude Code files inside it.${NC}"
else
    echo -e "${YELLOW}Create new directory '$PROJECT_NAME'? (y/n):${NC}"
    read -r CREATE_DIR
    if [ "$CREATE_DIR" = "y" ] || [ "$CREATE_DIR" = "Y" ]; then
        mkdir -p "$PROJECT_NAME"
        PROJECT_DIR="$PROJECT_NAME"
        echo -e "${GREEN}Created directory: $PROJECT_NAME${NC}"
    else
        PROJECT_DIR="."
        echo -e "${YELLOW}Setting up in current directory${NC}"
    fi
fi

cd "$PROJECT_DIR"

echo ""
echo -e "${BLUE}Creating Claude Code project files...${NC}"
echo ""

# ============================================================================
# Create CLAUDE.md - Main Session Reference (well under 200 lines)
# ============================================================================
if [ -f CLAUDE.md ]; then
    echo -e "${YELLOW}⊘ CLAUDE.md already exists, skipping (run /init to refresh it)${NC}"
else
cat > CLAUDE.md << 'CLAUDE_EOF'
# CLAUDE.md

**Project:** PROJECT_DESC_PLACEHOLDER

---

## Cloud-First Development

This application runs in cloud environments (AWS/GCP/Azure).

**Never hardcode local paths:**
```
# WRONG
path = "/Users/username/projects/myapp"

# CORRECT
path = env_var("APP_ROOT", "/app")  # Use your language's equivalent
```

**Before writing code, verify:**
1. Paths work in containers (use relative paths or env vars)
2. Credentials come from environment variables
3. No local filesystem dependencies

---

## Engineering Requirements (Three Pillars)

Every production code change MUST include:

1. **Tests**: run the test suite, aim for >80% coverage, test success AND failure paths
2. **Documentation**: docstrings/comments for public APIs
3. **Git Commits**: conventional format with a Co-Authored-By footer

Verify your own work: run the tests, the linter and the type checker before calling a task done.

---

## Commands

<!-- Fill these in. Claude runs them to verify its work. -->

| Task | Command |
|------|---------|
| Install | TODO |
| Test | TODO |
| Lint | TODO |
| Run locally | TODO |

---

## Rules and Memory

- Detailed conventions live in `.claude/rules/`. They load automatically; rules with `paths:` frontmatter load only when Claude touches matching files.
- Claude Code's auto memory keeps its own notes across sessions (`/memory` to view or turn off).
- `PROJECT_STATE.md` is the human-readable status snapshot. Update it after features ship.
- @PROJECT_STATE.md

---

## Project Structure

```
PROJECT_NAME_PLACEHOLDER/
├── CLAUDE.md              # This file (auto-loaded)
├── CLAUDE.local.md        # Personal notes (gitignored)
├── PROJECT_STATE.md       # System status
├── src/                   # Source code
├── tests/                 # Test files
├── docs/                  # Documentation
├── scripts/               # Utility scripts
└── .claude/
    ├── settings.json      # Shared permissions & hooks
    ├── rules/             # Modular rule files
    ├── skills/            # Project skills (/commit)
    └── agents/            # Project subagents (code-reviewer)
```

---

## Skills, Agents & Plugins

- `/commit`: local skill, conventional commit workflow
- `code-reviewer`: local subagent, read-only review of a diff
- Built in: `/code-review`, `/simplify`, `/security-review`, `/init`, `/goal`, `/loop`
- Plugins: `/plugin` to browse; plugin commands are namespaced (e.g. `/commit-commands:commit-push-pr`)

---

*Last updated: DATE_PLACEHOLDER*
CLAUDE_EOF

replace_in_file CLAUDE.md PROJECT_NAME_PLACEHOLDER "$PROJECT_NAME"
replace_in_file CLAUDE.md PROJECT_DESC_PLACEHOLDER "$PROJECT_DESC"
replace_in_file CLAUDE.md DATE_PLACEHOLDER "$CURRENT_DATE"

echo -e "${GREEN}✓ Created CLAUDE.md${NC}"
fi

# ============================================================================
# Create PROJECT_STATE.md
# ============================================================================
if [ ! -f PROJECT_STATE.md ]; then
cat > PROJECT_STATE.md << EOF
# $PROJECT_NAME - Project State

**Last Updated:** $CURRENT_DATE

---

## System Status

| Component | Status | Notes |
|-----------|--------|-------|
| Core functionality | Not Started | - |
| Tests | Not Started | - |
| Documentation | In Progress | CLAUDE.md created |
| Cloud Deployment | Not Configured | - |

---

## Current Production State

- **Version:** 0.0.0
- **Environment:** Local development
- **URL:** N/A

---

## Critical Files

| File | Purpose | Do Not Break |
|------|---------|--------------|
| CLAUDE.md | Session reference | Yes |
| .claude/settings.json | Permissions & hooks | Yes |

---

## Recent Changes

- $CURRENT_DATE: Project initialized with Claude Code setup v5.0

---

## Known Issues

None yet.

---

## Next Milestone

Define initial project scope and requirements.
EOF
echo -e "${GREEN}✓ Created PROJECT_STATE.md${NC}"
else
echo -e "${YELLOW}⊘ PROJECT_STATE.md already exists, skipping${NC}"
fi

# ============================================================================
# Create .claude/settings.json - Permissions and Hooks
# ============================================================================
mkdir -p .claude

cat > .claude/settings.json << 'EOF'
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "permissions": {
    "allow": [
      "Bash(git status)",
      "Bash(git diff *)",
      "Bash(git log *)"
    ],
    "deny": [
      "Read(.env)",
      "Read(.env.*)",
      "Read(**/*.pem)",
      "Read(**/*.key)"
    ]
  },
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "f=$(jq -r '.tool_input.file_path // empty'); case \"$f\" in *.sh) tr -d '\\r' < \"$f\" > \"$f.tmp\" && mv \"$f.tmp\" \"$f\" && chmod +x \"$f\" ;; esac; exit 0"
          }
        ]
      }
    ],
    "Notification": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "osascript -e 'display notification \"Claude Code needs your attention\" with title \"Claude Code\"' 2>/dev/null || notify-send 'Claude Code' 'Claude Code needs your attention' 2>/dev/null || true"
          }
        ]
      }
    ]
  }
}
EOF

echo -e "${GREEN}✓ Created .claude/settings.json${NC}"

# ============================================================================
# Create .claude/rules/ - Modular rule files
# ============================================================================
mkdir -p .claude/rules

cat > .claude/rules/code-style.md << 'EOF'
---
paths:
  - "src/**"
---

# Code Style

<!-- Customize these conventions for your language and project -->

- Use consistent naming: `snake_case` for functions/variables, `PascalCase` for classes/types
- Keep functions focused: one responsibility per function
- Use environment variables for configuration, never hardcode secrets
- Prefer explicit over implicit: avoid magic numbers, use named constants
- Use parameterized queries for database operations (never string interpolation)
EOF

echo -e "${GREEN}✓ Created .claude/rules/code-style.md${NC}"

cat > .claude/rules/testing.md << 'EOF'
---
paths:
  - "tests/**"
---

# Testing Standards

<!-- Customize these standards for your test framework -->

- Every new feature or bug fix requires tests
- Test both success and failure paths
- Mock external dependencies (APIs, databases, filesystems)
- Use descriptive test names that explain the scenario
- Aim for >80% code coverage on new code
- Keep test files mirroring the source directory structure
EOF

echo -e "${GREEN}✓ Created .claude/rules/testing.md${NC}"

# ============================================================================
# Create commit skill (skills replace .claude/commands/)
# ============================================================================
mkdir -p .claude/skills/commit

cat > .claude/skills/commit/SKILL.md << 'EOF'
---
name: commit
description: Create a properly formatted conventional git commit for the current changes
disable-model-invocation: true
allowed-tools: Bash(git status *) Bash(git diff *) Bash(git log *) Bash(git add *) Bash(git commit *)
---

# Commit Skill

Create properly formatted git commits with consistent style.
`disable-model-invocation: true` means this runs only when you type `/commit`.

## Blocking Gates

1. There must be changes to commit (staged or unstaged)
2. There must be no merge conflicts
3. Tests should pass (if a test suite exists)

## Steps

1. **Check status**: `git status`, `git diff`, `git diff --staged`
2. **Match style**: `git log --oneline -5`
3. **Stage**: `git add` the relevant files. Never stage secrets.
4. **Write the message**: conventional format `type: subject` (feat, fix, docs, refactor, test, chore), a body that explains what and why, and a Co-Authored-By footer
5. **Commit** with a HEREDOC:
   ```bash
   git commit -m "$(cat <<'COMMIT_EOF'
   type: Short description

   - Detailed point 1
   - Detailed point 2

   Co-Authored-By: Claude <noreply@anthropic.com>
   COMMIT_EOF
   )"
   ```
6. **Verify**: `git status` and `git log -1`

## Safety Rules

- NEVER commit files containing secrets
- NEVER use --force or --no-verify
- NEVER amend pushed commits without explicit permission
EOF

echo -e "${GREEN}✓ Created .claude/skills/commit/SKILL.md${NC}"

# ============================================================================
# Create a sample subagent
# ============================================================================
mkdir -p .claude/agents

cat > .claude/agents/code-reviewer.md << 'EOF'
---
name: code-reviewer
description: Reviews the current diff for bugs, missing tests and security problems. Use after finishing a feature and before committing.
tools: Read, Grep, Glob, Bash
model: sonnet
---

You are a senior code reviewer. You read; you never edit files.

1. Run `git diff` (and `git diff --staged`) to see what changed.
2. For each change, check: correctness and edge cases, error handling,
   tests for success AND failure paths, hardcoded paths or secrets,
   and consistency with `.claude/rules/`.
3. Report findings ranked most severe first, each with file:line,
   what breaks, and a concrete fix. Say plainly if you found nothing.
EOF

echo -e "${GREEN}✓ Created .claude/agents/code-reviewer.md${NC}"

# ============================================================================
# Create .gitignore
# ============================================================================
if [ ! -f .gitignore ]; then
cat > .gitignore << 'EOF'
# Claude Code personal files
CLAUDE.local.md
.claude/settings.local.json

# Environment
.env
.env.*
!.env.example

# IDE
.idea/
.vscode/
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db

# Dependencies
node_modules/
vendor/
venv/
.venv/

# Build artifacts
build/
dist/
out/
*.egg-info/

# Testing / Coverage
.coverage
htmlcov/
coverage/
*.lcov

# Data
*.db
*.sqlite
*.sqlite3

# Logs
*.log
logs/

# Credentials (NEVER commit)
credentials/
*.pem
*.key
secrets.json
token.json
EOF

echo -e "${GREEN}✓ Created .gitignore${NC}"
else
echo -e "${YELLOW}⊘ .gitignore already exists, skipping${NC}"
fi

# ============================================================================
# Create directory structure
# ============================================================================
mkdir -p src tests docs scripts .claude/skills .claude/rules .claude/agents .github/workflows

echo -e "${GREEN}✓ Created directories: src/, tests/, docs/, scripts/, .claude/{skills,rules,agents}/, .github/workflows/${NC}"

# ============================================================================
# Create GitHub Actions workflow template (language-agnostic)
# ============================================================================
if [ ! -f .github/workflows/ci.yml ]; then
cat > .github/workflows/ci.yml << 'EOF'
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4

      # TODO: Add your language-specific setup steps here
      # Examples:
      #   - uses: actions/setup-node@v4
      #     with: { node-version: '22' }
      #   - uses: actions/setup-python@v5
      #     with: { python-version: '3.12' }
      #   - uses: actions/setup-go@v5
      #     with: { go-version: '1.23' }

      - name: Install dependencies
        run: echo "TODO: Add your install command (npm ci, pip install -r requirements.txt, etc.)"

      - name: Run tests
        run: echo "TODO: Add your test command (npm test, pytest -v, go test ./..., etc.)"
EOF
echo -e "${GREEN}✓ Created .github/workflows/ci.yml${NC}"
else
echo -e "${YELLOW}⊘ .github/workflows/ci.yml already exists, skipping${NC}"
fi

# ============================================================================
# Initialize git if not already a repo
# ============================================================================
if [ ! -d .git ]; then
    echo ""
    echo -e "${YELLOW}Initialize git repository? (y/n):${NC}"
    read -r INIT_GIT
    if [ "$INIT_GIT" = "y" ] || [ "$INIT_GIT" = "Y" ]; then
        git init
        git add .
        git commit -m "chore: Initialize project with Claude Code setup v5.0

- CLAUDE.md: session reference (under 200 lines)
- PROJECT_STATE.md: status tracking
- .claude/settings.json: permissions and hooks
- .claude/rules/: path-scoped code style and testing rules
- .claude/skills/commit/: /commit skill
- .claude/agents/code-reviewer.md: read-only review subagent
- .github/workflows/ci.yml: CI pipeline template

Co-Authored-By: Claude <noreply@anthropic.com>"
        echo -e "${GREEN}✓ Initialized git repository and made initial commit${NC}"
    fi
else
    echo -e "${YELLOW}⊘ Git repository already exists${NC}"
fi

# ============================================================================
# Summary
# ============================================================================
echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}  Setup Complete! (v5.0)${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "Created:"
echo -e "  ${GREEN}✓${NC} CLAUDE.md                        - Main session reference"
echo -e "  ${GREEN}✓${NC} PROJECT_STATE.md                 - System status tracking"
echo -e "  ${GREEN}✓${NC} .claude/settings.json            - Permissions & hooks"
echo -e "  ${GREEN}✓${NC} .claude/rules/code-style.md      - Code conventions (src/**)"
echo -e "  ${GREEN}✓${NC} .claude/rules/testing.md         - Testing standards (tests/**)"
echo -e "  ${GREEN}✓${NC} .claude/skills/commit/SKILL.md   - /commit skill"
echo -e "  ${GREEN}✓${NC} .claude/agents/code-reviewer.md  - Review subagent"
echo -e "  ${GREEN}✓${NC} .github/workflows/ci.yml         - CI pipeline template"
echo -e "  ${GREEN}✓${NC} .gitignore                       - Git ignore rules"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo -e "  1. cd $PROJECT_DIR"
echo -e "  2. Fill in the Commands table in CLAUDE.md"
echo -e "  3. Customize .claude/rules/ for your language and framework"
echo -e "  4. Start Claude Code: claude"
echo -e "  5. Run /init so Claude can add codebase-specific instructions"
echo ""
