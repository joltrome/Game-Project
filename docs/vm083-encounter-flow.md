# VM-0.8.3 — Encounter Flow & Arcade Pacing Experiment

**Evidence.** Founder and Startup Lab report that expanded traversal options
did not make consecutive challenges feel connected. Single preserves terrain
decisions; Double can bypass them. Earlier Overload work also showed that
configured pacing is not evidence of pressure when safety gates skip events.

**Hypothesis.** A landed product can convert avoidance into a voluntary
positioning opportunity. A sweep before, during the pursuit, or before reward
release may make planning more useful than simply reducing quiet gaps.

**Decision.** Use one record-disabled review export, preserve all movement
values, and compare approximately 30 seconds with equal attempted hazard and
Refund budgets in B/C. Leave production Standard and Overload unchanged.

**Implementation result.**
- **A Current:** VM-0.8.2.1 default Natural review (existing natural coin,
  encounter and D3 scheduling, opening moving can), stopped at 30 seconds.
- **B Faster:** fixed drop/sweep slots and independent belt/approach Refund
  pairs. Blocks start at 0.8 s and repeat every 3.23 s. Nine blocks; up to
  nine products, nine sweeps and 18 Refunds.
- **C Connected:** same budget and grid but alternates three sequences:
  land → elevated offer → sweep; sweep clears → product → climb offer;
  product → sweep passes the moving can → offer. The high Refund is tied to
  the actual landed product, not placed on a substitute platform. Each
  pair also includes a belt-level option. The elevated pickup (y388) is
  Single-reachable from the can, using the VM-0.8.2.1 measured envelope.

The authored arms disable only the natural request sources on their review
instances (D3 included); they use existing drop/telegraph, sweep entry and
actor lifecycles. Product warning remains 0.45 s and sweep entry 0.20 s; speed
curves, collision, and score values unchanged. Requests do not stack lethal
actors, use existing drop/response guards, and give the grounded option below
the electrical sweep. Bounded slots skip if blocked; the sweep ground-response
estimate and pickup placement are safeguards, not proofs for all live states.
Ignoring the optional route does not disable conveyor drift or require a pickup.

## Verification

At 60 Hz with a fixed, noninteractive grounded reference player, the 30-second
probe measured:

| Condition | Quiet total | Longest quiet gap | Authored drop warnings / sweeps / Refunds |
|---|---:|---:|---:|
| A | 6.17 s | 1.33 s | Natural; not counted as authored |
| B | 5.93 s | 0.82 s | 9 / 9 / 18 |
| C | 5.88 s | 0.82 s | 9 / 9 / 18 |

Quiet means no displayed product/sweep warning, falling product, or active
sweep (landed terrain and rack restock are not threats). The largest pacing
change in this fixture is **shorter continuous gaps**, not a large drop in
total quiet time. Counts and gaps can differ in live play and on early death.
The 30-second clock changes A's observation window, not its original speed
curve. Matched budgets do not imply identical pickup height, hazard order,
routes or difficulty.

Focused shared-scene tests covered actual keyboard switches, the three jump
configs, restart, record isolation, untouched production defaults, timed
completion, cue durations, non-overlap and grounded sweep clearance. The
scripted Single climb picked up the high Refund after real falling/product
support; the test staged the approach position. It did not play every route
end-to-end or validate the response to all live combinations. No performance
reprofile: the fixed schedule adds no planner search.

Full regression: 57/58 in one batch. The known VM-0.6.3 retry audio assertion
failed in the batch and passed unchanged on isolated rerun. One Web export
loaded in local Chrome with no console errors/page exceptions; the connected
pickup pair and review footer rendered at 1152×648. Native tools reported
the existing macOS certificate/editor-settings and teardown diagnostics.

## Founder review

Build: `builds/VM-0.8.3-ENCOUNTER-FLOW-REVIEW/index.html`. Serve the project
builds locally with `python3 -m http.server 8194 --bind 127.0.0.1 --directory builds`
if the existing server has stopped. No public upload.

Click to focus. Press 1/2/3 for A/B/C. J cycles Single → Double 65 →
Double 100 and restarts the condition. R retries. A/D or arrows move,
Space jumps. Jump over or onto the opening can if it blocks rightward recovery.
The footer shows time, Refunds, quiet total/longest gap and, for B/C, authored
drop/sweep counts and approach/elevated pickups collected per offered route.

Play A → B → C with Single, twice; then reverse B/C on a second pass. In C,
skip a high target once and pursue one next time. Note what prepared your
next action, if the sweep made you abort or commit, and whether you retried
without prompting. Only then repeat B/C with Double 65 or Double 100. Keep
movement constant within each comparison. This is a composition experiment,
not evidence of fun, a production scheduler design or a movement adoption.

Changed: existing review script and export/project config, one review-only
flow helper, one focused suite (and their UIDs), roadmap, handoff, cost ledger
and this report. No artwork, audio, scoreboard candidate or production
gameplay files changed.
