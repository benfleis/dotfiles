---
name: check-in
description: Start of a work block (daily, or a chunk of the day) with the owner. Run by ATC when the owner says "check in", "check-in", "morning", "let's start". Compares tracked work with the workboard, pulls the board, starts the triage agents for inbound on the tracked repos, offers a belated check-out when the last block was not closed, reviews priorities with the owner, and makes sure every priority is on the workboard. Skeleton (2026-11-16); tweak as used.
---

# Check in

A skeleton, started 2026-11-16. Use it, then fix this file where it was wrong or slow (note what changed
at the bottom). Run by ATC, in the ATC session, or by a check agent in the `check` workspace (tab `check`), with the
owner present.

**Site layer.** First read `${AGENTS_SITE:-${WORKSPACE:-/opt/workspace}/config/agents/site}/check-in.md` if it exists. It names this machine's tracked repos
(short name -> `owner/repo`), which of them get a triage agent and under which tab names, the extra
repos scanned only for issues that name ours, and anything else this skill leaves to the site. With no
site file: ask the owner which repos to track, and skip step 3 unless he names repos to triage. Where the site file and this file
differ, the site file wins.

Record:
`state/tasks/atc/checkins/YYYY-MM-DD--check-in-HHMM.md` (header per the docs convention), committed with
`atc commit` at the end. Keep the owner's side short: pointers, tables, one question at a time.

## 0. Last block

- Find the newest `atc/checkins/*--check-out-*.md` and `*--check-in-*.md`.
- If the newest check-in has no check-out after it, or the gap since the last check-out holds real work
  (commits, closed or new entries, PRs moved; see step 1): tell the owner and offer a **belated check-out**.
  On yes: pause here, run the check-out skill for that block (marked belated), then continue at step 1.
- Gather step 1's data before you ask (the offer needs the gap table), but make no card edits yet: the
  owner's answer usually comes with card instructions, and those belong to the check-out's step 4.

## 1. Tracked work vs workboard (the gap)

- Since the last check-out (or 7 days): the task history, open/claimed entries per topic (`atc ready`,
  claims), `atc branches` (unpushed or unmerged PR heads), PRs merged or opened (gh-benomatic42, read only).
  `atc log` has no `--since`; use git and count by verb and topic:
  `git -C state/tasks log --since=<from> --until=<to> --format=%s | grep -oE '^chore\(tasks\): (done|drop|note|block) [^/]+/' | sort | uniq -c`
  (drop the `-o` and the `[^/]+/` for the titles). Merged PRs per repo:
  `gh-benomatic42 pr list -R <owner>/<repo> --state merged --search 'merged:<from>..<to>'` per tracked repo.
  `atc branches` takes about a minute (it calls gh).
