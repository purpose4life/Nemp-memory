---
description: "Two-way sync between Nemp Memory and CLAUDE.md"
argument-hint: "[--import-only | --export-only | --check]"
---

# /nemp:sync

Two-way bridge between Nemp Memory and CLAUDE.md. Import user-written context from CLAUDE.md into Nemp, detect conflicts with actual project state, and update the Nemp section.

## Usage
```
/nemp:sync              # Full two-way sync
/nemp:sync --import-only # Only read from CLAUDE.md into Nemp, don't write back
/nemp:sync --export-only # Same as /nemp:export
/nemp:sync --check       # Only detect conflicts, don't change anything
```

## Arguments
- `--import-only` (optional): Only import from CLAUDE.md to Nemp memories, skip export
- `--export-only` (optional): Only export Nemp memories to CLAUDE.md (same as /nemp:export)
- `--check` (optional): Dry run - detect conflicts without making any changes

## Instructions

When the user invokes `/nemp:sync`, follow these steps:

### Step 1: Parse Arguments

Extract the mode from arguments:
- No arguments → full sync (import + conflict check + export)
- `--import-only` → only import from CLAUDE.md
- `--export-only` → only export to CLAUDE.md
- `--check` → only detect conflicts, no changes

### Step 2: Read CLAUDE.md

Check if CLAUDE.md exists and read its contents:

```bash
if [ ! -f "CLAUDE.md" ]; then
  echo "CLAUDE_MD_NOT_FOUND"
else
  cat CLAUDE.md || echo "CLAUDE_MD_READ_FAILED"
fi
```

If `CLAUDE_MD_READ_FAILED` is printed, CLAUDE.md exists but could not be read. **STOP** and report:

```
❌ CLAUDE.md exists but could not be read (<reason>).

Sync aborted so nothing is overwritten. Check file permissions and retry.
```

Do not fall through to the "no CLAUDE.md" path — continuing would rewrite CLAUDE.md from memories and destroy the user's hand-written content.

If CLAUDE.md doesn't exist:
```
⚠️ No CLAUDE.md found.

Nothing to import. You can:
  /nemp:export     - Create CLAUDE.md from Nemp memories
  /nemp:init       - Auto-detect project stack first
```

### Step 3: Parse CLAUDE.md Content

Split CLAUDE.md into two parts:

**Nemp Section (SKIP):**
- Starts with: `## Project Context (via Nemp Memory)`
- Ends at: next `## ` heading, or `---` on its own line, or end of file
- This is Nemp's own output — do NOT re-import it

**User Content (IMPORT):**
- Everything OUTSIDE the Nemp section
- This includes manually written context, rules, preferences, architecture notes

### Step 4: Extract Importable Context

Scan the user content for importable information. Look for patterns like:

| Pattern | Memory Key |
|---------|------------|
| "Tech stack:", "Stack:", "We use" | `stack` |
| "Framework:", "Built with" | `framework` |
| "Database:", "DB:", "ORM:" | `database` |
| "Auth:", "Authentication:" | `auth` |
| "Styling:", "CSS:", "UI:" | `styling` |
| "Testing:", "Tests:" | `testing` |
| "Package manager:", "Use npm/pnpm/yarn/bun" | `package-manager` |
| "Architecture:", "Structure:" | `architecture` |
| "Rules:", "Conventions:", "Preferences:" | `conventions` |
| "API:", "Endpoints:" | `api` |
| Bullet points under headings | Extract as relevant memory |

**Parsing strategies:**
1. Look for markdown headings (`##`, `###`) and extract content under them
2. Look for bold labels (`**key:**`) followed by values
3. Look for bullet lists that describe project aspects
4. Look for code blocks with configuration hints

### Step 5: Load Existing Nemp Memories

```bash
if [ ! -f ".nemp/memories.json" ]; then
  echo "MEMORIES_MISSING"
else
  cat .nemp/memories.json || echo "MEMORIES_READ_FAILED"
fi
```

- `MEMORIES_MISSING` → start from an empty memory set (this is the only case where empty is correct).
- `MEMORIES_READ_FAILED`, or contents that are not valid JSON → **STOP** the sync and report the reason. Never treat an unreadable or malformed memories file as empty: the later steps write this file back and would erase every stored memory.

### Step 6: Import New Memories

For each piece of context extracted from CLAUDE.md:

1. **Check for duplicates**: If a memory with the same key already exists in `.nemp/memories.json`, SKIP it
2. **Create new memory**: If the key doesn't exist, create it with:
   ```json
   {
     "key": "<extracted-key>",
     "value": "<extracted-value>",
     "created": "<ISO-8601-timestamp>",
     "updated": "<ISO-8601-timestamp>",
     "tags": ["from-claude-md"],
     "source": "CLAUDE.md"
   }
   ```

Track what was imported for the summary.

### Step 7: Read Project Config Files

Scan the actual project state by reading configuration files:

