# Issue register

Baseline `6f4e09a467bfd0d52c2659440b88876f640ca6b1` was present with a clean tree.

| Finding | Severity | Baseline seam | Status at specification |
| --- | --- | --- | --- |
| F-01 | P1 | `game/ascent.gd:202–220,624–633`; `web/shell.html:675–729` | IN_PROGRESS — reproduce ignored write result and verify exported template. |
| F-02 | P1 | `game/ascent.gd:202–249`; `web/shell.html:678–700` | IN_PROGRESS — reproduce independent game contexts sharing storage. |
| F-03 | P2 | `game/ascent.gd:526–534,611–629` | BLOCKED — current policy confirmed in code; proposal requires owner approval. |
| F-04 | P2 | `game/ascent.gd:155–185`; bookmark, summit, ghost and practice validators | IN_PROGRESS — reproduce per-field type failure, whole-file corruption and future schema rewrite. |
| F-05 | P2 | `game/ascent.gd:554–575,607–617` | IN_PROGRESS — inspect actual floor update ordering and reopen at completion event. |
| F-06 | P3 | `game/lost_property.gd:5–12,46–64` | IN_PROGRESS — reproduce discarded unknown mask bits and decouple display order. |

## Implementation disposition

| Finding | Final local status | Evidence |
| --- | --- | --- |
| F-01 | TESTED | Native staged transaction plus checked acknowledgement, Web transaction completion and event-driven retry. R09, R11, R14. |
| F-02 | TESTED | Conflicting native update and actual same-origin Web tabs reproduced and rejected. R10. |
| F-03 | BLOCKED | Proposed resumed unlock behavior awaits owner approval; existing policy verified independently. R05. |
| F-04 | TESTED | Historical migration, isolated domain validation, previous snapshot recovery, and future-schema protection. R01, R02, R03, R04, R06, R12. |
| F-05 | TESTED | Immediate native reopen and exported browser finish prove the completion snapshot. R07. |
| F-06 | TESTED | Eight original masks and unknown-bit/reorder fixtures pass. R13. |

See [evidence](EVIDENCE.md) for save comparisons, baseline lines, repair locations, logs and open platform limits.
