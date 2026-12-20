---
name: html-bundle
description: "Bundle related files, diffs and Markdown commentary into ONE self-contained HTML page (tabs, light/dark, highlighted code). Use when the user should compare or walk through several files side by side: alternatives of one file, a review walkthrough, \"show X in each format/style\", old vs new of a file. Not for a single file or a plain text report."
---

# html-bundle

`html-bundle` (dotfiles `bin/`; where it is not on PATH, `$DOTFILES/bin/html-bundle`, by default
`${WORKSPACE:-/opt/workspace}/config/dotfiles/bin/html-bundle`) makes one
HTML page: one tab per file or diff, a top note and a note per tab, in Markdown. The page has no
external resources and opens from `file://`. Needs only `uv`.

## When

- Alternatives of one thing: the same conf in three styles, two designs of one API.
- A review walkthrough: the files a change touches, each with what to look at.
- "Show X in each format": one test as `.test`, Python and YAML.
- Old vs new of a file, as a diff tab.

Not for: one file (show it in the reply), prose-only reports (Markdown), anything the user asked as
plain text.

## Where the output goes

Next to the report it belongs to, with the same stem: `<topic>.html` beside `<topic>.md`, in the
task-notes dir of the work (a review's dir, or the task's dir). Keep the manifest beside it
(`<topic>.toml`) so the page can be rebuilt. Never in the session scratchpad: the user opens these.
Where the task notes live on this machine is in the site layer,
`${AGENTS_SITE:-${WORKSPACE:-/opt/workspace}/config/agents/site}/html-bundle.md`; if it is absent, ask.

## How

Quick, without per-file notes:

```sh
html-bundle -t "Title" --note "what to compare" a.py b.py c.py -o <dir>/<topic>.html
html-bundle -t "Title" old.py new.py --diff old.py new.py -o <dir>/<topic>.html
```

With labels, per-file notes or diff options, write a TOML manifest:

```toml
title = "…"
note = """What the page shows and the one thing to take from it."""
root = "/abs/path/of/the/checkout"   # file paths below are relative to it
output = "<topic>.html"

[[file]]
path = "src/x.py"
label = "today"
note = """What differs here, and why it matters."""

[[file]]
old = "src/x.py"
new = "src/y.py"
label = "today → (b)"
ignore_space = true   # when the change re-indents
```

```sh
html-bundle <dir>/<topic>.toml
```

## Notes are the value

- The top note says what is compared and the conclusion; a tab's note says what to see in that file.
  Do not repeat the file's own comments.
- Short labels: `today`, `(a) Project(...)`, `today → (c)`.
- Language comes from the extension; `.test` is sqllogictest. Override: `lang = "sql"` per file,
  `[lang] ext = "…"` in the manifest, or `--lang ext=lang`.
- Point the user at the file with its full path; the hash opens a tab: `<topic>.html#today`.

Manifest format and options: `README.md` beside this file.
