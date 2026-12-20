---
name: check-out
description: End of a work block (daily, or a chunk of the day) with the owner. Run by ATC when the owner says "check out", "check-out", "wrap up", "end of day", or when check-in finds an unclosed block (belated). Finds the matching check-in, summarises the block's work, asks about and guesses work done outside the tracked threads, writes the final progress summary, updates the workboard, and starts the workboard sync. Skeleton (2026-11-16); tweak as used.
---

# Check out

A skeleton, started 2026-11-16. Use it, then fix this file where it was wrong or slow (note what changed
at the bottom). Run by ATC, in the ATC session, or by a check agent in the `check` workspace (tab `check`), with the
owner present.

**Site layer.** First read `${AGENTS_SITE:-${WORKSPACE:-/opt/workspace}/config/agents/site}/check-out.md` if it exists. It holds this machine's extra
steps (for example a release-prep recipe), the repos whose commits count, and the board's own
conventions. Where it and this file differ, the site file wins. Without it, the steps below are
complete for a board in `board/`.

Record:
`state/tasks/atc/checkins/YYYY-MM-DD--check-out-HHMM.md` (header per the docs convention; a belated one
says `belated` in its title and names the block's real end, as best known; its file name carries that
end, e.g. `2026-11-13--check-out-1800.md`, so it sorts before the check-in that found it).

## 0. The matching check-in

- Find the newest `atc/checkins/*--check-in-*.md` without a check-out after it.
- None: ask the owner whether to do a belated check-out anyway, and from when (the last check-out, a date,
  or 24 h). No: stop.

## 1. Work done in the block

- From the check-in's time: `atc log` (done, dropped, blocked, new entries), commits in `src/*` and
  `config/*` by agents, PRs opened, pushed, merged (gh-benomatic42, read only), owner answers to
  questions, agents spawned and reaped.
- Summarise per topic, against the check-in's plan: done, moved, not started, new.

## 2. Work outside the tracked threads

- Ask the owner: anything done that is not in the task notes (meetings, reviews on GitHub, Slack threads,
  laptop pushes, decisions given in a pane)?
- Offer guesses first: the session transcripts of the block (`~/.pi/agent/sessions/`, ATC's and the
  agents', owner messages only), pushes seen on GitHub with no agent behind them, board cards the owner
  moved himself (`board changes`). Confirmed items get an entry (or an append) so they are tracked.

## 3. Final summary

- The progress summary for the block: per priority, state and next step; open questions for the owner;
  what waits on whom (owner pushes, CI, reviews). This is the next check-in's "last priorities".

## 4. Update the workboard

- For each card touched: status, the tl;dr from the summary, children. On branch workboard (WORKBOARD's
  format and tools); doc links as `doc:<topic>/<date>--<name>`, never posted upward as-is.
- The tl;dr is the whole body of a new issue (sync-state posts only `## tl;dr` + the marker), so a list
  the owner wants on the issue goes in the tl;dr. GitHub syntax there (`owner/repo#415`).
- A new local card: `Board: new github:<owner>/<repo>`, `Parent: github:...#N` (must exist), fields from
  the project's options (`gh-benfleis-ro project-fields <org> <n>`, the project in `board/sources.toml`). Personal cards (atc, dev-env):
  `board/personal/`, never planned.
- A card whose parent is another new local card cannot go in the same plan: `board plan` drops a
  `local:` parent without a word. Hold it (`Board: held ...`, `Parent: local:<slug>`); after the owner
  syncs and the next pull ingests the landed issue, the parent ref is rewritten; flip `held` to `new`.
- Not plannable (tell the owner, by hand): Milestone, labels, edits to other people's issue bodies
  (e.g. an epic list in a project's body).
- The owner's board conventions (status on landing, project fields, personal cards, dated
  trackers) are in the task notes: `atc/*--board-conventions.md`. Read them before any card edit.
- Site-specific card recipes (release prep and the like): in the site file, when it has them.
- Before planning: `git log` on `workboard` since your last commit. Other agents (triage, WORKBOARD)
  commit cards there too, and the plan takes them along: name them to the owner. Stage by path, never
  `git add board`.
- Bodies with `## ` headings: `board plan` cuts the card's copy of the body at the first one (filed for
  WORKBOARD 2026-11-16), so the splice check refuses. Until fixed, the owner edits such bodies by hand,
  with the note between `<!-- atc:card -->` / `<!-- /atc:card -->` so the next plan sees it as done.
- Commit the cards, then `config/atc/bin/board plan` -> `board/outbox/plan.json`; commit it too; show the
  owner the ops it would post.

## 5. Workboard sync

- The sync runs with the owner's own gh on his laptop: `sync-state` on the plan (dry run first, then
  `--run`, asking per command). Give him the exact commands (`cd` first, single lines). Nothing is
  posted from the box.
- Before the owner runs it: push `workboard` to the task-notes remote the site file names, on his word (his
  laptop fetches from there); squash the day's card commits into one first if he asks (keep pull merges as merges:
  the mirror tips must stay ancestors of `workboard`).
- A create that fails after the issue exists ("Content already exists in this project"): look the
  issue up (`gh-benfleis-ro search`), have him set what the create missed (parent, type), and record the
  URL and op index (0-based; the screen is 1-based) in `~/atc/sync-state/<plan sha>.done`.
- After the sync: `board pull --landed`. Closed issues are out of the pull's scope, so their local
  cards are not ingested: remove them and point dependants at the numbers by hand. A conflict on a card
  the owner edited on GitHub by hand: take GitHub's side.

## 6. Close

- Write and commit the record. Ask before reaping idle agents; list what keeps running overnight (builds,
  CI waits) and push `state/tasks` to `benomatic42`.

## Changes to this skill

- 2026-11-16: skeleton (owner's starting points).
- 2026-11-16 (first belated run): file name by the block's end; step 4 learned the
  card mechanics (tl;dr = body, held cards for local parents, by-hand fields, commit the plan); step 5
  learned push/squash, failed-create recovery and post-sync pull handling.
- 2026-11-16 (review with the owner): step 4 gained a pointer to the owner's board conventions (kept in the
  task notes, not here: the skills are public), the release-prep recipe with its docs scan, other
  agents' cards in the plan, and the `## ` body gotcha.
- 2026-12-20 (owner): the release-prep recipe and the repo paths moved to the site
  layer (`${AGENTS_SITE:-${WORKSPACE:-/opt/workspace}/config/agents/site}/check-out.md`); the skill names roles only.