```bash
# Check for package.json (an unreadable file is not the same as an absent one)
if [ ! -f "package.json" ]; then
  echo "PACKAGE_JSON_MISSING"
else
  cat package.json || echo "PACKAGE_JSON_READ_FAILED"
fi

# Check for tsconfig
[ -f "tsconfig.json" ] && echo "TYPESCRIPT: true"

# Check for common configs
[ -f "next.config.js" ] || [ -f "next.config.mjs" ] || [ -f "next.config.ts" ] && echo "NEXTJS: true"
[ -f "vite.config.ts" ] || [ -f "vite.config.js" ] && echo "VITE: true"
[ -f "tailwind.config.js" ] || [ -f "tailwind.config.ts" ] && echo "TAILWIND: true"
```

On `PACKAGE_JSON_READ_FAILED` (or unparseable JSON), report `⚠️ package.json could not be read (<reason>) — stack detection incomplete` and do not present the detected stack as authoritative. Never report an unreadable package.json as "no package.json detected".

Extract actual values from package.json:
- `dependencies` and `devDependencies` for frameworks, ORMs, auth libraries
- `name` for project name
- `scripts` for available commands

### Step 8: Detect Conflicts

Compare three sources for conflicts:
1. **CLAUDE.md content** (user-written)
2. **Nemp memories** (stored in .nemp/memories.json)
3. **Actual project state** (from package.json, config files)

**Conflict detection rules:**

| Check | Conflict Example |
|-------|------------------|
| ORM mismatch | CLAUDE.md says "Prisma" but package.json has `drizzle-orm` |
| Framework mismatch | Memory says "React 18" but package.json has `react: ^19.0.0` |
| Auth mismatch | CLAUDE.md says "Clerk" but package.json has `next-auth` |
| Database mismatch | Memory says "MongoDB" but dependencies show `pg` |
| Package manager mismatch | CLAUDE.md says "yarn" but `pnpm-lock.yaml` exists |
| Styling mismatch | Memory says "styled-components" but `tailwindcss` is installed |

**Conflict output format:**
```
⚠️ Conflicts Detected

┌─────────────────────────────────────────────────────────────┐
│ CONFLICT 1: Database/ORM                                    │
├─────────────────────────────────────────────────────────────┤
│ CLAUDE.md says:     Prisma ORM                              │
│ package.json shows: drizzle-orm ^0.30.0                     │
│                                                             │
│ Action needed: Update CLAUDE.md or Nemp memory              │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│ CONFLICT 2: React Version                                   │
├─────────────────────────────────────────────────────────────┤
│ Nemp memory says:   React 18                                │
│ package.json shows: react ^19.0.0                           │
│                                                             │
│ Action needed: Run /nemp:save framework to update           │
└─────────────────────────────────────────────────────────────┘
```

**IMPORTANT:** Do NOT auto-resolve conflicts. List them and let the user decide.

### Step 9: Handle --check Flag

If `--check` flag is provided:
- Show conflicts detected
- Show what WOULD be imported (without importing)
- Show what WOULD be exported (without exporting)
- Exit without making any changes

```
🔍 Sync Check (dry run)

Would import from CLAUDE.md:
  • architecture: "Monorepo with Turborepo"
  • conventions: "Use server components by default"

Would skip (already in Nemp):
  • stack
  • database

Conflicts detected: 2
  • Database: CLAUDE.md says Prisma, package.json shows Drizzle
  • React: Memory says 18, package.json shows 19

No changes made. Run /nemp:sync to apply.
```

### Step 10: Handle --import-only Flag

If `--import-only` flag is provided:
- Import new memories from CLAUDE.md
- Skip conflict detection (or show as warnings)
- Do NOT update CLAUDE.md
- Save memories to `.nemp/memories.json`

### Step 11: Handle --export-only Flag

If `--export-only` flag is provided:
- Skip import step
- Skip conflict detection
- Export current Nemp memories to CLAUDE.md
- Same behavior as `/nemp:export`

### Step 12: Update CLAUDE.md (Full Sync)

After handling imports and showing conflicts, update the Nemp section in CLAUDE.md:

1. **Preserve user content**: Keep everything outside the Nemp section exactly as-is
2. **Find Nemp section**: Look for `## Project Context (via Nemp Memory)`
3. **Replace Nemp section**: Generate new content from current memories
4. **Write back**: Save the updated CLAUDE.md

**Generated Nemp section format:**
```markdown
## Project Context (via Nemp Memory)

> Auto-generated by Nemp Memory. Last updated: [YYYY-MM-DD HH:MM]

### Tech Stack

| Key | Value |
|-----|-------|
| **stack** | Next.js 15, TypeScript, Drizzle, PostgreSQL |
| **framework** | Next.js 15 with App Router |
| **database** | Drizzle ORM with PostgreSQL |

### Preferences

| Key | Value |
|-----|-------|
| **styling** | Tailwind CSS v4 |
| **package-manager** | pnpm |

### Imported from CLAUDE.md

| Key | Value |
|-----|-------|
| **architecture** | Monorepo with Turborepo |
| **conventions** | Use server components by default |

---
```

