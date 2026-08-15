# Shared Reference: Vitality Tracking & Scoring

Used by every command that returns memories to the user (`/nemp:recall`,
`/nemp:context`, and the Pro cortex commands).

## 1. Ensure Cortex Fields Exist

If a memory has no `vitality` block, initialise it with the pre-cortex defaults
in `${CLAUDE_PLUGIN_ROOT}/shared/cortex-fields.md` before touching counters.

## 2. Update Read Counters

For each memory actually returned to the user:

```
vitality.reads += 1
vitality.reads_7d += 1
vitality.reads_30d += 1
vitality.last_read = <current ISO-8601 timestamp>
```

## 3. Recalculate the Score

```
vitality = (
  (reads_7d × 15) +
  (reads_30d × 3) +
  (foresight_load_ratio × 20) +
  (agent_reference_ratio × 25) +
  (update_frequency × 10) +
  (goal_link_active × 15) -
  (correction_events × 10) -
  (days_since_last_read × decay_rate)
)
clamped to 0-100
```

Where:

- `foresight_load_ratio` = foresight_loads / (foresight_loads + foresight_skips), default 0 if both are 0
- `agent_reference_ratio` = agent_references / reads, default 0 if reads is 0
- `update_frequency` = update_count / max(1, days_since_created)
- `goal_link_active` = 1 if `links.goals` has any active goal, else 0

## 4. Derive the State

| Score | State |
|-------|-------|
| 80-100 | `"thriving"` |
| 50-79 | `"active"` |
| 20-49 | `"fading"` |
| 1-19 | `"dormant"` |
| 0 | `"extinct"` |

## 5. Persist

Write all updated memories back to the storage file in **one** write operation —
never one write per memory.
