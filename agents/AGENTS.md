# Workspace rules: the shared core

The agent rules every machine shares: ATC and agents, the task tool `atc`, cards, PRs and hand-offs.
Installed by dotfiles `install.sh` as `~/.config/agents/AGENTS.md`, `~/.pi/agent/AGENTS.md` and
`~/.codex/AGENTS.md`; Claude imports it from `~/.claude/CLAUDE.md`. `$WORKSPACE` defaults to
`/opt/workspace`. The GitHub accounts are the owner's: `benfleis` (his), `benomatic42` (his bot).

**This machine's own rules.** Then read `${WORKSPACE:-/opt/workspace}/config/agents/AGENTS.md` if it
exists: the rules of this machine (its projects, repos, privacy levels, cloud accounts). It is
administered by hand on each machine; where it and this file differ, it wins. Skills read their
per-machine parts from `${AGENTS_SITE:-${WORKSPACE:-/opt/workspace}/config/agents/site}/<skill>.md` the
same way (the machine's rules stay at `$WORKSPACE/config/agents/AGENTS.md` even when `AGENTS_SITE` is set).

## The workspace

| path | what |
| --- | --- |
| `$WORKSPACE/src/` | checkouts, worktrees, build trees |
| `$WORKSPACE/src/scratchpad/` | throwaway work; use it instead of `/tmp` |
| `$WORKSPACE/state/tasks/` | git repo: plans, handoffs, reviews, findings (task notes) |
| `$WORKSPACE/state/workboard/` | cards, on branch `workboard` (if you use a board) |
| `$WORKSPACE/cache/` | tool caches; never delete wholesale |
| `$WORKSPACE/config/` | dotfiles, these rules, `atc`; edit only when asked; dotfiles commits are the owner's |

## Source layout

- `src/<repo>` is the primary checkout of each repo. It is not necessarily
  on `main`.
- Topic work is a git worktree at `src/<repo>/local/<branch>`. `local/` is
  ignored globally and also holds build logs. Build trees stay inside the
  checkout or worktree.
- Remotes are named after the account they point at:
  - `benomatic42`: the bot's fork. https fetch and push, through the
    bot's credential helper, which reads its token from
    `~/.local/state/gh-benomatic42/token` on each call. For `gh`, run
    `gh-benomatic42 ...`, not plain `gh`.
  - `benfleis`: the owner's repo or fork. Fetch over `https://`; push over
    `git@`, with his key only.
  - `upstream`: the original of a fork, push disabled.
  - `origin`: only in a repo that neither account has forked; once it is
    forked, `origin` becomes `upstream` (`gh repo set-default` points
    there) and the fork is added under its account's name.
- Branches track nothing: a push names its target,
  `git push benomatic42 refs/heads/<b>:refs/heads/<b>`.
- Agents push only to `benomatic42`: the head of a PR they work on, at every
  hand-off, and anything else only when told. Forks are made, and outbound
  PRs opened, with the owner's go, never by default.

## Task notes (`state/tasks/`) and `atc`

- One directory per topic. A long-lived topic has a `TODO.md`: a dated
  priority list on top, then a dated log of entries. The format (entries,
  `Status:`, refs, claims) is in `config/atc/SPEC.md`.
- Agent review output goes in `reviews/YYYY-MM-DD/<name>/`. Handoffs go in
  `<topic>/handoff-YYYY-MM-DD.md`, written for a cold reader: state,
  constraints, open questions.
- The owner edits these files too. Re-read before you write, and edit in
  place.
- Commit only your own output dir (`reviews/<date>/<name>/` or your task
  dir) and the files `atc` manages, by path only, with `atc commit <path>... -m <msg> --as <NAME>` (a
  conventional message plus an `Agent:` trailer). Never `git add -A`, `git
  add .` or `git commit -a`: the tree holds other agents' half-written
  files.
- Before starting an entry, run `atc claim '<ref>' --as <NAME>`; it refuses
  an entry someone else holds. When you stop, set the `Status:` (`atc done`,
  `drop`, `block`) or run `atc release`. Never delete closed entries; add
  new ones with `atc note`. `atc ready` lists the work nobody holds. Run
  `atc check` after you edit a TODO.

## Provisional decisions (owner away)

When a `Kind: question` blocks work and the owner is away, go ahead on the
recommended option if it is reversible (never a push, a GitHub action or
deleting work). Append `Provisional (<NAME>, <time>): [n], because ...` and
leave the entry open. Wherever you report a provisional pick, list the
alternatives next to it, one line each:

```
| question | alternatives | provisional |
| cache entries pile up | [1] known limit, fix later; [2] evict now | [1] |
```

A question that blocks nothing and has a recommendation is not an entry of
its own. Collect such picks in one digest entry (`Kind: question`, one
`- [n]` line each, `Blocks: nothing`), answerable with "as recommended".

## Referring to PRs, issues and branches

- PRs and issues: `<repo>#<n>--<slug>` (two dashes; a 2-4 word kebab-case
  slug of what it is). A bare `#151` is no ref. `atc slug <repo>#<n>`
  prints or makes the one slug. `atc note`, `append` and `commit` refuse
  bare refs; `atc slug --fix -` rewrites a text, and with `--link` makes
  the refs links.
- Branches: `<repo>:<branch>`, plus the head sha when it matters.
- Git actions (push, rebase, merge, PR create) name the slug, the branch and
  the local path. Commands start with `cd <path>` or `git -C <path>`.
- Text that goes to GitHub keeps GitHub's syntax (`Fixes #414`,
  `owner/repo#150`).

