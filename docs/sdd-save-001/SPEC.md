# SDD-SAVE-001 — Save integrity hardening

Scope is local OnlyJump implementation and verification. Audited and inspected HEAD is `6f4e09a467bfd0d52c2659440b88876f640ca6b1`; the initial worktree is clean. The immediately previous release schema comes from `7c159be`. Repo docs live under `docs/`, so this task's package lives together here.

## Storage and acknowledgement

The game builds a complete snapshot from the current save domains. State changes first in memory. Every queued snapshot remains dirty until its own storage acknowledgement. Coalescing may replace unsent snapshots with the newest snapshot, and acknowledgement of an older snapshot cannot acknowledge newer changes. Errors keep the latest snapshot pending. A bounded retry runs on deliberate save, retry, interruption, or controlled reload. Temporary or conflict sessions never submit further durable writes. Controlled graphics reload waits for acknowledgement, or for explicit consent to leave uncommitted changes. Interruptions still use the existing safe-foothold rules.

Native uses a checked same-directory candidate write, flush/readback, previous known-valid primary, and replacement. A transaction directory prevents concurrent replacements, and the freshly read expected state prevents stale writers from saving. An abandoned transaction directory fails closed. During recovery, a staged candidate is never loaded as current. A surviving transaction directory requires separate operator confirmation before removal. A local success means the file API acknowledged the replacement; platform power-loss guarantees are outside this contract.

Web uses a dedicated OnlyJump IndexedDB database with a current snapshot, recovery snapshot and generation. Read the pinned legacy `/userfs` IDBFS entry only if a new record does not exist. Do not mount writable IDBFS or alter the old namespace. Current and previous snapshots, any recovery copy, and the next generation are written in one read/write transaction. Compare the database generation inside that transaction. A stale session can keep playing temporarily and can reload to acquire the current generation. A suspension or close leaves no permanent writer lease. A legacy build already open at cutover can only write to its legacy namespace; the new snapshot is authoritative after the first new commit. Late changes from the legacy page are not reconciled with it.

IndexedDB transaction `complete` is the Web acknowledgement. Request strict durability and use supported browser defaults where the option is ignored or unsupported. An explicit temporary session skips both namespaces. Unavailable storage shows temporary mode; transaction error shows unsaved state and retry. Browser or OS termination before acknowledgement, storage eviction, site-data deletion and OS/power-loss durability are outside the promise. See the [IndexedDB transaction specification](https://www.w3.org/TR/IndexedDB/).

## Format versions 1 and 2

New snapshots have a `[save]` header with integer `version=2` and the SHA-256 of the exact UTF-8 ConfigFile payload after the first blank line. Complete v1 files are readable without a digest. Presence of unconditional v1 keys is checked before rotation. A parseable fragment cannot become the previous known-valid save. Unversioned files retain legacy field migration. Unsupported or malformed version metadata makes the source read-only. Whole-file corruption falls back to a valid previous snapshot if present. Confirm a separate copy of corrupt original bytes before replacement. If unreadable bytes cannot be preserved, fail closed. Within a parseable known schema, validate domains independently. Native retains an untouched recoverable previous snapshot, and Web retains the previous snapshot and separate original when recovery is needed.

| Section | Keys and validation |
| --- | --- |
| `run` | `best_height` is a finite nonnegative standing height. For legacy, preserve precedence of valid `best_height`, clamped integer `best_ledge`, and old `best` landmark conversion. `fastest_ascent` has a positive bounded centisecond summit split, positive bounded supported splits, and bounded nonnegative jump/fall counts. `practice_unlocks` masks supported section bits and can recover unlocks from valid official splits. `segment_ghost` carries version 1, a bounded ascent clock and finite strictly increasing samples from zero. `muted` is Boolean. |
| `practice` | `times` uses supported checkpoint IDs with positive bounded `fastest`, and `clean` either zero or a valid zero-fall time greater than or equal to `fastest`. Entries validate independently. |
| `controls` | `character` is a known costume ID, with Boolean `route_ring`, `landing_guide` and `segment_ghost`. |
| `display` | `art_style` is `normal` or `oil`. |
| `resume` | `foothold` keeps bookmark version 1, known non-summit ledge, finite bounded controls, a foot within 7.5 cm of walkable static support belonging to the named ledge after physics registration, clock, counters, checkpoint, picked abilities and consistent remaining power. Absent means deliberately cleared when in a committed current snapshot. `best_cs` is a bounded nonnegative resumed time. |
| `discovery` | `lost_property` is a nonnegative signed-64-bit integer. Missing or invalid defaults to 0. Bits 0, 1 and 2 identify the tram ticket, brass key and postcard. Unknown high bits are preserved. Presentation order is independent. |

The old Web preference `onlyjump.buttonSize` in localStorage is a read-only fallback. New choices use `controls/button_size` inside the revision-checked snapshot. Supported values remain `compact`, `standard`, and `large`. Explicit temporary launches use default button size. Temporary, unavailable, unsupported and stale Web sessions do not write that preference. The IndexedDB revision protocol protects the ascent snapshot.

New official completion writes after actual landing and before unrelated updates can split the outcome. The snapshot captures record/splits/counters, eligible ghost, height and removal of the bookmark together. Resumed and practice finish preserve their existing independent domains. Ties and slower official times still commit the deletion.

## Product decision awaiting owner approval

F-03 is separate from save correctness. Current eligibility remains fresh official only for new practice unlocks. Proposed resumed unlocks are pending. Practice cannot unlock sections. Keep existing official height, fastest-record and ghost policies. Verify existing behavior and leave the proposed acceptance case blocked until approved.
