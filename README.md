# agent-skills

My skills for coding agents. Each one works the same in Claude Code, OpenCode,
GitHub Copilot CLI and Codex.

| Skill | What it does |
|---|---|
| [one-off-request](skills/one-off-request/README.md) | Writes each small one-off request up as learning notes. |

## Install

```bash
git clone <this repo> ~/agent-skills
~/agent-skills/install.sh
```

The installer copies each skill folder in `skills/` to these places:

| Agent | Skills folder |
|---|---|
| (shared) | `~/.agents/skills/`, always |
| Claude Code | `~/.claude/skills/` |
| OpenCode | `~/.config/opencode/skills/` |
| GitHub Copilot CLI | `~/.copilot/skills/` |
| Codex | none of its own: it reads `~/.agents/skills/` |

Agents that aren't installed are skipped. The copies are independent of the clone,
so you can delete the clone afterwards. Run the installer again any time, for
example after installing another agent.

Each copy contains a `.installed-by-agent-skills` marker file. The installer only
replaces or removes folders that have it, so a skill with the same name from
another source is never overwritten.

To install only some skills: `~/agent-skills/install.sh one-off-request`

To support another agent, add a line to the `AGENTS` list at the top of `install.sh`
with its command and skills folder. Skip this if it already reads `~/.agents/skills/`.

## Update

```bash
git -C ~/agent-skills pull      # or clone again if you deleted it
~/agent-skills/install.sh
```

## Editing a skill

Edit it in the repo, then run `./install.sh` (or `./install.sh <skill>`) to copy the
change to the agents. Don't edit the installed copies: the next install replaces them.

## Uninstall

```bash
~/agent-skills/install.sh --uninstall            # every skill from this repo
~/agent-skills/install.sh --uninstall <skill>    # just one
```

This removes the installed copies only. Notes or data made by the skills stay.

## Adding a skill

1. Create `skills/<name>/SKILL.md`. The folder name must match the `name:` in its
   frontmatter: lowercase, with hyphens.
2. Add a `skills/<name>/README.md` if the skill has settings. If the skill needs
   folders or files of its own, have `SKILL.md` create them on first use. The
   installer only copies skills.
3. Add it to the table above.
4. Run `./install.sh`.

A `SKILL.md` starts with frontmatter, then the instructions:

```markdown
---
name: my-skill
description: What it does and when to use it, using the words you'd say to trigger it.
---

# My skill

Instructions the agent follows when the skill is used.
```

Agents read only the `name` and `description` until the skill is used, so the
description decides when it gets picked.
