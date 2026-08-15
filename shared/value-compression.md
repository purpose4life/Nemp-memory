# Shared Reference: Value Compression

**Always compress a value before storing it** to minimise token usage. Applies
to `/nemp:save`, `/nemp:save-global`, `/nemp:init` and any command that drafts a
memory value.

## Rules

- Remove filler words: "basically", "essentially", "the thing is", "it's worth noting".
- Remove redundant phrases: "in order to" → "to", "due to the fact that" → "because".
- Collapse whitespace and trim.
- Keep under 200 characters when possible — summarise longer values to their
  essential facts. Auto-detected values from `/nemp:init` stay under 100
  characters.
- Preserve all technical terms, file paths, package names and version numbers
  exactly.

## Examples

```
BEFORE: "We decided to use NextAuth.js for authentication because it integrates well with Next.js and supports multiple providers including Google and GitHub OAuth"
AFTER:  "NextAuth.js auth with Google + GitHub OAuth providers"

BEFORE: "The database is PostgreSQL and we access it through the Prisma ORM which handles all our migrations and schema management"
AFTER:  "PostgreSQL via Prisma ORM (migrations + schema)"

BEFORE: "We are using Next.js version 14 with TypeScript"
AFTER:  "Next.js 14 + TypeScript"
```
