---
description: "Export Nemp memories to Codex CLI, Cursor, and Windsurf rule files"
argument-hint: "[--codex | --cursor | --windsurf | --all | --status]"
---

# /nemp-pro:export

Export project memories to AI tool rule files used by Codex CLI (AGENTS.md), Cursor (.cursor/rules/nemp-memory.mdc), and Windsurf (.windsurfrules). Keeps your entire AI toolchain in sync from a single source of truth: `.nemp/memories.json`.

## Usage
```
/nemp-pro:export --codex      # Generate AGENTS.md for Codex CLI
/nemp-pro:export --cursor     # Generate .cursor/rules/nemp-memory.mdc for Cursor
/nemp-pro:export --windsurf   # Generate .windsurfrules for Windsurf
/nemp-pro:export --all        # Generate all three + sync CLAUDE.md
/nemp-pro:export --status     # Check which export files exist
```

## Arguments
- `--codex` (optional): Export to `AGENTS.md` in project root (Codex CLI format)
- `--cursor` (optional): Export to `.cursor/rules/nemp-memory.mdc` (MDC frontmatter format)
- `--windsurf` (optional): Export to `.windsurfrules` in project root (plain markdown)
- `--all` (optional): Run all three exports and trigger CLAUDE.md sync
- `--status` (optional): Report which export files exist and their last modified timestamps

## Instructions

When the user invokes `/nemp-pro:export`, follow these steps:

### Step 1: Parse Arguments

Extract the subcommand from the user's input:

```
--codex      → Export to AGENTS.md
--cursor     → Export to .cursor/rules/nemp-memory.mdc
--windsurf   → Export to .windsurfrules
--all        → Run all three exports + CLAUDE.md sync
--status     → Show export file status
(no args)    → Show Usage block above and stop
```

If no argument is provided or the argument is unrecognised, display the Usage block above and stop.

---

## Memory Reading Logic (used by all export subcommands)

Before generating any export file, perform these steps to load and prepare memories. This logic is shared by `--codex`, `--cursor`, `--windsurf`, and `--all`.

### Step 2: Read memories.json

Read the project store with the Read tool as described in
`${CLAUDE_PLUGIN_ROOT}/shared/storage.md`.

If the file does not exist, stop and show:

```
❌ No Nemp memories found. Run /nemp:init first.

   To initialize: /nemp:init
   To save a memory: /nemp:save <key> <value>
```

### Step 3: Parse, Filter, Group and Sort

Parse both supported file formats and skip extinct memories as specified under
"File Formats" in `${CLAUDE_PLUGIN_ROOT}/shared/storage.md`, then group and sort
the remaining memories as specified in
`${CLAUDE_PLUGIN_ROOT}/shared/provider-export.md`.

The same reference defines the token budget check: warn in the confirmation
message when the estimate is over budget, but never truncate silently.

---

## /nemp-pro:export --codex

Generate `AGENTS.md` in the project root for Codex CLI.

### Step 8a: Build AGENTS.md Content

Using the prepared groups, generate the Codex file exactly as specified in
`${CLAUDE_PLUGIN_ROOT}/shared/provider-export.md`.

### Step 9a: Write AGENTS.md

Write the generated content to `AGENTS.md` in the project root using the Write tool.

### Step 10a: Confirm to User

Display:

```
✅ Exported 12 memories to AGENTS.md (Codex CLI)
   Path: ./AGENTS.md
   Size: ~847 bytes (~212 tokens)

💡 Codex CLI reads AGENTS.md automatically from repo root.
   Run /nemp-pro:export --codex after saving new memories.
```

Calculate approximate bytes as the character count of the generated file content. Calculate approximate tokens as `round(bytes / 4)`.

---

## /nemp-pro:export --cursor

Generate `.cursor/rules/nemp-memory.mdc` in the project root for Cursor.

### Step 8b: Ensure Directory Exists

Create `.cursor/rules/` if needed, as specified in
`${CLAUDE_PLUGIN_ROOT}/shared/provider-export.md`.

### Step 9b: Build MDC Content

