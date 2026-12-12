# After the December review

The release candidate starts from 6f4e09a plus the local save and harbour changes. The owner requested push and Pages publication. This does not approve a change to F-03, official rankings or practice unlock policy.

## First release scope and checks

* The native runner must use a new directory per test. Exercise the real runner twice against an isolated QA project containing a fake default player file. Its bytes and directory contents must not change. Reject an absent or reused fixture path before scene setup.
* Verify version metadata before parsing. Preserve unversioned input and complete version 1 input. New snapshots need a check over the whole payload. Exercise truncation, modified bytes, malformed headers, future versions with bad tails, backup recovery and deliberate bookmark deletion through native reopen and disposable Web sessions. Never merge bookmarks.
* Validate restored feet against static support and collected powers. Save button size using the same transactional revision check as progress. Test a stale page whose first edit changes the button size.
* Keep the short-screen layout regression. Offer resume first, confirm explicit abandonment and leave fresh starts one tap away. Teach the first three jumps without changing distances. Provide an optional, bounded practice miss review with no write to official records.
* Verify the normal export separately from QA. Check the automated Pages run against the pushed SHA, then inspect public resources without playing against a real save. Physical device testing remains separate.

## What changed in this pass

* New writes use a v2 digest. Native and browser recovery keep a verified previous snapshot when a v1 fragment or a bad v2 digest is detected. A malformed or unknown version blocks writes even when later fields cannot be parsed. A v1 file cut only in optional sections can still be indistinguishable from an intentional omission. The loader never merges old bookmarks.
* Every gameplay suite now selects a new save directory before adding a game to the scene tree. A deliberately seeded QA file changed in the original stance test. Its SHA-256 stayed constant across the repaired full runs. There were no backup files beside the sentinel.
* The first physics frame makes the course queryable. Resume now requires the correct walkable fixed surface and consistent pickup history. Stale size edits can no longer bypass the generation check through localStorage.
* The browser presents the saved stop and height, requests confirmation for a new run, and shows three dismissible tips. A short-screen test covers 19 returning-player layouts. Reopening after graphics context loss now tests the exact saved rooftop button and a second playable jump.
* Practice keeps up to 121 samples over two seconds in memory. The optional top-down review compares the descending path with the target centre, including moving targets. Its launch estimate excludes steering, later boosts and collision responses. Replay never changes a run or writes a trace to the save.

## Local verification

Godot 4.7.2 ran 38 scripts or scenarios with 49 PASS lines. The two expected parser diagnostics are from the intentional malformed legacy fixture. All 35 touch tests passed. The WebKit QA export passed 10 groups including legacy, incomplete, future, stale preference, abandonment, lessons, practice review, graphics reload and failure injection. The standard export was checked separately. No physical iPhone or iPad was used. These checks do not establish independent engineering acceptance.
