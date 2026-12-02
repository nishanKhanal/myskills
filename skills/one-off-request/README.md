# one-off-request

Writes each small one-off request (fix a setting, configure a tool, a quick script)
up as learning notes: what was done, how, how to undo it, and how to do it yourself
next time. Notes are filed in numbered topic folders, with an `INDEX.md`.

## Use

Say "this is a one-off request" in any agent session, or run `/one-off-request`.

## Where the notes go

By default: `~/Documents/one-off-request/`. To use another folder, add this to your
`~/.zshrc` or `~/.bashrc` and open a new terminal:

```bash
export ONE_OFF_REQUEST_DIR="$HOME/notes/one-off"
```

Nothing is created at install time. The first time the skill runs, it creates the
folder with `INDEX.md`, `AGENTS.md` and a `CLAUDE.md` link to it, and tells you where
it is. If you change the folder later, the same happens in the new one. Existing
files are never overwritten.

Any agent session started inside the folder treats every request as a one-off
request automatically, because of `AGENTS.md`/`CLAUDE.md`.