Group memories by:
- **Tech Stack**: `stack`, `framework`, `database`, `auth`, `styling`, `testing`
- **Preferences**: `package-manager`, `conventions`, `preferences`
- **Imported from CLAUDE.md**: memories with tag `from-claude-md`
- **Other**: everything else

### Step 13: Write Updated Memories

Save the updated memories to `.nemp/memories.json`:

```bash
mkdir -p .nemp || echo "NEMP_DIR_CREATE_FAILED"
```

If `NEMP_DIR_CREATE_FAILED` is printed, **STOP** and report that `.nemp/` could not be created (check permissions) — do not report a successful sync.

Use the Write tool to save the JSON file. If the write fails, report the error and state explicitly that memories were NOT saved.

### Step 14: Show Summary

Display a complete summary:

```
✅ Nemp Sync Complete

┌─────────────────────────────────────────────────────────────┐
│ SUMMARY                                                     │
├─────────────────────────────────────────────────────────────┤
│ Memories imported from CLAUDE.md:  3                        │
│   • architecture                                            │
│   • conventions                                             │
│   • api-style                                               │
│                                                             │
│ Skipped (already exists):          2                        │
│   • stack                                                   │
│   • database                                                │
│                                                             │
│ Conflicts detected:                1                        │
│   ⚠️ React version mismatch (see above)                     │
│                                                             │
│ CLAUDE.md updated:                 Yes                      │
│ Total memories:                    8                        │
└─────────────────────────────────────────────────────────────┘

💡 Tips:
  • Fix conflicts with: /nemp:save <key> <correct-value>
  • View all memories: /nemp:list
  • Re-run after fixes: /nemp:sync --check
```

## Examples

### Example 1: Full Sync

User: `/nemp:sync`

Given CLAUDE.md:
```markdown
# My Project

## Architecture
We use a monorepo structure with Turborepo.
API routes follow REST conventions.

## Project Context (via Nemp Memory)
> Auto-generated by Nemp Memory. Last updated: 2024-01-15

| Key | Value |
|-----|-------|
| **stack** | Next.js 14, TypeScript, Prisma |

---

## Notes
Remember to run migrations before starting.
```

And package.json shows `drizzle-orm` instead of `prisma`.

Response:
```
🔄 Syncing Nemp Memory with CLAUDE.md...

📥 Importing from CLAUDE.md:
  ✓ architecture: "Monorepo structure with Turborepo"
  ✓ api-style: "REST conventions"
  ○ Skipped Nemp section (auto-generated)

⚠️ Conflicts Detected

┌─────────────────────────────────────────────────────────────┐
│ CONFLICT: Database/ORM                                      │
├─────────────────────────────────────────────────────────────┤
│ Nemp memory says:   Prisma                                  │
│ package.json shows: drizzle-orm                             │
│                                                             │
│ Fix with: /nemp:save database Drizzle ORM                   │
└─────────────────────────────────────────────────────────────┘

📤 Updated CLAUDE.md with latest memories

✅ Sync Complete
   Imported: 2 | Conflicts: 1 | Total memories: 5
```

### Example 2: Check Only

User: `/nemp:sync --check`

```
🔍 Sync Check (dry run)

Would import from CLAUDE.md:
  • architecture: "Monorepo with Turborepo"

Conflicts detected: 1
  ⚠️ ORM: Memory says "Prisma", package.json shows "drizzle-orm"

No changes made.
```

### Example 3: Import Only

User: `/nemp:sync --import-only`

```
📥 Importing from CLAUDE.md...

Imported:
  ✓ architecture: "Monorepo with Turborepo"
  ✓ api-conventions: "REST with versioning"

Skipped (already exists):
  ○ stack

✅ Import complete. 2 new memories saved.

Note: CLAUDE.md was not modified.
Run /nemp:sync to update CLAUDE.md with all memories.
```

## Error Handling

Every failure must be reported with its cause. A partially completed sync must never be summarized as `✅ Sync Complete`.

- **No CLAUDE.md**: Prompt to create one with `/nemp:export`
- **CLAUDE.md unreadable**: Abort — do not regenerate it from memories
- **No memories.json**: Initialize empty memories
- **memories.json unreadable or invalid JSON**: Abort before any write; report the reason (and line number when the parser gives one). Never substitute an empty memory set.
- **Parse errors**: Report the specific issue and line number if possible
- **Write permission**: Report error, name the file that failed, and state which parts of the sync did not happen
- **Empty user content**: Inform user there's nothing to import outside Nemp section

## Conflict Resolution Tips

After detecting conflicts, suggest specific commands:

```
💡 To resolve conflicts:

  Database mismatch:
    /nemp:save database Drizzle ORM with PostgreSQL

  Framework version:
    /nemp:save framework Next.js 15 with App Router

  Then re-run:
    /nemp:sync --check
```

## Related Commands

- `/nemp:export` - Export memories to CLAUDE.md (same as --export-only)
- `/nemp:init` - Auto-detect project stack
- `/nemp:save` - Manually save a memory
- `/nemp:list` - View all memories
- `/nemp:recall` - Recall a specific memory
