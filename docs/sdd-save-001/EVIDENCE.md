# Save integrity evidence

This is the historical pre-review evidence packet. The source pins and release decision below apply to that candidate only. See [the subsequent upgrade](UPGRADE.md) for the next pass.

## Initial verification

- Baseline and current HEAD at start `6f4e09a467bfd0d52c2659440b88876f640ca6b1`. `git status -sb` reported `main...origin/main`, and the diff from the audited commit was empty.
- `AGENTS.md` requires mounted Ext and External TMPDIR. The mount check passed, internal use was 77.6%, and exports/profiles/logs are in an isolated Ext batch.
- Editor `4.7.2.stable.official.ed1daf0bf`. Installed single-threaded release ZIP SHA-256 `d3ee2f08cef0cf3cf6678a6355a92a8db48ccdd35cbd2e8bfd5f0e8a0b4032a0`. Preset disables threads. Installed template uses IDBFS database `/userfs`, DB version 21 and store `FILE_DATA`. It invokes `FS.syncfs(false, callback)` asynchronously. Export exposes no save-transaction acknowledgement to the game. The boot availability probe does not observe write completion.
- `git show 7c159be:game/ascent.gd` confirms the immediately previous writer lacks save version and discovery fields. `.github/workflows/pages.yml` runs export, touch tests and 24 Godot scripts. Browser persistence is outside that baseline workflow.
- Prep commands used `git status -sb`, `git rev-parse HEAD`, `git diff --stat 6f4e09a467bfd0d52c2659440b88876f640ca6b1`, `Godot --version`, `shasum -a 256` of the ZIP, and `unzip -p … godot.js` to inspect template code. They succeeded.

## Reproduction and repair

| Finding | Executed baseline evidence | Implemented change and result |
| --- | --- | --- |
| F-01 | `retry` exit 1. A missing fixture directory prevents the write, and then creating it and interrupting leaves no saved settings. The template turns Emscripten file writes into asynchronous IDBFS sync without acknowledgement in the game. | `native_save.gd:33,55–125` stages verified bytes, preserves a previous file and archives corrupt originals. The Web backend in `web/save.js:77,148` acknowledges the completed transaction, keeps the dirty value on failure and retries on an event. `web/shell.html:281,696` reports state and protects controlled reload. Native `retry` and `fault` plus both exported Web fault cases passed. |
| F-02 | WebKit baseline, two booted tabs sharing the same IDBFS namespace. A gets the tram ticket and finishes, then B clicks mute. B replaces `lost_property=1`, `fastest_ascent`, the ghost and height with its settings-only snapshot. Baseline Web command exits 1. | `web/save.js:77–113` checks the generation inside the write transaction. The rejected page becomes temporary and must reload before it can write. A fresh writer can proceed after the other page closes. In the candidate both browsers additionally seed the original bookmark into A and B, verify A's completed-run deletion, and compare the entire agreed snapshot before and after B's stale write. Native tests exercise two concurrent game instances using the same slot. |
| F-03 | The official ranking branch also owns unlocks at baseline `game/ascent.gd:526–534`. No save defect assumed for current policy. | BLOCKED for proposed resumed unlock change. Native `policy` passes against the existing rules for fresh, resumed and practice modes. |
| F-04 | `legacy` exit 0; preserve existing landmark conversion. `invalid` exit 1 with GDScript string-to-bool error before valid values finish loading. | Parsing dispatch in `game/save_file.gd:8–48` and independent application at `game/ascent.gd:184–206`. Bounds for current/legacy height, official splits/counters, ghost, settings, practice and bookmarks. Native malformed/truncated, future-version, pre-collection, and repeated historical migration assertions passed. Both Web engines tested the older fixture, corrupt current recovery and a preserved unsupported snapshot. |
| F-05 | `completion` exit 1 after invoking the same summit landing handler and immediately reopening before the following physics-height branch. Old bookmark/record remains on disk in that window. Baseline normal gameplay may still save on the subsequent physics update. | `game/ascent.gd:575–588` builds and offers one final logical outcome from the landing event. The generation contains official record/splits/counters, height, eligible ghost and cleared bookmark. Native immediate reopen passes first, improved, slower, tied, faster-without-ghost and resumed outcomes. Practice coverage verifies independent selected records. Both browser engines traversed the genuine floor-contact signal for QA's summit landing. |
| F-06 | `identity` exit 1 when mask 0 with unknown bit 21 loses that bit during the old save round-trip. The source also couples bit positions to row order. | `game/lost_property.gd:5–14,50–72` uses the existing immutable permanent bit numbers in explicit item rows. All eight old masks, a hypothetical future ID and reordered presentation pass, with placements unchanged. |

