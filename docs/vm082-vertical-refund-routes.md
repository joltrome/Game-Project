# VM-0.8.2 — Vertical Traversal & Refund Route Experiment

**Evidence (2026-11-26):** The founder found Double Jump more dynamic but
somewhat floaty, and could do nearly everything with Single Jump. Play still
felt static and repetitive. This is one qualitative review, not an adoption
or rejection decision.

**Hypothesis:** A ground option and an optional elevated route may give jumps
and landed cans a purpose. An extra jump may offer a different route or
recovery option; Single Jump may already be enough.

**Decision:** Test in one development-only Standard-based review scene. Do not
tune either impulse, change production Standard or Overload, or adopt Double
Jump from this implementation result. Historically, landed-can-required
routes were deferred because their reachability depends on moving, expiring
hazard geometry. The fixed starting support tests that idea without asking
the production ballistic planner to guarantee future terrain.

**Implementation result:** All four conditions use the original Standard
scene, player start, speeds, hazard rules/seeds, and one injected landed can
starting at x728. A/B run the existing coin director (including its normal
teaching offer); C/D replace its scheduled offers with an authored opening:
ground (568,552), approach (665,480), high (728,388). Each is one Refund,
scrolls left with the belt, and expires after 3.2 seconds if not collected.
No additional authored waves follow. The review shows live Refunds, accepted
air jumps, and elapsed survival time. Records are off in every condition.

Scripted real physics and pickups show the ground option is walkable, the
middle coin is collectible on the approach jump, and Single can land on the
moving can and jump to the high coin. Double can instead collect the middle
and high coins during one airborne sequence. The high point is above the
belt-only Single pickup envelope, not above the can-assisted envelope.

## Play

Serve the project build directory (or run the review scene in Godot with F6):

```sh
cd /Users/jeromenicholaz/Documents/GameProject/vending-machine-survival-starter
python3 -m http.server 8194 --bind 127.0.0.1 --directory builds
```

Open `http://127.0.0.1:8194/VM-0.8.2-VERTICAL-REFUND-REVIEW/index.html` and
click the game to focus. Press `1` A natural/Single, `2` B natural/Double,
`3` C authored/Single, `4` D authored/Double. Use Left/Right or A/D, Space
to jump, and R to restart the selected condition. Give A/B time for their
normal coin offers; in C/D, press R to repeat the short authored opening.
In C, try left for the safe coin on one attempt, then approach the can,
jump onto it and jump again on another. In D, try the same climb, then try a
second press near the first jump's apex to skip the intermediate landing.

Compare A/B first to re-establish how the jumps feel, then C/D on several
attempts; reverse C/D once to check practice effects. Note the choices you
actually made: left coin vs climb, whether you abandoned a pursuit, whether
Double saved a recovery or merely skipped useful terrain, perceived fairness,
and whether you retried without prompting.

## Limits

This compares a curated short opening with a natural stream, not equal offer
cadence or whole-run scores. The same hazard settings and seeds do not imply
identical events once the player or coin occupancy diverges. Authored placement
bypasses ballistic planning: it does not validate trajectory generation,
terrain availability later in a run, or player enjoyment. No performance
reprofile was needed for three ordinary pickups and one existing support.

The rejected Work scoreboard candidate (`30716ba`) was not touched. Its later
Number Punch study is separate. The suspected live Overload Refund HUD
inconsistency remains unverified and deferred; the review is Standard-based.

Build and captures: `builds/VM-0.8.2-VERTICAL-REFUND-REVIEW/` and
`builds/validation-vm082/` (local, ignored).

## Verification

- Focused review: 12 checks passed, including real condition/Retry keys,
  shared start/seed checks, real pickups and moving support, production
  defaults and record isolation. Full repository run: 55 scripts, no failures.
- Native headless review launch and single-threaded Web export succeeded.
  Local Chrome loaded the exported review, selected C and D, and produced
  1152×648 captures with no console errors or page exceptions.
- Native tools emitted macOS certificate and, in the export sandbox,
  editor-settings-save warnings. Headless teardown also reported retained
  objects/resources. These did not prevent the build, browser run or tests.
- Production gameplay scripts and assets were not edited. No merge or
  itch.io upload.
