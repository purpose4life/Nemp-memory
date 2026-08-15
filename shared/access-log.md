# Shared Reference: Access Log

Every read, write and delete is appended to `.nemp/access.log` for the audit
trail. Logging is mandatory and must never block the operation itself — if the
append fails, report it briefly and continue.

## Line Format

```
[<ISO-8601-UTC>] <OPERATION> <field>=<value> ...
```

Append with:

```bash
echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] <OPERATION> <fields>" >> .nemp/access.log
```

## Operations

| Operation | Written by | Fields |
|-----------|------------|--------|
| `WRITE` | `/nemp:save`, `/nemp:save-global` | `key`, `agent`, `chars` (length of the stored value) |
| `READ` | `/nemp:recall`, `/nemp:recall-global` | `key`, `agent`, `query` |
| `CONTEXT_READ` | `/nemp:context` | `agent`, `query`, `matched` (number of memories returned) |
| `DELETE` | `/nemp:forget` | `key`, `agent` |
| `INIT` | `/nemp:init` | `agent`, `memories_saved` |

`agent` is the value resolved in `${CLAUDE_PLUGIN_ROOT}/shared/storage.md`
("Agent Identity").

## Examples

```bash
echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] WRITE key=<key> agent=<agent_id> chars=<value_length>" >> .nemp/access.log
echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] READ key=<key> agent=${CLAUDE_AGENT_NAME:-main} query=<original-query>" >> .nemp/access.log
echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] CONTEXT_READ agent=${CLAUDE_AGENT_NAME:-main} query=<query> matched=<n>" >> .nemp/access.log
echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] DELETE key=<key> agent=${CLAUDE_AGENT_NAME:-main}" >> .nemp/access.log
echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] INIT agent=nemp-init memories_saved=<count>" >> .nemp/access.log
```
