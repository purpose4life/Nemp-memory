# Shared Command References

Procedures that more than one Nemp command needs live here, so a rule is written
once and every command behaves the same way.

| Reference | Owns |
|-----------|------|
| `storage.md` | Storage paths, scope selection, read-or-initialize, agent identity |
| `access-log.md` | `.nemp/access.log` line format and operation names |
| `value-compression.md` | Value compression rules applied before every write |
| `cortex-fields.md` | Memory entry schema, type inference, cortex field initialization and preservation |
| `vitality-scoring.md` | Vitality counters, score formula, state thresholds |
| `claude-md-sync.md` | `autoSync` check, memory grouping, CLAUDE.md section generation and replacement |
| `memory-index.md` | `.nemp/MEMORY.md` index format |
| `search-strategy.md` | Recall search phases and ranking |
| `provider-export.md` | Codex / Cursor / Windsurf export grouping and file formats |

## Usage from a command

Commands reference a shared file instead of restating it:

```markdown
### 3. Log the Write Operation

Append a `WRITE` entry following `${CLAUDE_PLUGIN_ROOT}/shared/access-log.md`.
```

Read the referenced file with the Read tool when its details are needed —
`${CLAUDE_PLUGIN_ROOT}` resolves to the installed plugin directory.

## Changing behaviour

Edit the shared reference, not the commands. If a command genuinely needs to
deviate, keep the reference as the baseline and state only the delta in the
command file.
