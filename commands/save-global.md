---
description: "Save a memory globally across all projects"
argument-hint: "<key> <value>"
---

# /nemp:save-global

Save a memory to global storage that persists across all projects.

## Usage
```
/nemp:save-global <key> <value>
```

## Arguments
- `key`: A unique identifier for this memory (use kebab-case, e.g., `preferred-editor`, `git-workflow`)
- `value`: The content to remember (string, can be multi-word)

## Instructions

When the user invokes `/nemp:save-global`, follow these steps:

### 1. Parse Arguments
Extract the key (first argument) and value (everything after the key).

### 2. Compress Value (Token Optimization)

Compress the value following `${CLAUDE_PLUGIN_ROOT}/shared/value-compression.md`.

### 3. Read or Initialize Global Storage

This command ALWAYS uses global storage (`~/.nemp/memories.json`), so the memory
is available in ALL projects. Create the directory and read (or initialize) the
file as described under "Global storage" in
`${CLAUDE_PLUGIN_ROOT}/shared/storage.md`.

### 4. Build the Memory Entry

Build the entry — base fields plus `"projectPath": null` and `"scope": "global"`,
the inferred `type` and its decay rate, and the initial `confidence`, `vitality`
and `links` blocks — as specified in
`${CLAUDE_PLUGIN_ROOT}/shared/cortex-fields.md`.

### 5. Update or Insert
- If a memory with the same key exists, UPDATE it following the "Updating an
  Existing Key" rules in `${CLAUDE_PLUGIN_ROOT}/shared/cortex-fields.md`
- If no memory with that key exists, INSERT the new entry with its cortex fields

### 6. Write Back to Storage
Write the updated memories array back to `~/.nemp/memories.json` using the Write tool.

### 7. Log the Write Operation

When a project store exists in the working directory (`.nemp/` is present),
append a `WRITE` entry as specified in
`${CLAUDE_PLUGIN_ROOT}/shared/access-log.md`. Never create `.nemp/` just to log.

### 8. Confirm to User
Tell the user:
- Memory saved globally: `<key>`
- Storage location: ~/.nemp/memories.json
- Total global memories: N

## Example

User: `/nemp:save-global preferred-editor VS Code with Vim keybindings and Monokai theme`

Response:
```
Memory saved globally: preferred-editor
  Value: "VS Code with Vim keybindings and Monokai theme"
  Location: ~/.nemp/memories.json (global)
  Total global memories: 3
```

## Error Handling
- If key is missing: Ask user to provide a key
- If value is missing: Ask user to provide a value
- If write fails: Report the error and suggest checking permissions
- If HOME directory cannot be determined: Report error and suggest using project-level save instead

## When to Use Global vs Project Memories

**Use global (`/nemp:save-global`) for:**
- Personal preferences (editor, theme, workflow)
- Cross-project standards (coding style, commit conventions)
- General knowledge that applies everywhere

**Use project (`/nemp:save`) for:**
- Project-specific architecture decisions
- API keys or connection strings (project-specific)
- Codebase-specific patterns