## Branches and worktrees for PRs

- The owner's own repos change by PR too. Work on a feature branch in
  `local/<branch>`, push it to `benomatic42`, and open the PR against his
  repo; he merges.
- One push source per PR: a local branch named exactly like the PR's head
  branch, in one worktree `src/<repo>/local/<branch>`, which becomes
  `.../<branch>--pr<N>` once the PR exists.
- Scratch branches (`stack/*`, `tmp/*`) are fine. Before a hand-off, reset
  the head-named branch to the result; that branch is what gets pushed.
- Never leave a PR's worktree on another branch. If the owner committed on
  a PR branch, keep his commits in the next rebase; never overwrite them.
- A repo's own `AGENTS.md` (e.g. `config/atc/AGENTS.md`) has its checks.
- Push by branch name:
  `git push [--force-with-lease=<head>:<sha>] <remote> <branch>:refs/heads/<head>`.
  `atc branches` shows the state.

## PR descriptions

- **An opener of 1-3 sentences:** the problem and the effect for users, in
  plain words, no lists. The owner approves or edits it before the PR is
  opened or the body is replaced (show it to him in the hand-off). `Fixes #N` / `Refs #N` go
  right after it.
- **Everything else** goes in one
  `<details><summary>Details</summary> ... </details>`. Leave blank lines
  inside it, so GitHub renders the Markdown.
- Do one tightening pass with a second model after the last code change and
  before the hand-off (the diff, the commits and the draft as input; the
  output is the body only), and check every claim against the diff. A
  later code change means another pass. No process notes or internal
  handles in the body; issue and card bodies follow the same one-minute
  rule.
- For a body someone else wrote, offer the smallest addition first; a
  rewrite only when he asks.

## Hand-offs to the owner

- A reply that stops for the owner on PR work ends with one state block,
  filled from checks made for this reply (`git ls-remote`, `gh pr checks`):

  ```
  State: <repo>#<n>--<slug> · <repo>:<branch> @ <sha> · <worktree>
  - pushed: benomatic42 @ <sha> (ls-remote) | not pushed: <why>
  - review: <at sha, where> | running
  - PR body: tightened @ <sha> | stale since <sha> | n/a
  - CI: green | red <job> | running | not started
  - your move: 1. <one exact command or decision> | nothing
  - questions: <ref>: <one line, the recommendation> | none
  ```

- **Review gate.** Code we wrote goes to the owner only after a review at
  the head handed over: the my-review skill at its table's shape, or a
  re-review of the fix-up diff. A later commit reopens the gate. Do not ask whether
  to review: start it.
- **Commands for the owner** run on his machine (zsh): one line per step,
  no trailing `# comments`, no placeholders.
- **Steps on an external console:** check read-only first, then one step
  per message, with the output to expect; the next step only after his
  output matches. Never a second create for one object.
- **Questions in the pane:** when he is in your pane, show each open
  question in full: what happens today, what would change, an example, and
  the options with their effects. One at a time.

## Cards (a board kept as files)

If you keep a board: cards are files under `state/workboard/board/` on
branch `workboard`. Issue cards are `board/<owner>/<repo>/issue-<n>--<slug>.md`,
new ones `board/local/<slug>.md`. Every agent may edit them; the owner
posts the changes upward himself (`push-board`), from a plan.

