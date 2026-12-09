# cc-search

Full-text search across your [Claude Code](https://docs.claude.com/claude-code) session history — and jump straight back into any session from the results.

Claude Code's built-in **Session Manager search only matches session titles.** The actual conversation text is sitting in JSONL files on disk; `cc-search` reads those files, searches the real messages (yours *and* Claude's), and prints clickable links that reopen the matching session in your editor.

```
$ cc-search ghostty terminfo

Ghostty backspace display glitch over SSH   · 2026-12-09 10:06 · /Users/me/Dev/infra
  [user] backspace shows the cursor moving forward but the char is actually deleted …
  [assistant] root cause is TERM=xterm-ghostty not being in the remote terminfo db …
  → open session  vscode://anthropic.claude-code/open?session=059441c3-…
  → raw jsonl     /Users/me/.claude/projects/-Users-me-Dev-infra/059441c3-….jsonl:40

1 session(s) matched for “ghostty terminfo”.
```

Click the **title** (it's a terminal hyperlink) or the `open session` URL and the Claude Code extension reopens that conversation.

## Why

- The extension's session list search is **title-only** — you can't find a session by something that was *said* in it.
- Session content is stored as plain UTF-8 JSONL (non-ASCII is stored literally, so CJK/emoji search works).
- `cc-search` filters to actual user/assistant message text and skips the noise (tool output, system reminders), so results are readable.

## Install

`cc-search` is a single Python 3 file, standard library only — no dependencies.

```sh
git clone https://github.com/wyf1900/cc-search.git
cd cc-search
./install.sh          # symlinks cc-search into ~/.local/bin
# or just copy it somewhere on your PATH:
cp cc-search ~/.local/bin/ && chmod +x ~/.local/bin/cc-search
```

## Usage

```
cc-search <query...>          search every project
cc-search -p <query...>       only the project of the current directory
cc-search --and foo bar       require every term (AND), not the phrase "foo bar"
cc-search -n 60 <query...>    show up to N sessions (default 40)
cc-search --json <query...>   machine-readable output (for scripts / other tools)
cc-search --no-color          plain text, no ANSI / hyperlinks
```

## Jump-to-session, and its one caveat

Clickable results use the Claude Code extension's URI handler:

```
<scheme>://anthropic.claude-code/open?session=<sessionId>
```

> ⚠️ **This `open?session=` URI is undocumented** — it was found inside the extension bundle, not in any public API. A future extension release may change or remove it. If jumping stops working after an update, that's the likely cause; the search itself keeps working regardless.

**Sessions are scoped per project.** The URI only opens a session in an editor window whose workspace is that session's project. Results from *other* projects are flagged `⚠ other project` and get an extra `open project` link — open that first, then the session link works there.

### Editor support

The URI scheme is auto-detected on macOS (via the launcher bundle id) for VS Code, VS Code Insiders, Cursor, Windsurf, and VSCodium. Override it anywhere:

```sh
export CC_SEARCH_EDITOR=cursor        # vscode | insiders | cursor | windsurf | vscodium
# or override the whole template:
export CC_SEARCH_OPEN_URL='cursor://anthropic.claude-code/open?session={sid}'
```

## VS Code integration (optional)

Add a Task so you can search from the Command Palette. Drop this into
`~/Library/Application Support/Code/User/tasks.json` (user-level, works in every
workspace) — see [`examples/vscode-tasks.json`](examples/vscode-tasks.json):

```jsonc
{
  "version": "2.0.0",
  "tasks": [{
    "label": "Search Claude sessions",
    "type": "shell",
    "command": "cc-search",
    "args": ["${input:ccKeyword}"],
    "options": { "cwd": "${workspaceFolder}",
                 "env": { "CC_SEARCH_WS": "${workspaceFolder}" } },
    "presentation": { "reveal": "always", "panel": "dedicated",
                      "clear": true, "focus": true, "showReuseMessage": false },
    "problemMatcher": []
  }],
  "inputs": [{ "id": "ccKeyword", "type": "promptString",
               "description": "Search Claude session content" }]
}
```

Then **Run Task → Search Claude sessions**, or bind a key to
`workbench.action.tasks.runTask` with arg `"Search Claude sessions"`.

The `CC_SEARCH_WS` env var tells `cc-search` which project is "current" so it can
flag cross-project results correctly.

## Claude skill (optional)

The repo ships an optional [Claude Code skill](skill/session-recall/SKILL.md),
`session-recall`, that lets **Claude** search your history for you — so you can
ask "didn't we solve this already?" in chat and Claude pulls up the earlier
session instead of you running the CLI by hand.

Install it:

```sh
cp -r skill/session-recall ~/.claude/skills/
```

It calls `cc-search --json` under the hood, so `cc-search` must be on your PATH.
The CLI (for humans, in the terminal) and the skill (for Claude, in chat) are
complementary — install either or both.

## Environment variables

| Variable | Purpose |
|---|---|
| `CC_SEARCH_EDITOR` | Force the editor (`vscode`/`insiders`/`cursor`/`windsurf`/`vscodium`). |
| `CC_SEARCH_OPEN_URL` | Full override of the open-session URL template (`{sid}` placeholder). |
| `CC_SEARCH_WS` | The "current" workspace path, for cross-project flagging. |
| `CLAUDE_PROJECTS_DIR` | Override the sessions location (default `~/.claude/projects`). |
| `NO_COLOR` | Disable color/hyperlinks (standard). |

## How it works

Claude Code stores one JSONL file per session under
`~/.claude/projects/<encoded-project-path>/<sessionId>.jsonl`. Each line is a
record; user/assistant messages carry the text, an `ai-title` record carries the
title, and `cwd` records carry the project path. `cc-search` scans these, matches
message text, and maps each session back to its project directory to build the
jump link.

## Limitations / notes

- Tested on macOS and Linux with POSIX session paths. Windows paths are not
  handled by the project-dir heuristic.
- The project-dir decoding (`/` and spaces → `-`) is a heuristic; unusual
  characters in a path may not round-trip.
- Only text messages are searched — tool calls/results and thinking blocks are
  intentionally skipped.

## Privacy

This tool only reads your local session files and prints matches to your own
terminal. **Your `~/.claude/projects` content is private** — don't commit it or
share it when you publish this tool.

## License

MIT — see [LICENSE](LICENSE).

---

Not affiliated with Anthropic. "Claude" and "Claude Code" are trademarks of Anthropic.
