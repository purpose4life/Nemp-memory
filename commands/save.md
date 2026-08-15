---
description: "Save a key-value memory entry to persistent storage"
argument-hint: "<key> <value>"
---

Save a memory to persistent storage.

## Usage
/nemp:save <key> <value>

## Arguments
- `key`: A unique identifier for this memory (use kebab-case, e.g., `user-prefers-bun`, `auth-flow-jwt`)
- `value`: The content to remember (string, can be multi-word)

## Instructions

When the user invokes `/nemp:save`, follow these steps:

### 1. Parse Arguments
Extract the key (first argument) and value (everything after the key).

### 2. Compress Value (Token Optimization)

Compress the value following `${CLAUDE_PLUGIN_ROOT}/shared/value-compression.md`.

### 3. Resolve Storage Location

Pick the scope and read (or initialize) the memories file as described in
`${CLAUDE_PLUGIN_ROOT}/shared/storage.md`. `/nemp:save` defaults to project
storage inside a git repository and global storage otherwise.

### 4. Detect Agent Identity

Resolve `agent_id` as described in `${CLAUDE_PLUGIN_ROOT}/shared/storage.md`
("Agent Identity").

### 5. Build the Memory Entry

Build the entry — base fields, inferred `type` and its decay rate, and the
initial `confidence`, `vitality` and `links` blocks — exactly as specified in
`${CLAUDE_PLUGIN_ROOT}/shared/cortex-fields.md`. Honour a `--type <type>` flag if
the user passed one.

### 6. Update or Insert
- If a memory with the same key exists, UPDATE it following the "Updating an
  Existing Key" rules in `${CLAUDE_PLUGIN_ROOT}/shared/cortex-fields.md`
- If no memory with that key exists, INSERT the new entry with its cortex fields

### 7. Write Back to Storage
Write the updated memories array back to the JSON file using the Write tool.

### 8. Log the Write Operation

Append a `WRITE` entry as specified in `${CLAUDE_PLUGIN_ROOT}/shared/access-log.md`.

### 8b. Contradiction Check

After logging, scan existing memories for key-family overlap to detect potential conflicts:

1. Extract the **key family** from the saved key: the first word(s) before the last hyphen segment. Example: `auth-provider` → family is `auth`, `db-connection-url` → family is `db-connection`.
2. Search all memories for keys that share the same first stem (first word before the first hyphen).
3. For each match, compare values for opposing language:
   - Different version numbers (e.g., "v1" vs "v2", "14" vs "16")
   - Different URLs or paths
   - Different tool/library names for the same purpose
   - Contradicting instructions ("always" vs "never", "use X" vs "use Y")
4. If a potential conflict is detected, append a warning to the output:
   ```
   ⚠️ Possible conflict with [other-key] — check /nemp:cortex resolve
   ```

Do NOT block the save. This is an informational warning only.

### 9. Sync CLAUDE.md (REQUIRED)

**IMPORTANT: This step is MANDATORY. Always check and execute auto-sync if enabled.**

Run the full procedure in `${CLAUDE_PLUGIN_ROOT}/shared/claude-md-sync.md` — it
covers the `autoSync` check, grouping, section generation and replacement. Set
`syncPerformed = true` when a sync ran, for the confirmation message.

### 10. Confirm to User

Tell the user:
- ✓ Memory saved: `<key>`
- Type: `<type>` | Confidence: `<confidence-score>`
- Agent: `<agent_id>`
- Storage location: project/global
- Total memories: N
- If syncPerformed: `✓ CLAUDE.md synced`

## Example

User: `/nemp:save user-prefers-bun User prefers Bun over npm for package management`

**Response (with auto-sync enabled):**
✓ Memory saved: user-prefers-bun
Value: "Bun over npm for package management"
Type: preference | Confidence: 0.90
Agent: main
Location: .nemp/memories.json (project)
Total memories: 5
✓ CLAUDE.md synced

**Response (without auto-sync):**
✓ Memory saved: user-prefers-bun
Value: "Bun over npm for package management"
Type: preference | Confidence: 0.90
Agent: main
Location: .nemp/memories.json (project)
Total memories: 5

## Error Handling
- If key is missing: Ask user to provide a key
- If value is missing: Ask user to provide a value
- If write fails: Report the error and suggest checking permissions
- If auto-sync fails: Report briefly but don't fail the save operation
