# `.claude/`: what is here

For a coding agent working on DRAW, and for the person next to it. Start with [`CLAUDE.md`](../CLAUDE.md) in the repo's root; it is loaded into every session.

| Path | What |
|---|---|
| `instructions/` | One file per area of the program, read before touching it. `CLAUDE.md` has the table |
| `skills/` | Step-by-step jobs (release, QA tests, bug fixing, the PDF manual ...). Each has a `SKILL.md` and is run as a slash command |
| `agents/` | Sub-agents: `qb64pe-draw-editor` |
| `agent-memory/main/` | What earlier sessions learned: `MEMORY.md` is the index, one line a memory |
| `agent-memory/qb64pe-draw-editor/` | The same for that sub-agent |
| `settings.json` | Shared settings (the sandbox is off) |
| `tools/curprobe.c` | A small probe for the OS cursor |

Not in git: `settings.local.json`, `make.log` (every build's output, written by the Makefile: `tail -f .claude/make.log`), `last-build.log`, `activity.log` (written by a hook on the owner's machine, if there is one; it is not part of the repo), `TASKS*.md` (work lists), `qa-target.txt`.

## Memory lives in the repo

Claude Code keeps a project's memory in the home folder by default, where another machine or another person never sees it. Here it is in git instead. Once per machine, put one line into `~/.claude/projects/<the repo's path with dashes for slashes>/memory/MEMORY.md`:

```markdown
- **REDIRECT**: DRAW's memory is in `<repo>/.claude/agent-memory/main/MEMORY.md`. Read that index, write new memories beside it. Do NOT write to this directory.
```

A memory is one file:

```markdown
---
name: short-kebab-case-slug
description: one line, used to decide whether it matters later
metadata:
  type: feedback   # or user, project, reference
---

The rule or fact first. Then **Why** and **How to apply**. Link others with [[their-slug]].
```

- One line in `MEMORY.md` for each file, under about 150 characters: only the first 200 lines of the index are loaded.
- `feedback` = the owner corrected something, or confirmed an unusual choice. `project` = a fact with a reason that is not in the code. `reference` = where something outside the repo is. `user` = how the owner works.
- Not in memory: what the code, `git log`, `CLAUDE.md` or `instructions/` already say.
- A note about a tool, a build or a shell starts with the OS it was seen on (`[Linux]`, `[macOS]`, `[Windows]`).
- A memory that names a file, a function or a flag was true when it was written. Check before relying on it.
