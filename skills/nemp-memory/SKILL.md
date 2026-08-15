---

name: nemp-memory

description: Persistent local memory for AI agents. Use when starting a new session, when the user mentions remembering something, when you need project context, when making architecture decisions, or when working with other agents on the same project.

---



\# Nemp Memory — Persistent Local Memory for Claude Code



You have access to a local memory system stored in `.nemp/` in the project root. Use it to persist context across sessions so users never have to repeat themselves.



\## When to Use This Skill



\- \*\*Session start\*\*: Always check for existing memories by reading `.nemp/memories.json`

\- \*\*Architecture decisions\*\*: Save decisions so future sessions know why

\- \*\*Stack detection\*\*: On first use, auto-detect the project stack and save it

\- \*\*User preferences\*\*: Save coding style, conventions, patterns the user prefers

\- \*\*Agent coordination\*\*: When working with other agents, save context they'll need



\## Memory Storage Format



Memories are stored in `.nemp/memories.json` as an array of objects with keys: key, value, tags, timestamp, source, agent\_id.



\## How to Save a Memory



Read `.nemp/memories.json`, add or update the entry, write back. Rules:

\- Compress values: remove filler words, keep under 200 chars

\- Use descriptive keys: auth-provider, database, styling-framework

\- Tag appropriately: stack, architecture, convention, preference, api

\- Track agent\_id: use "main" for single agent or your agent name

\- Upsert: if key exists, update it



\## How to Recall Memories



Search `.nemp/memories.json` with keyword expansion:

\- auth -> authentication, login, session, jwt, token, oauth

\- database -> db, postgres, mysql, sqlite, mongo, prisma, drizzle

\- styling -> css, tailwind, sass, scss, styled-components, shadcn

\- testing -> test, jest, vitest, cypress, playwright, e2e

\- deploy -> deployment, docker, vercel, netlify, aws, ci, cd



\## Auto-Detection (First Session)



Scan package.json, requirements.txt, pyproject.toml, go.mod, Cargo.toml, tsconfig.json, docker-compose.yml, .env to auto-detect stack. Save each with source: "auto-detect" and agent\_id: "nemp-init".



\## Access Logging



Log every operation to `.nemp/access.log` with timestamp, operation, key, and agent.



\## Error Handling



Distinguish \*\*missing\*\* from \*\*broken\*\*. A file that does not exist is an empty state; a file that exists but cannot be read or parsed is an error.



\- \*\*Read failure or invalid JSON\*\*: STOP. Report the path and the reason. Never continue to a write — rewriting a store you could not read deletes every memory in it.

\- \*\*Missing file\*\*: safe to treat as empty and initialize.

\- \*\*Write failure\*\*: report the path and the OS error, and do not print a success message ("saved", "synced", "exported", "activated").

\- \*\*Partial success\*\*: name what succeeded and what failed. Never summarize a partially failed operation as complete.

\- \*\*Best-effort steps\*\* (access log append, `MEMORY.md` regeneration, auto-sync, auto-export): a failure here does not undo a completed memory write, but must still be surfaced as a warning alongside the result.

\- \*\*Skipped checks\*\* (e.g. a validator that is unavailable): report as skipped, never as passed.

\- Shell reads must not use `[ -f f ] && cat f || echo FALLBACK` — a failing `cat` takes the same branch as a missing file. Use an explicit `if [ ! -f f ]; then echo MISSING; else cat f || echo READ\_FAILED; fi`.



\## Critical Rules



1\. ALL data stays local. Never make network calls.

2\. Create `.nemp/` directory if it doesn't exist — and stop with an error if creating it fails.

3\. Always read before write to avoid overwriting other agents' memories. If the read fails, abort the write.

4\. Compress aggressively — keep values under 200 chars.

5\. Log every operation to `.nemp/access.log`, and warn if the append fails.

6\. Regenerate `.nemp/MEMORY.md` after every write/delete, reporting any failure to do so.

7\. Never report success for an operation that failed or was aborted.

