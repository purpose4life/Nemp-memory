# Shared Reference: Storage Locations

Applies to every command that reads or writes memories.

## Paths

| Scope | Memories file | Other files |
|-------|---------------|-------------|
| Project | `.nemp/memories.json` | `.nemp/config.json`, `.nemp/access.log`, `.nemp/MEMORY.md` |
| Global | `$HOME/.nemp/memories.json` | `$HOME/.nemp/config.json` |

## Scope Selection

- Commands with a `-global` suffix always use global storage.
- Every other write command defaults to **project** storage when the working
  directory is inside a git repository, and falls back to global storage
  otherwise.
- Read commands that are not `-global` load **both** files and merge them,
  ranking project memories above global ones.

## Read or Initialize

Project storage:

```bash
if [ -f ".nemp/memories.json" ]; then
  cat .nemp/memories.json
else
  mkdir -p .nemp && echo '{}' > .nemp/memories.json
fi
```

Global storage:

```bash
mkdir -p "$HOME/.nemp"
if [ -f "$HOME/.nemp/memories.json" ]; then
  cat "$HOME/.nemp/memories.json"
else
  echo '{"memories":[]}' > "$HOME/.nemp/memories.json"
  echo '{"memories":[]}'
fi
```

Read-only loads must tolerate a missing file — treat it as empty rather than
creating it:

```bash
[ -f ".nemp/memories.json" ] && cat .nemp/memories.json || echo "{}"
[ -f "$HOME/.nemp/memories.json" ] && cat "$HOME/.nemp/memories.json" || echo '{"memories":[]}'
```

## File Formats (Backward Compatibility)

`memories.json` may use either format. Readers must accept both.

**Array format:**

```json
{
  "memories": [
    {
      "key": "version",
      "value": "0.3.0",
      "created": "2026-02-26T16:00:00.000Z",
      "updated": "2026-02-26T16:00:00.000Z",
      "tags": ["auto-detected"],
      "type": "fact",
      "vitality": { "state": "active" }
    }
  ]
}
```

**Legacy flat-object format:**

```json
{
  "stack": { "value": "Next.js", "created": "...", "updated": "..." },
  "auth":  { "value": "NextAuth", "created": "...", "updated": "..." }
}
```

When the parsed JSON has no `memories` array, treat each top-level key as an
entry:

```
key      = the JSON key name
value    = entry.value
created  = entry.created
updated  = entry.updated
type     = entry.type (if present, else undefined)
vitality = entry.vitality (if present, else undefined)
```

Skip memories whose `vitality.state` is `"extinct"`; a missing `vitality` block
means the memory is active. If the file cannot be parsed as JSON, stop and
report:

```
❌ memories.json is not valid JSON. Check the file for syntax errors.
```

## Agent Identity

Every write records which agent produced it:

```bash
echo "${CLAUDE_AGENT_NAME:-main}"
```

Use that value as `agent_id`, falling back to `"main"`. `/nemp:init` uses the
fixed agent id `nemp-init`.

## Config

`.nemp/config.json` holds plugin configuration and is read before any CLAUDE.md
sync:

```bash
[ -f ".nemp/config.json" ] && cat .nemp/config.json
```

A missing config file means every optional behaviour (auto-sync, auto-capture,
auto-export) is disabled.