Raw logs are in [evidence](evidence/). The original native RED probe is retained as [text](evidence/baseline-probe.gd.txt) for exact replay on a baseline copy. An initial cross-domain test fixture accidentally landed above its selected practice goal before the planned finish. It failed on both versions and was corrected to use a lower collectible before classifying it as regression coverage. Initial browser setup attempts also failed before any save assertions because the fixture was still in an export-excluded folder, the default Chromium binary was absent, and an early graphics test targeted controls behind the pause overlay. The verified commands use the fixture copied into the external export and the installed desktop Chrome executable.

## Reproduction commands

Set `REPO` to the OnlyJump checkout and `QA` to a new mounted-Ext batch. Follow the [project storage instructions](../../AGENTS.md) before using the commands. Native and all browser instances use isolated fixtures. The fixture script is copied as the scene script only for the QA exports. The stock Web smoke tests use the original scene and actual shipped input and persistence shell.

```sh
git status -sb
git rev-parse HEAD
git diff --check
node --check web/save.js
node --check tests/save_web.cjs
node --test tests/touch-controls.cjs
export GODOT_BIN="$GODOT_4_7_2_EXECUTABLE"

# A distinct native project name isolates built-in user:// paths for old tests.
cd "$QA/native"
"$GODOT_BIN" --headless --import --log-file "$QA/logs/native-import.engine"
bash scripts/test-native.sh "$QA/full-native-final"

# Replay the archived pre-fix script on git archive of the pinned baseline.
cp "$REPO/docs/sdd-save-001/evidence/baseline-probe.gd.txt" "$QA/baseline/tests/save_integrity.gd"
for case in legacy completion invalid identity retry; do
  "$GODOT_BIN" --headless --path "$QA/baseline" --fixed-fps 60 --quit-after 900     --log-file "$QA/logs/baseline-$case.engine" --script tests/save_integrity.gd     -- "$case" "$QA/baseline-native/$case"
done

# For each disposable QA copy ("baseline" and "candidate"), swap that copy's
# scene script, run the pinned exporter and serve it on loopback.
cp "$REPO/tests/save_web_fixture.gd" "$QA/candidate/game/"
sed 's@res://game/ascent.gd@res://game/save_web_fixture.gd@' "$REPO/game/summit.tscn" > "$QA/candidate/game/summit.tscn"
(cd "$QA/candidate" && ./scripts/export-web.sh)
python3 -m http.server 8880 --bind 127.0.0.1 --directory "$QA/candidate/build/web"

# With compatible Playwright provisioned locally; browser profiles stay on Ext.
export TMPDIR="$QA/browser"
export PLAYWRIGHT_LIB=/path/to/playwright
cd "$REPO"
OJ_BROWSER=webkit node tests/save_web.cjs http://127.0.0.1:8879/ baseline
OJ_BROWSER=webkit node tests/save_web.cjs http://127.0.0.1:8880/
OJ_BROWSER=chromium OJ_BROWSER_BIN='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'   OJ_PROFILE="$QA/browser/chromium-termination-final" node tests/save_web.cjs http://127.0.0.1:8880/
for suite in mobile-boot mobile-interruption startup iphone-duo; do
  node "tests/$suite.cjs" http://127.0.0.1:8881/
done
```

The baseline QA export is served on port 8879. The stock candidate is built from an unchanged main scene and served on port 8881. All are separate browser origins. Test scripts use fresh Playwright contexts; process termination uses a separately launched desktop Chromium with a disposable on-disk profile. No external production origin is involved.

## Results and acceptance gates

Current local HEAD remains `6f4e09a467bfd0d52c2659440b88876f640ca6b1`. The uncommitted implementation is identified by [the 19-file SHA-256 manifest](evidence/changed-files.sha256.txt), whose digest is `7c24d04851e1e98fec368b97e4d79bcbd67056cf7ead24a1e518db560c25cd1e`. The six task documents and their evidence attachments are omitted from that self-contained code manifest. [Export artifact checksums](evidence/web-pack.sha256.txt) distinguish the fixture exports and the stock candidate.

