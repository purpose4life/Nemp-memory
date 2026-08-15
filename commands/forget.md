---
description: "Delete a memory by key"
argument-hint: "<key> [--force]"
---

# /nemp:forget

Delete a memory by key.

## Usage
/nemp:forget <key>
/nemp:forget <key> --force   # Skip confirmation

## Arguments
- `key`: The exact key of the memory to delete

## Instructions

When the user invokes `/nemp:forget`, follow these steps:

### 1. Find the Memory

Load both storage locations as described in
`${CLAUDE_PLUGIN_ROOT}/shared/storage.md` and search them for the key.

### 2. Handle Not Found

If no memory with that key exists:
❌ Memory not found: "<key>"
Did you mean one of these?

auth-flow
auth-config
user-auth-prefs

Use /nemp:list to see all available keys.

### 3. Confirm Deletion (unless --force)

Show the memory content and ask for confirmation:
⚠️  Delete this memory?
Key: <key>
Value: "<full-value>"
Agent: <agent_id who wrote it>
Created: <date>
Source: project/global
Type 'yes' to confirm, or 'no' to cancel.

Use the AskUserQuestion tool with options:
- "Yes, delete it"
- "No, keep it"

### 4. Perform Deletion

If confirmed:
1. Read the appropriate memories.json file
2. Filter out the memory with the matching key
3. Write the updated array back to the file

### 5. Log the Delete Operation

Append a `DELETE` entry as specified in `${CLAUDE_PLUGIN_ROOT}/shared/access-log.md`.

### 6. Sync CLAUDE.md (REQUIRED)

**IMPORTANT: This step is MANDATORY. Always check and execute auto-sync if enabled.**

After deleting the memory, run the full procedure in
`${CLAUDE_PLUGIN_ROOT}/shared/claude-md-sync.md` against the remaining memories.
Set `syncPerformed = true` when a sync ran, for the confirmation message.

### 7. Update MEMORY.md Index

Regenerate `.nemp/MEMORY.md` from the remaining memories following
`${CLAUDE_PLUGIN_ROOT}/shared/memory-index.md`.

### 8. Confirm to User
✓ Memory deleted: <key>
Remaining memories: N
✓ MEMORY.md updated
✓ CLAUDE.md synced    ← only if auto-sync enabled

**If auto-sync is disabled or config doesn't exist:** Do not update CLAUDE.md, do not show the sync note.

### 7. Handle Multiple Matches

If the same key exists in BOTH project and global storage (rare):
⚠️  Found "<key>" in multiple locations:

Project (.nemp/memories.json)
Value: "<value>"
Global (~/.nemp/memories.json)
Value: "<value>"

Which would you like to delete?

Use AskUserQuestion with options:
- "Delete from project only"
- "Delete from global only"
- "Delete from both"
- "Cancel"

## Error Handling
- If key is missing: Ask user to provide a key
- If file read/write fails: Report error with details
- If user cancels: Acknowledge and do nothing

## Example

User: `/nemp:forget old-api-endpoint`
⚠️  Delete this memory?
Key: old-api-endpoint
Value: "The legacy API was at api.example.com/v1"
Created: 2024-01-05T08:00:00Z
Source: project (.nemp/memories.json)

User confirms →
Memory deleted: old-api-endpoint
Remaining memories: 4
CLAUDE.md updated     <-- only if auto-sync is enabled
