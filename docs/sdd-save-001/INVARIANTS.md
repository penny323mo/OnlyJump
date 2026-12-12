# Save invariants

| ID | Required invariant |
| --- | --- |
| INV-01 | Successfully persisted collectible bits are monotonic across runs, practice, pause, reload and settings. |
| INV-02 | Collection is independent of foothold rollback. |
| INV-03 | Practice preserves collection, official time and height, resumed time and the original bookmark. |
| INV-04 | Each practice section preserves independent fastest and zero-fall minima. |
| INV-05 | Resume preserves the official time, splits, jumps and falls. |
| INV-06 | Neither resume nor practice replaces the official ghost. |
| INV-07 | A ghost's samples and ascent clock agree. A faster run without a trace preserves the fastest eligible ghost. |
| INV-08 | Committed abandonment and completion clear the original bookmark; stale writers cannot resurrect it. |
| INV-09 | Failed or pending saves are distinct from acknowledged saves. |
| INV-10 | Warm interruption freezes timer, movement, carrier and powers until deliberate input. |
| INV-11 | Cold recovery returns only to a last valid saved foothold. |
| INV-12 | Settings changes preserve all other valid domains. |
| INV-13 | Migration and interrupted writes preserve the last valid snapshot and corrupt originals. |
| INV-14 | Temporary sessions are isolated from persistent progress. |
