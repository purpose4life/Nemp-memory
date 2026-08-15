# Shared Reference: Memory Search Strategy

Ranking used by `/nemp:recall` and `/nemp:recall-global`. Run the phases in
order and stop at the first that produces results.

**Phase 1: Exact Key Match**
- Look for a memory where `key` exactly matches the query
- If found, return immediately

**Phase 2: Partial Key Match**
- Look for memories where the key CONTAINS the query (case-insensitive)
- Example: query "bun" matches key "user-prefers-bun"

**Phase 3: Value Search**
- Search the `value` field for the query terms (case-insensitive)
- Rank by number of matching words

**Phase 4: Fuzzy/Semantic Match (Basic)**
- If no matches found, look for semantically related terms
- Example: "package manager" might match "npm", "bun", "yarn" mentions
- This is basic keyword expansion for now; semantic embeddings come later

When both scopes are searched, project memories rank above global ones.
`/nemp:context` replaces Phase 4 with its own keyword expansion table.
