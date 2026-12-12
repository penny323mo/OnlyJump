# Save regression matrix

| ID | Acceptance evidence | Platform |
| --- | --- | --- |
| R01 | Old `best` and `best_ledge`, settings, two save/reopens | Native |
| R02 | Pre-collection snapshot with all historical fields, absent collection | Native and Web migration |
| R03 | Collection, settings, pause, practice, resume and restart with exact unaffected data | Native |
| R04 | Resumed collection, interruption, durable permanent bits and rollback to safe position | Native and Web |
| R05 | Existing fresh/resumed/practice policy; proposed change only after approval | Native |
| R06 | Each practice section; fall, retry, finish, ghost preference and saved independent domains | Native |
| R07 | Immediate reopen after first, faster, slower, tied, eligible/no-trace, resumed and practice completion | Native |
| R08 | Repeated warm interruption across standing, airborne, hanging and moving carrier | Native and browser |
| R09 | Acknowledged and pending Web writes across reload, graphics reload, background, closure and process termination | Exported Web |
| R10 | Two same-origin tabs; stale settings, record and bookmark protection; handover | Exported Web |
| R11 | Faults before/while writing/committing; last good save, UI status and bounded retry | Native and exported Web |
| R12 | Malformed domains, masks, nonfinite values, future version and truncated originals | Native and Web recovery |
| R13 | Original masks 0–7, reordered presentation and additional identifiers | Native |
| R14 | Normal, lightweight, explicit temporary, blocked IndexedDB and runtime errors | Exported Web |

Run the existing Pages test list unchanged in coverage, including lost property, practice/ghost, foley/net/resume, records and interruptions. Keep separate status for Chromium, WebKit and physical iPhone Safari. Browser profiles and native saves are disposable on Ext.

## Final scenario results

| ID | Status | Outcome |
| --- | --- | --- |
| R01 | TESTED | Native legacy height and landmark fixtures, preserved settings and two reopens after saving. |
| R02 | TESTED | Native and both Web engines checked the actual pre-collection format. Its missing collectible field begins at zero. |
| R03 | TESTED | Native checked the five groups together using unaffected-field equality through collect, pause, settings, practice, resume and restart. |
| R04 | TESTED | Native compared the exact last safe bookmark after airborne interruption and verified official/ghost equality. Chromium and WebKit also preserved resumed collection across reload. |
| R05 | TESTED / BLOCKED | Fresh/current resumed/practice behavior verified. The proposed change is blocked on explicit owner approval. |
| R06 | TESTED | All three practice sections visited a collectible, fell, retried, toggled the ghost setting, finished and reopened. Separate existing regression checks zero-fall records independently. |
| R07 | TESTED | Native first, faster, tied, slower, improved eligible ghost, faster with no trace and resumed outcomes reopened immediately. Cross-domain test covers practice finish isolation. |
| R08 | TESTED | Native standing, airborne, actual hanging grip and moving lift. Stock WebKit verified warm mobile input interruption and deliberate resumption. |
| R09 | TESTED / NOT_RUN | Both exported browsers verified acknowledgement, immediate reload, controlled graphics reload, focus interruption and tab close/reopen. Chromium additionally passed real process termination during an in-flight transaction. Physical Safari and WebKit process termination were not run. |
| R10 | TESTED | Baseline failed after B overwrote A. Both candidate browsers rejected stale B and allowed handover after reload, preserving complete winner state and bookmark deletion. |
| R11 | TESTED | Native missing path and injected permission/partial-stage/publish failures. Both browsers tested transaction creation failure, failed request and aborted commit. Retry preserved the dirty mutation. |
| R12 | TESTED | Invalid masks, settings, splits, times, ghost and bookmark. Native and both exported browsers verified separate corrupt original, previous recovery and unaltered future data. |
| R13 | TESTED | All eight old masks, explicit hypothetical bit 21 and reordered display. |
| R14 | TESTED / NOT_RUN | Exported desktop Chromium/WebKit verified standard, lightweight, explicit temporary and unavailable storage. Stock WebKit also verified an actually blocked legacy IndexedDB upgrade. Physical Safari not run. |
