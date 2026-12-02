---
name: one-off-request
description: Record one-off requests as learning notes in the user's one-off-request notes folder. Use when the user says "this is a one-off request" (or similar wording) or invokes this skill explicitly, including midway through an existing session. Files each request under a numbered topic folder, keeps the notes updated as the conversation continues, and writes a tutorial-style "learn to do it yourself" section.
---

# One-off request notes

The user makes small standalone requests (fix a desktop setting, configure a tool,
write a quick script, etc.) and wants each one written up so they can understand it
and do it themselves next time. Do the requested work as usual. This skill adds
**where to record it** and **what to write**.

## Step 0: Find the notes folder

The notes folder (called `ROOT` below) is the same regardless of the session's
working directory. Find it with:

```bash
echo "${ONE_OFF_REQUEST_DIR:-$HOME/Documents/one-off-request}"
```

`ONE_OFF_REQUEST_DIR` is set by the user if they want the notes somewhere other than
the default. Use the absolute path this prints for every file below.

If `ROOT` doesn't exist yet, or is missing any of these files, create the missing
ones. Never overwrite a file that exists.

1. `ROOT/INDEX.md` containing just `# One-off requests` and a blank line.
2. `ROOT/AGENTS.md` with exactly this content:

   ```markdown
   # One-off requests

   Every request made in a session started in this directory is a one-off request.
   Follow the `one-off-request` skill for all of them, from the first request onward,
   without waiting to be told.

   - If the skill isn't available as a skill, read its `SKILL.md` directly. It is
     normally installed at `~/.agents/skills/one-off-request/SKILL.md`.
   - `INDEX.md` lists the existing topic folders. Check it before filing a new request.
   - `CLAUDE.md` is a link to this file, so Claude Code and other agents read the
     same instructions.
   ```

3. `ROOT/CLAUDE.md` as a symlink to it: `cd "ROOT" && ln -s AGENTS.md CLAUDE.md`
   (on systems without symlinks, a copy is fine).

If you created `ROOT` itself, tell the user in your reply where the notes folder is,
and that they can choose another location by adding
`export ONE_OFF_REQUEST_DIR="<path>"` to their `~/.zshrc` or `~/.bashrc`.

Layout:

```
ROOT/
├── AGENTS.md / CLAUDE.md            instructions for sessions started in ROOT
├── INDEX.md                         one line per topic folder
├── 001-<short-kebab-title>/
│   ├── NOTES.md                     main write-up for the topic
│   └── 002-<sub-title>.md           related but clearly different request
└── 002-<short-kebab-title>/
    └── NOTES.md
```

## When this applies

- The user says the request is a one-off request (any phrasing), or invokes the skill.
- Once triggered in a session, it stays active for the rest of that session: every
  later request that does real work gets recorded too.
- **Invoked midway through a session:** review the conversation so far, identify the
  requests already handled, and record them now (same placement rules below). If the
  session covered several unrelated requests, record each in its own place.
- If the user says a particular request is *not* a one-off request, don't record it.

## Step 1: Pick where to write

1. Read `ROOT/INDEX.md`. If it seems stale, also `ls` `ROOT` so you don't miss folders.
2. Decide which case applies:

| Situation | Action |
|---|---|
| Continuing the same request in this session | Update the file already used in this session. |
| Matches an existing topic and is close to what was done before | Update that topic's `NOTES.md` (or the sub-file it best matches). |
| Fits an existing topic's broad area but is far from what was asked before | New file `NNN-<sub-title>.md` inside that topic folder. Number = highest `NNN-` file in that folder + 1, starting at `002` (NOTES.md counts as 001). |
| Fits no existing topic (including an unrelated new request in an old session) | New folder `NNN-<short-kebab-title>/` with `NOTES.md`. Number = highest folder number + 1, zero-padded to 3 digits, starting at `001`. |

Topic folders are broad areas (e.g. "nautilus-open-in-terminator" could grow to cover
other desktop terminal integration). Name the folder by the general area, not the
exact wording of the first request. Titles: lowercase kebab-case, 2–5 words.

3. Add or update the folder's line in `INDEX.md`:
   `- [001-short-title](001-short-title/NOTES.md) — one-line summary of the topic`
   When adding a sub-file, append it to that topic's summary or as an indented line.

If the match is genuinely ambiguous, make the best call and say where you filed it
in your reply. The user can ask you to move it.

## Step 2: Write or update the notes

Use this structure for `NOTES.md` and sub-files:

```markdown
# <Title>

## Request
What the user asked, in one or two sentences.

## What I did
The outcome, in plain words.

## How I did it
How the cause was found, then the steps taken: exact commands in code blocks, and the
full path of every file created, changed or removed. Mention anything that needed sudo
or changed system state.

## How to undo it
Exact steps to reverse the change. Write "Nothing to undo" if read-only.

## Learn to do it yourself
(see guidance below)

## Log
- YYYY-MM-DD: what was done or changed in this update
```

When updating an existing file, revise the sections so they describe the current
state (don't just append contradictions) and add a dated line to **Log**.

### The "Learn to do it yourself" section

Tutorial-style, written for someone who wants a basic working understanding. Don't
overdo it. Scale the depth to how useful the skill is beyond this one task:

- **Niche, one-time task** (a quirk of one app): brief. The key idea in a few
  sentences, the steps, one pointer for more.
- **General, reusable skill** (systemd services, cron, package management, shell
  scripting, git, file permissions, debugging a Linux desktop setting, etc.): more
  comprehensive. Cover:
  1. **Concepts**: the few ideas you need, explained simply (what the moving parts are
     and how they connect).
  2. **How to investigate**: the commands and where to look to work out a problem like
     this on your own, with what each one tells you.
  3. **Doing it**: the steps, with a short explanation of why each step is needed.
  4. **Try it**: a small exercise or variation to practice (optional).
  5. **Further reading**: man pages, official docs, or a search term.

Explain with the real commands and files from this task as the worked example.

## Rules

- Write the notes at the end of every turn that did real work, not only at the end
  of the session, so nothing is lost if the session stops.
- Never write passwords, tokens, API keys or other secrets. Replace with `<redacted>`.
- Use absolute paths (`~/...` is fine) so commands work from anywhere.
- Use the real date for Log entries (check with `date +%F`).
- In your reply to the user, mention the notes file path you created or updated, in
  one line.