Using the prepared groups, generate the Cursor MDC file (YAML frontmatter +
shared body) exactly as specified in
`${CLAUDE_PLUGIN_ROOT}/shared/provider-export.md`.

### Step 10b: Write the MDC File

Write the generated content to `.cursor/rules/nemp-memory.mdc` using the Write tool.

### Step 11b: Confirm to User

Display:

```
✅ Exported 12 memories to .cursor/rules/nemp-memory.mdc (Cursor)
   Path: ./.cursor/rules/nemp-memory.mdc
   Size: ~863 bytes (~216 tokens)

💡 Cursor loads .mdc files with alwaysApply: true at session start.
   Run /nemp-pro:export --cursor after saving new memories.
```

---

## /nemp-pro:export --windsurf

Generate `.windsurfrules` in the project root for Windsurf.

### Step 8c: Build .windsurfrules Content

Using the prepared groups, generate the Windsurf file exactly as specified in
`${CLAUDE_PLUGIN_ROOT}/shared/provider-export.md`.

### Step 9c: Write .windsurfrules

Write the generated content to `.windsurfrules` in the project root using the Write tool.

### Step 10c: Confirm to User

Display:

```
✅ Exported 12 memories to .windsurfrules (Windsurf)
   Path: ./.windsurfrules
   Size: ~821 bytes (~205 tokens)

💡 Windsurf reads .windsurfrules from the repo root automatically.
   Run /nemp-pro:export --windsurf after saving new memories.
```

---

## /nemp-pro:export --all

Run all three exports and also sync CLAUDE.md.

### Step 8d: Run All Exports in Sequence

Execute the following in order:

1. **Codex export**: perform Steps 8a–10a to generate `AGENTS.md`.
2. **Cursor export**: perform Steps 8b–11b to generate `.cursor/rules/nemp-memory.mdc`.
3. **Windsurf export**: perform Steps 8c–10c to generate `.windsurfrules`.
4. **CLAUDE.md sync**: generate and write the Nemp section of `CLAUDE.md`
   following `${CLAUDE_PLUGIN_ROOT}/shared/claude-md-sync.md`. Like
   `/nemp:export`, this is explicit and skips the `autoSync` check.

### Step 9d: Confirm to User

Display a combined summary:

```
✅ Nemp Pro — All exports complete

   AGENTS.md                         ./AGENTS.md             ~847 bytes
   .cursor/rules/nemp-memory.mdc     ./.cursor/rules/...     ~863 bytes
   .windsurfrules                    ./.windsurfrules        ~821 bytes
   CLAUDE.md                         ./CLAUDE.md             updated

   Memories exported: 12
   Extinct skipped:   2

💡 All AI tools are now in sync with .nemp/memories.json.
   Run /nemp-pro:export --all after any /nemp:save to refresh all targets.
```

---

## /nemp-pro:export --status

Check which export files exist and their last modified timestamps. Do not modify any files.

### Step 8e: Check File Existence and Timestamps

Run a combined existence and timestamp check:

```bash
ls -l AGENTS.md .cursor/rules/nemp-memory.mdc .windsurfrules 2>/dev/null
```

For each file, note whether it exists and extract its last-modified timestamp.

### Step 9e: Read Auto-Export Config (Optional)

Check whether `.nemp-pro/config.json` exists:

```bash
[ -f ".nemp-pro/config.json" ] && cat .nemp-pro/config.json || echo "NO_PRO_CONFIG"
```

If the file exists, read the `autoExport` settings to determine which targets are enabled.

### Step 10e: Display Status

```
Export Status

  AGENTS.md                        ✅ exists   Last updated: 2026-03-01 14:23
  .cursor/rules/nemp-memory.mdc    ❌ not found
  .windsurfrules                   ✅ exists   Last updated: 2026-03-01 14:23

Auto-export: Enabled → targets: codex, windsurf
```

If `.nemp-pro/config.json` does not exist or has no `autoExport` key:

```
Auto-export: Not configured
```

If all three files are missing:

```
No export files found. Run /nemp-pro:export --all to generate all targets.
```

---

## Example Interactions

### Example 1: Export to Codex CLI

