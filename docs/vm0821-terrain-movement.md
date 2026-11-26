# VM-0.8.2.1 — Terrain Relevance & Movement Refinement

**Evidence:** The founder reported camping by the Refund Chute, floatiness,
bypassing the VM-0.8.2 stepping stone with Double 100, and insufficient
traversal after the opening. In a controlled replay, take off from the opening
moving can, hold Right, and use Double 100 around the apex. The player reached
the `ControlBand/RightWall` floor-facing top at y376 and retained floor contact
for 134 physics frames while holding Right. The old wall had no expiry. Single
from belt or can did not reach it; Double 65 also did not in these trials.
This was a real support, not the chute art or a surviving hazard timer.

**Decision:** Correct the production geometry separately from the experiment.
The removed 16×208 collider was a side limit, not authored terrain. Its center
was (784,480), with its inner face at x776. Remove it and apply the existing
x760 player-center limit also after player movement. No new wall, reposition
to another lane, damage, or hazard targeting. The chute is a visual Node2D
with sprites; the other solid supports in the conveyor board were audited as
the intended belt and temporary landed products. No other fixed perch was
found by that inventory; this is not an exhaustive exploit search. Standard
and Overload share the corrected boundary. Coin spawn/collection/trajectory
code, other colliders, tuning and defaults are unchanged.

**Hypothesis:** Recurring optional routes may make terrain worth using.
Double 65 (-455 px/s vs -700 px/s for Double 100) may add recovery without
making every climb skippable. None of these movement options is adopted.

## Measured envelopes

Real 60 Hz physics, opening Standard belt speed, clear board, second tap
near apex. Coordinates are player-center y; lower y means higher. Left/right
are separate held-input traces from takeoff to descending through the
starting height, not the displacement available at apex. Origins were moved
for range trials to give horizontal room; the right band still caps travel.
The 32×48 player and 24×24 pickup give up to 28 px horizontal and 36 px
vertical center separation on their respective axes (stricter when both
axes or the timing of the moving coin matter).

| Support | Movement | Start y | Apex y | Highest coin center y (approx.) | Left / right travel |
|---|---|---:|---:|---:|---:|
| Belt | Single | 560 | 452 | 416 | 188 / 167 px |
| Belt | Double 100 | 560 | 344 | 308 | 323 / 307 px |
| Belt | Double 65 | 560 | 405 | 369 | 273 / 294 px |
| Can | Single | 516 | 408 | 372 | 188 / 172 px |
| Can | Double 100 | 516 | 300 | 264 | 323 / 307 px |
| Can | Double 65 | 516 | 361 | 325 | 273 / 257 px |

## Implementation result and review

One review build reuses the VM-0.8.2 scene. All conditions start with the
same can and player and use the same existing hazard rules/seeds. Controls:
`1/2/3` = Natural Single/Double 100/Double 65;
`4/5/6` = Authored Single/Double 100/Double 65. A/D or arrows move, Space
jumps, R retries. Footer shows time, Refunds, second jumps, can landings and
core clears/offers. Records are disabled.

Authored opportunities open at 0, 4.7, 9.4, 14.1, 18.8 and 23.5 seconds:
Low, Medium, High, then repeat. They last 3.5 seconds (last offer ends near
27 seconds). Low is a belt pickup. Medium adds an approach jump and moving
can. High adds a y388 Single-compatible can-assisted pickup and a y302
bonus out of belt Double 100 reach in this fixture. The bonus is the only
pickup not counted toward a core clear. Single was tested to the y388 coin,
and Double 100 collected the y302 bonus after a moving-can landing.
Low remains optional in every wave; the player can skip a pursuit.

Later placements use the player's current x and try either side. Basic
clearance rejects current product/warning lane and player overlap; if blocked
for 0.8 s the wave skips. This is not a look-ahead fairness solver: later
Sweeper, D3 and player-state differences may change delivery or pursuit
risk. Scripted wave gates do not prove all six appear during a live run.
Authored coins do not use the production ballistic planner. Natural and
authored offer densities are intentionally not equivalent.

To play locally, from the project directory run
`python3 -m http.server 8194 --bind 127.0.0.1 --directory builds`, or reuse the
server if it is already running. Open
`http://127.0.0.1:8194/VM-0.8.2.1-TERRAIN-MOVEMENT-REVIEW/index.html`.

Founder protocol: start with Natural Double 100 and retry the old right-edge
perch; try from both belt and can. Next play Authored Single, Double 65, and
Double 100 through both High windows where possible. Jump past or on top of
the opening can when it blocks rightward recovery. Note when you skip a high
route, land to reset, spend your second jump to recover, or find a new safe
camp. Repeat with the order reversed. Compare choices and retries, not just
total Refunds.

## QA and changed files

- Focused: all six real condition keys, Retry, score isolation, six
  clean-fixture placements, actual moving-can landing and high/bonus
  pickups passed. All six post-fix probes reported zero right-wall floor
  frames and stayed inside x760.
- Full suite once: 56/57 passed. VM-0.4.7's revised boundary assertion
  sampled before the first physics tick. Waiting for it fixed the test;
  the entire affected suite passed on isolated rerun. Runtime unchanged;
  no repeat full batch or performance reprofile.
- One Web export loaded in local Chrome without console errors or page
  exceptions. Native High fixture and Web Low screenshots are under
  `builds/validation-vm0821/`. Godot reported macOS CA, restricted editor
  settings save and headless resource teardown diagnostics.
- Production correction: `scenes/prototypes/conveyor.tscn`,
  `scripts/conveyor.gd`, `scripts/player.gd`.
  Review and export: `scripts/experiments/vm082_vertical_refund_review.gd`,
  `project.godot`, `export_presets.cfg`.
  Tests: `tests/test_vm047_external_cleanup.gd`, two new VM-0.8.2.1 tests
  and their UIDs. Docs: this report, handoff, roadmap and cost ledger.