- Open `Kind: question` entries about PRs that have since merged are probably moot: list them for a sweep.
- **Open PRs needing attention.** Every open PR in the tracked repos (and ours, or ones we review,
  elsewhere), ours and contributed: author, age, last activity, draft, review
  state, CI, mergeable, and our local branch (`atc branches`). Flag the ones that deserve attention:
  ready to land (approved, green), should close (superseded, stale, its fix landed elsewhere), in
  limbo (waiting on us, on the author, or on nobody for > 2 weeks), or conflicting. One table, a
  proposed action per flagged PR (land / ping / review / close / rebase); the owner picks.
  `gh-benomatic42 pr list -R <owner>/<repo> --state open --json number,title,author,isDraft,updatedAt,reviewDecision,mergeable,statusCheckRollup`.
  Start from the owner's own GitHub query, `is:pr state:open archived:false (author:@me OR assignee:@me
  OR involves:@me OR mentions:@me OR review-requested:@me OR` the same five for `benomatic42`)
  (REST search has no parentheses: run the 10 qualifiers separately with `gh-benfleis-ro search` and
  union), then add the open PRs of the tracked repos that it misses. Example:
  `atc/checkins/2026-11-16--open-prs.md`.
- Workboard: `config/atc/bin/board changes` in the workboard worktree (cards: incoming, outgoing, pending).
- Gap table: work that landed or moved with no card update; cards in progress with no task activity;
  topics with no card. Ideally empty after a check-out. A real gap -> step 0's offer, if not made yet.

## 2. Pull the workboard (external updates)

- `config/atc/bin/board pull` (reads with gh-benfleis-ro; writes only the mirror and the workboard branch;
  never main, never GitHub). A conflict is reported and stays for the owner. About 15 s. Pull before any
  card edit (step 0's check-out included), so the edits sit on the current mirror.
- Then `board changes`: summarise incoming changes by card (status moves, new comments, new inbox items).

## 3. Inbound on the tracked repos (triage agents)

- Spawn (or prompt, if running) one triage agent per triaged repo with inbound (the site file's list;
  the repos it scans only for issues that name ours, likewise). They live in the standing check-in
  workspace (`check`; owner 2026-11-19; ATC.md), one tab each (`triage-<short>`), beside the
  check-in/check-out agent's tab (`check`).
  Read only, gh-benomatic42. When the check-in
  is not ATC itself, file the spawns as one `Kind: request` entry in `atc/` (AGENTS.md, "Talking to
  ATC"); with no earlier check-in, the window is 7 days.
- Each lists new issues, PRs and comments since the last check-in, with impact and a proposed action, in
  `<topic>/triage/YYYY-MM-DD--inbound.md`. Inbound is not work by default: the owner elevates items
  (then they get an entry and a card), tags them, or lets them be.
- Do not wait for them: carry on with step 4 and relay their summaries when they commit. Before the
  close, read each inbound file and put its **elevate** items in front of the owner (with the card, if
  one exists, and whether the priority list holds it); the rest is one line per repo.

## 4. Priorities

- Show the last check-out's priority summary (or the open P0/P1 entries and in-progress cards) and the
  open `Kind: question` entries, oldest first.
- Due alarms (ad hoc, owner 2026-12-03, until atc has a timing facility): entries with an
  `Alarm-at: YYYY-MM-DD (...)` field on or before today, `grep -rn '^Alarm-at:' --include=TODO.md state/tasks`.
  Put each in front of the owner (unpark, re-date, or drop the field).
- Ask: continue with these, or update? Record the answer (the block's plan) in the check-in file, in
  the owner's order and words (he states priorities as a list with notes; keep the notes).
- Many open questions (dozens, often on merged PRs): propose one sweep agent that marks each moot /
  answered / still open with evidence, for the owner to confirm in one pass (first used
  2026-11-16).

## 5. Every priority on the workboard

- For each priority (new and existing): it has an entry in `state/tasks` and a card on the workboard.
  Missing cards: draft them on branch workboard (WORKBOARD's format; local cards under `board/local/`),
  for the owner's next sync. Do not post to GitHub.

## 6. Close the check-in

- Write and commit the record: last block (normal or belated check-out), the gap, board incoming, triage
  started, the plan for this block. Then hand out the work (prompts, spawns) per the plan.
- End with what is left open (owner picks, unsynced cards, requests waiting on ATC) in the record and
  the reply. Replies that report an outcome start with ✅ or ❌ (owner 2026-11-16: monotone output hides
  failures).
- Expect the first run of a week with no records to take hours, mostly the board sync; later runs
  should be short.
- Tool gotchas: `atc commit` takes paths relative to `state/tasks` (an absolute path says "nothing to
  commit"). `atc note` writes `Status:` itself and cannot set `Kind:`: a `Status:`/`Kind:` block in the
  body gets wrapped into prose; fix the entry by hand (`Kind: request` right under `Status:`), then
  `atc check` and `atc commit`.

## Changes to this skill

- 2026-11-16: skeleton (owner's starting points).
- 2026-11-16 (first run): gather before the belated offer, no card edits until
  the owner answers; git/gh one-liners for step 1 (no `atc log --since`); moot-question sweep; pull before
  card edits; triage spawns as a request when not run by ATC; `atc commit`/`atc note` gotchas.
- 2026-11-16 (owner): step 1 also scans every open PR for ones that deserve attention (land, close,
  limbo, conflicts), with a proposed action each.
- 2026-11-16 (review with the owner): relay triage elevate items before the close; record priorities
  in the owner's words; question sweep; close with what is left open, ✅/❌ on outcome replies.
- 2026-11-19 (owner): one standing workspace `check` for check-in / check-out, with tabs for the
  check agent, one triage tab per triaged repo and the rest of the check-in's agents; not three triage spaces.
- 2026-12-03 (owner): step 4 lists due `Alarm-at:` entries (interim parking, atc/2026-12-03 alarm entry).
- 2026-12-20 (owner): repo names and triage list moved to the site layer
  (`${AGENTS_SITE:-${WORKSPACE:-/opt/workspace}/config/agents/site}/check-in.md`); the skill names roles only.