User: `/nemp-pro:export --codex`

Given `.nemp/memories.json` with 7 active memories (2 facts, 2 preferences, 3 other):

```
✅ Exported 7 memories to AGENTS.md (Codex CLI)
   Path: ./AGENTS.md
   Size: ~650 bytes (~163 tokens)

💡 Codex CLI reads AGENTS.md automatically from repo root.
   Run /nemp-pro:export --codex after saving new memories.
```

Generated `AGENTS.md`:

```markdown
# Project Memory (powered by Nemp)
> Auto-generated. Do not edit manually. Source: .nemp/memories.json
> Last exported: 2026-03-02T09:15:00.000Z | Memories: 7 | Nemp Pro

## Facts
- project-name: Nemp Memory — Claude Code Plugin for persistent local memory
- version: 0.3.0

## Preferences
- favorite-language: TypeScript
- preferred-style: functional

## Other
- author: Sukin Shetty
- database: PostgreSQL
- package-manager: npm

---
To update: save memories with /nemp:save in Claude Code, then /nemp-pro:export --codex
To write back: add entries to .nemp/memories.json following existing format
```

---

### Example 2: Check Export Status

User: `/nemp-pro:export --status`

```
Export Status

  AGENTS.md                        ✅ exists   Last updated: 2026-03-02 09:15
  .cursor/rules/nemp-memory.mdc    ❌ not found
  .windsurfrules                   ✅ exists   Last updated: 2026-03-02 09:15

Auto-export: Enabled → targets: codex, windsurf
```

---

### Example 3: Export All Targets

User: `/nemp-pro:export --all`

Given 12 active memories (2 extinct skipped):

```
✅ Nemp Pro — All exports complete

   AGENTS.md                         ./AGENTS.md             ~1024 bytes
   .cursor/rules/nemp-memory.mdc     ./.cursor/rules/...      ~1051 bytes
   .windsurfrules                    ./.windsurfrules          ~998 bytes
   CLAUDE.md                         ./CLAUDE.md             updated

   Memories exported: 12
   Extinct skipped:   2

💡 All AI tools are now in sync with .nemp/memories.json.
   Run /nemp-pro:export --all after any /nemp:save to refresh all targets.
```

---

### Example 4: No memories.json Found

User: `/nemp-pro:export --codex`

```
❌ No Nemp memories found. Run /nemp:init first.

   To initialize: /nemp:init
   To save a memory: /nemp:save <key> <value>
```

---

## Error Handling

- **No .nemp/memories.json**: Show init prompt (see Step 2) and stop.
- **Empty memories after filtering extinct**: Export an empty file with only the header and footer lines. Inform user: `⚠️ All memories are extinct or no memories exist. Exported empty file.`
- **Write permission error**: Report the OS error and suggest checking file permissions.
- **Malformed memories.json (invalid JSON)**: Report: `❌ memories.json is not valid JSON. Check the file for syntax errors.` and stop.
- **Old flat-object format**: Handle transparently via the shared storage reference (Step 3).
- **.cursor/rules/ directory cannot be created**: Report error and suggest creating the directory manually.

## Implementation Notes

Extinct filtering, conditional group headings, case-insensitive sorting, the
token estimate, Write-tool-only file writes and the Cursor directory creation are
all specified in `${CLAUDE_PLUGIN_ROOT}/shared/provider-export.md`.

**CLAUDE.md sync in --all:** Follow `${CLAUDE_PLUGIN_ROOT}/shared/claude-md-sync.md` — only the `## Project Context (via Nemp Memory)` section is replaced, all other content is preserved.

## Related Commands

- `/nemp:export` — Export memories to CLAUDE.md (open-source, Claude Code only)
- `/nemp:save` — Save or update a memory
- `/nemp:init` — Auto-detect project stack and initialize memories
- `/nemp:list` — View all memory keys and values
- `/nemp:forget` — Remove a memory
- `/nemp:cortex` — Memory intelligence layer (manages vitality and extinct state)
- `/nemp-pro:auto-capture` — Toggle auto-capture of agent activity
- `/nemp-pro:activity` — View or manage the captured activity log