| Suite or probe | Result | Evidence |
| --- | --- | --- |
| Native baseline | Legacy exit 0. Completion, identity, malformed fields and write retry each exit 1. | `evidence/red-*.log.txt` |
| Exported baseline WebKit 27.2 | Exit 1 at the stale-writer save-state comparison. | [Stale writer RED](evidence/red-stale-webkit.log.txt) |
| All candidate native CI scripts and save scenarios | Exit 0. 24 existing scripts, ten new save scenarios, 45 PASS markers. The two exact parse diagnostics in the recovery fixture are expected and deliberately allowlisted. Any unexpected `ERROR` or `SCRIPT ERROR`, nonzero process status or missing expected marker fails the runner. | [Native output](evidence/native-final.log.txt) |
| Existing Node touch suite | Exit 0. 35/35. | [Touch output](evidence/touch.log.txt) |
| Exported Chromium 158.0.8127.108 | Exit 0. Five Web save scenario groups, plus SIGKILL/reopen against a disposable disk profile. Strict durability requested and reported. | [Chromium output](evidence/chromium-final.log.txt) |
| Exported desktop WebKit 27.2 | Exit 0. Five Web save scenario groups. Strict durability requested and reported. | [WebKit output](evidence/webkit-final.log.txt) |
| Stock export in WebKit | Mobile boot/context-loss/locked IDB, interruption, startup faults and ten responsive viewport cases, each script exit 0. | [Mobile boot](evidence/stock-mobile-boot.log.txt) · [Interruption](evidence/stock-mobile-interruption.log.txt) · [Startup](evidence/stock-startup.log.txt) · [Viewports](evidence/stock-iphone-duo.log.txt) |
| Real iPhone Safari | NOT_RUN. No attached iPhone was enumerated by `system_profiler SPUSBDataType`. `xcrun devicectl list devices` failed because `devicectl` is unavailable. Device Safari and mobile production persistence remain unverified. | Physical check is still required. |

Native verified height/time/ghost/bookmark/collection and settings using isolated files. The legacy fixture began with no collection, `best_height=13.7`, 60 s official / 65 s ghost / 72 s resumed best, three practice records and a cassette bookmark. On first Web commit the raw legacy input became the previous snapshot while the old IDBFS row stayed byte-for-byte identical. After resumed collection, mask 2 survived reload and the prior official/ghost values remained. Practice runs changed their own section records and the explicitly toggled ghost setting. An official fresh result cleared its bookmark. Stale-tab tests compared the entire winner snapshot before/after B's attempted settings save, with collection, ghost, official record and removed bookmark unchanged. Fault tests compare the prior revision and value immediately after each injected error, then wait for transaction acknowledgement before comparing the retry. In Chromium the OS signal was delivered after the next transaction's put request succeeded and before transaction completion, and reopening returned the exact previously acknowledged record.

| Gate | Status |
| --- | --- |
| G1 | TESTED — spec package, invariants, baseline, and scope recorded. |
| G2 | TESTED — findings reproduced or classified. F-03 decision remains pending. |
| G3 | TESTED — existing CI commands run locally, plus stock Web regressions. |
| G4 | TESTED — native persistence and injected failures. |
| G5 | TESTED — exported Web Chromium and desktop WebKit. Physical iPhone Safari remains NOT_RUN. |
| G6 | TESTED — unversioned, pre-collection, malformed, truncated and future-format recovery. |
| G7 | CODED — evidence package complete for independent review. Independent acceptance pending. |
| G8 | BLOCKED — owner release authorization absent. |

## Remaining limits

- A browser may terminate while a mutation is still in memory or in an unacknowledged transaction. Test coverage distinguishes that case from acknowledged application-level persistence. Browser storage eviction, site data deletion and device power loss are outside the demonstrated guarantees. WebKit process termination was NOT_RUN; the controlled SIGKILL was obtained in desktop Chromium.
- Recovery can use the last valid previous snapshot if current bytes are corrupt. A mutation stored only in the corrupt snapshot cannot be reconstructed from an older copy. Native checks the file operations it can observe. No platform power-loss experiment was run.
- Native transaction ownership is fail-closed after an abrupt exit leaving an orphaned `.lock` directory. Both current and previous can still be read; writes remain pending until the lock is resolved independently. The native writer protocol applies to instances of the hardened build. Older native binaries do not participate.
- Old browser tabs running the template's IDBFS writer can still alter the retained legacy copy. After the first new commit the versioned database is authoritative, and older tabs cannot overwrite it. Late changes in a legacy tab are not merged.
- F-03 remains an owner product decision. No release, production storage experiment, GitHub workflow dispatch or push was made. Recommendation is independent review and physical Safari coverage before asking for release authorization.
