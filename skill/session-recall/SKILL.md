---
name: session-recall
description: >-
  Search the user's own past Claude Code conversations by content and surface
  the relevant one(s). Use when the user asks whether something was discussed or
  solved before ("didn't we fix this already?", "we talked about X somewhere"),
  wants to find a past session by something said in it, or asks what was decided
  earlier. Requires the `cc-search` CLI on PATH. Not for searching the current
  codebase or the web.
---

# Session Recall

Recall the user's **own earlier Claude Code conversations** by what was *said* in
them — not just their titles. Backed by the `cc-search` CLI, which full-text
searches the JSONL session logs under `~/.claude/projects/`.

## When to use

- The user suspects a topic/problem came up before: "haven't we hit this?",
  "didn't we solve the DSM thing already?", "we discussed this somewhere".
- The user wants a specific past session found by its content: "find the session
  where we set up the aicore proxy".
- The user asks what was concluded earlier: "what did we decide about X?".

**Do not** use this for searching the current repo's code, files, or the web.

## How to run

1. **Pick 1–3 distinctive keywords** from the user's request. Prefer rare,
   technical, or proper-noun terms (tool names, error strings, identifiers).
   Avoid generic words like "问题" / "error" / "fix" that match everything.
2. **Search (all projects by default):**
   ```sh
   cc-search --json "<keywords>"
   ```
   - Add `-p` only if the user clearly means *this* project.
   - Use `--and term1 term2` when several terms must co-occur in one session.
   - Default caps at 40 sessions; add `-n N` if you need more.
3. **Parse the JSON.** If `total` is 0, try once more with a synonym or broader
   term, then report that nothing matched rather than guessing.

## How to present results

Show the top 1–5 matches, most recent first. For each:

- **Title** · date · project (flag `same_project:false` with ⚠ — see caveat).
- One line on *why it matches*, drawn from the `matches[].snippet`.
- The `open_url` as a clickable link so the user can reopen the session.

If the user wants the actual **answer/content** (not just a pointer), read the
matching `path` around the reported `line` and summarize the relevant exchange —
do **not** dump the whole JSONL file.

Example shape:

> Found 2 earlier sessions about the Ghostty backspace issue:
> 1. **Ghostty backspace display over SSH** · 2026-12-09 · Dev/infra — root-caused
>    to `TERM=xterm-ghostty` missing from the remote terminfo db.
>    [Reopen](vscode://anthropic.claude-code/open?session=059441c3-…)

## Caveats to pass on

- **Cross-project:** sessions are scoped per project. A result with
  `same_project:false` only opens in an editor window whose workspace is that
  project — tell the user to open that project first (the CLI prints an
  `open project` link for it).
- The reopen URL uses an **undocumented** extension URI; if clicking stops
  working after an extension update, the search itself is unaffected.
- Requires `cc-search` on PATH. If it's missing, point the user at the cc-search
  repo / `install.sh`.
