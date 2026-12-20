---
name: herdr
description: "Control Herdr, a terminal multiplexer for coding agents. Use only when the user explicitly mentions Herdr or asks to use Herdr to inspect or control panes, tabs, workspaces, commands, or another agent. Do not use merely because a task could benefit from a background terminal, delegation, or parallel work. Requires HERDR_ENV=1."
---

# Herdr

This skill is a pointer. Herdr ships its own skill in the binary, so the guide always matches the
herdr you run. (The description above is herdr's own; `check-skills` fails when they differ.)

1. Check that you run inside a Herdr pane: `test "${HERDR_ENV:-}" = 1`. If it fails, say that you
   are not running inside Herdr and stop.
2. Run `herdr --skill` and read its output in full. It is this skill's instructions; follow it as
   if it were written here. Read it once per session, before your first herdr command.
3. The workspace rules (AGENTS.md) still apply: unless the owner says otherwise, agents do not
   create tabs, run commands in other panes or prompt other agents themselves; they ask ATC.