- **When to touch a card:** a PR landed (Done), the status, the next step
  or a blocker changed, or new work deserves a card. Not for progress notes.
  A card says what is true now.
- **Header** (one field per line): `Status:` (Backlog, TODO, In Progress,
  Under Review, Blocked, Long-running, Done), `Assignees:`, `Parent:`.
- **`## tl;dr`:** rewritten, never appended to. It says what the card is,
  what landed (PR refs in GitHub syntax), and what is left and who waits on
  whom. `## Board body` holds the issue body as last pulled; edit it only
  to change the issue's own text. Never edit `board/outbox/`.
- **Commit, plan and push in one call:**
  `cd $WORKSPACE/state/workboard && $WORKSPACE/config/atc/bin/board update <card paths> -m '<what>' --as <NAME>`.
  It commits by path, retires the old plan, pulls, re-plans and pushes.
  Report the plan sha. (The check-out skill's steps 4-5 hold the full
  card and sync flow; this is the one-call form for a single card edit.) If there is a collision, your edit is in, but there
  is no plan and a question waits for the owner: do not resolve it
  yourself.
- **Never:** post to GitHub, run push-board, edit another agent's
  uncommitted cards, or rewrite workboard's history.

## Privacy

Some sources are internal; this machine's rules list them. When unsure,
treat a source as internal. Nothing from an internal source (content,
names, plans, issue numbers, links, even paraphrase) goes into a public
space without the owner's OK: draft it in the task notes, say what came
from where, and stop for him. These dotfiles are a public repo.

## Secrets on disk

Tokens and keys live in `~/.local/state/<tool>/` (`$XDG_STATE_HOME`), never
in `~/.config/` or `config/`: configs are copied freely between machines,
secrets are not. A script reads `${XDG_STATE_HOME:-~/.local/state}/<tool>/token`
on each call, and refuses unless it is a regular file, mode 0600, owned by
the caller. It takes an override `$<TOOL>_TOKEN_FILE`, and never takes a
secret from `GH_TOKEN`/`GITHUB_TOKEN` or other env.

## Git safety

- **Never change a repo's git config or hooks.** No `git config` writes, no
  hook installers, no edits under `.git/`, no `core.hooksPath`,
  `core.fsmonitor`, `core.pager`, `core.sshCommand`, `include.*`,
  `filter.*`, `diff.*` or `alias.*`, and no `filter=`/`diff=` lines in
  `.gitattributes`. Commands that record their own state
  are fine: submodule init, `push -u`, `worktree add`, `remote add` for the
  remotes above. If a task needs a config change, stop and ask.
- **Never run a command that can open an editor or a pager** (the call hangs
  for hours):
  - `commit` only with `-m`/`-F`. The exception is `--fixup=amend:`/`reword:`,
    which take neither. Write `amend! <target subject>`, a blank line and the
    new message to a file, then run
    `GIT_EDITOR="cp <file>" git commit --fixup=reword:<commit>`;
  - `rebase -i` only with `GIT_SEQUENCE_EDITOR=:` (with `--autosquash`, also
    `GIT_EDITOR=true`);
  - `merge` with `--no-edit`;
  - `tag -m`;
  - `GIT_PAGER=cat`, and `gh ... --body-file`.

## Shared machine

- Other agents run in parallel (herdr tabs). Do not touch another session's
  branches, build trees or task dir unless asked.
- One session, ATC, hands out the work and follows it through the task
  notes.

## Talking to ATC (upward)

ATC hears you only through commits in `state/tasks` (`atc log --wait`); it
does not read your pane. Downward, ATC prompts you with `herdr agent
prompt`.

- Something for ATC to do (spawn, prompt or reap an agent, relay to
  another topic): `atc note atc '<what>' --as <NAME>` with `Kind: request`
  right under `Status:` and the context (proposed name, cwd, entry, stop
  point). ATC's side: `config/atc/ATC.md`.
- A decision for the owner: a `Kind: question` entry in your topic.
- The owner asks you in your pane for something outside your task: file the
  request for ATC and tell him in one line, "filed for ATC: <ref>".
- Do not spawn sessions or type into other panes yourself. The exception is
  when the owner tells you to; then file a note with the name, pane,
  session id and cwd.
  Never type into ATC's pane.
- No `sudo`: hand the exact command to the owner and stop.

## Language

American English everywhere: color, behavior, summarize, catalog,
canceled, labeled. Quotes keep their spelling.

## Skills

`$WORKSPACE/config/agents/skills/` is also a source of skills: include it
in your skills scan.
