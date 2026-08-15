# Shared Reference: MEMORY.md Index

`.nemp/MEMORY.md` is a human-readable index of the project store. Regenerate it
after every write, delete or list.

```markdown
# Nemp Memory Index

> Auto-generated. Last updated: [YYYY-MM-DD HH:MM]

## Stored Memories

| Key | Preview | Agent | Updated |
|-----|---------|-------|---------|
| stack | Next.js 14 + TypeScript... | nemp-init | 2026-02-11 |
| database | PostgreSQL via Prisma | nemp-init | 2026-02-11 |

## Files

| File | Purpose |
|------|---------|
| `memories.json` | All stored memories (key-value pairs) |
| `access.log` | Read/write audit trail |
| `config.json` | Plugin configuration |
| `MEMORY.md` | This index file |
```

- `Preview` is the first 40 characters of the value.
- Sort rows by `updated`, most recent first.
- If no memories remain, keep the file with an empty "Stored Memories" table.
