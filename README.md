# agent-skills

My skills for coding agents. Each one works the same in Claude Code, OpenCode and
GitHub Copilot CLI.

| Skill | What it does |
|---|---|
| [one-off-request](skills/one-off-request/README.md) | Writes each small one-off request up as learning notes. |

## Install

```bash
git clone <this repo> ~/agent-skills
~/agent-skills/install.sh
```

For each skill in `skills/`, the installer links `~/.agents/skills/<name>` to it, then
links that into the skills folder of every agent it finds:

| Agent | Skills folder |
|---|---|
| Claude Code | `~/.claude/skills/` |
| OpenCode | `~/.config/opencode/skills/` |
| GitHub Copilot CLI | `~/.copilot/skills/` |

It only creates links, and never replaces a file or a link that points somewhere else,
so skills installed by other tools are safe. Run it again any time, for example after
installing another agent.

To install only some skills: `~/agent-skills/install.sh one-off-request`

## Update

```bash
git -C ~/agent-skills pull
~/agent-skills/install.sh      # only needed if new skills were added
```

## Uninstall

```bash
~/agent-skills/install.sh --uninstall            # every skill from this repo
~/agent-skills/install.sh --uninstall <skill>    # just one
```

This removes the links only. The repo and any notes or data the skills made stay.

## Adding a skill

1. Create `skills/<name>/SKILL.md`. The folder name must match the `name:` in its
   frontmatter: lowercase, with hyphens.
2. Add a `skills/<name>/README.md` if the skill has settings or setup.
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
