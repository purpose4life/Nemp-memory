# Shared Reference: Memory Entry & Cortex Fields

Defines the shape of a stored memory, how its cortex fields are initialised, and
how they are preserved across updates.

## Base Entry

```json
{
  "key": "<user-provided-key>",
  "value": "<compressed-value>",
  "created": "<ISO-8601-timestamp>",
  "updated": "<ISO-8601-timestamp>",
  "agent_id": "<agent-name-or-main>",
  "projectPath": "<current-working-directory-or-null>",
  "tags": []
}
```

Global entries set `projectPath` to `null` and add `"scope": "global"`.

## Type Inference

If the user passed `--type <type>`, use it. Valid types: `fact`, `rule`,
`preference`, `procedure`, `decision`, `assumption`, `temporary`, `goal`,
`warning`, `error-pattern`, `hypothesis`.

Otherwise apply these rules, first match wins:

- Key contains "todo", "fix", "temp" → `temporary`
- Key contains "config", "setup" → `fact`
- Key contains "bug", "error", "issue" → `error-pattern`
- Key contains "goal", "milestone" → `goal`
- Value starts with "always", "never", "must" → `rule`
- Value starts with "try", "maybe", "consider" → `hypothesis`
- Default: `fact`

## Decay Rate by Type

| Type | Decay Rate |
|------|-----------|
| `fact` | 0.01/day |
| `rule` | 0.01/day |
| `preference` | 0.02/day |
| `procedure` | 0.02/day |
| `decision` | 0.03/day |
| `assumption` | 0.03/day |
| `temporary` | 0.08/day |
| `goal` | 0 (no decay while active) |
| `warning` | 0 (no decay) |
| `error-pattern` | 0.02/day |
| `hypothesis` | 0.06/day |

## Cortex Fields on a New Entry

Add alongside the base fields:

```json
{
  "type": "<inferred-type>",
  "confidence": {
    "score": 0.90,
    "source": "user-confirmed",
    "reason": "Manually saved by user"
  },
  "vitality": {
    "score": 50,
    "trend": "stable",
    "state": "active",
    "reads": 0,
    "last_read": null,
    "reads_7d": 0,
    "reads_30d": 0,
    "foresight_loads": 0,
    "foresight_skips": 0,
    "agent_references": 0,
    "update_count": 0,
    "correction_events": 0,
    "decay_rate": "<type-based-rate>"
  },
  "links": {
    "goals": [],
    "conflicts": [],
    "supersedes": null,
    "superseded_by": null,
    "causal": []
  }
}
```

## Pre-Cortex Defaults

A memory saved before cortex fields existed is backfilled the first time it is
read or updated:

- `type`: `"fact"`
- `confidence`: `{"score": 0.65, "source": "agent-inferred", "reason": "Pre-cortex memory"}`
- `vitality`: all counters `0`, `score`: 50, `state`: `"active"`, `trend`: `"stable"`, `last_read`: `null`, `decay_rate`: 0.01
- `links`: `{"goals": [], "conflicts": [], "supersedes": null, "superseded_by": null, "causal": []}`

## Updating an Existing Key

1. Increment `vitality.update_count` by 1.
2. Preserve all existing cortex fields (`type`, `confidence`, `vitality`, `links`).
3. Overwrite only `value`, `updated` and `agent_id`; keep `created`.
4. Backfill missing cortex fields using the pre-cortex defaults above.
