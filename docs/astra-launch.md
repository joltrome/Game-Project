# GET CANNED! — Astra Stage 2.2 pneumatic lift

23 December 2026 · founder review · experiment/astra-stage-2-2

## Evidence and first trial

The founder could barely distinguish Stage 2.1 A and B. Hypothesis: the
time to apex and the time spent near it, not just belt carry, affect perceived
floatiness. No human result for C yet.

Measured at 60 physics steps/s. B reached the top in 25 steps, rose 208.33 px
and reached the tray on step 37. First C trial: -1428 px/s and 4633 px/s²
through the whole arc to deck height. Step 18 peak, 208.33 px rise, step 27
landing. This shortened steering by 10 steps and left a successful rider
10 steps longer on the same 2.10 s fuse. All four decks were reachable
with a neutral entry plus steering, including 28 near-centre/edge probes.

However, at 255 px/s belt speed, start at vent centre, hold Left + Jump,
then reverse immediately on activation: both right-facing trays were out of
reach. At x offset -79.3 px the 105.3 px travel fell short of the ~109.3 px
needed for contact. B made those two, although holding Left without braking
overshot both left-facing decks in B. These are input-specific failures,
not inaccessible vents. One correction authorized by scope: keep B steering
and the 18-step rise; ease only the downward acceleration to leave a little
more time to reverse and read the belt. No changes to the tray or rewards.

## Final review build

Stage 2.1 (84bb6cf361fe8e1c99c70f086a3f459cac273e16) was pushed and
fetched back from GitHub before the new worktree. Stage 2 (d706b83),
Stage 1 (42eca72) and VM-0.9.0 (7ca3dd2) remain in separate checkouts.
Stage 2.2 is local only. Use F6 on scenes/experiments/astra_air_review.tscn
or the Web Astra Air Review preset with the following local command:

~~~sh
python3 -m http.server 0 --bind 127.0.0.1 --directory "/Users/jeromenicholaz/Documents/GameProject/get-canned-astra-stage22/builds/air"
~~~

Open the HTTP address Python prints. Port 0 avoids collisions. Ctrl+C stops it.
The local archive is builds/GET-CANNED-ASTRA-STAGE2-2-web.zip.
Select Play, then press or tap A (original), B (assist) or C (launch).
The highlighted selection persists on Retry. Return via Menu → Play to switch.
Records remain disabled. No merge, production switch or upload.

### What changed

Only C changes the first lift trajectory relative to B. The held-Jump
crossing, ±80 px catch, 0.18 s neutral correction (5× error, 110 px/s cap),
reversal, braking (2100 px/s²), 1400 px/s² air acceleration and 300 px/s
input target are identical. The ascent-only controls end earlier because
the apex does. The vent and tray artwork, eligibility windows, positions,
2.10 s fuse, three sockets, scoring, audio, hazards and difficulty are shared.

- A/B launch at -1020 px/s with 2400 px/s² gravity. A still uses ±58 px
  and the original carry. B and C use the assisted entry.
- C launches at -1428 px/s. Gravity is 4633 px/s² to peak, then 3000
  starting on the first downward step until landing or descending past
  tray height (centre y=308). The lift adds only the gravity difference
  before normal movement. No shared settings are mutated. Below the tray
  retain downward speed but restore normal gravity; no sticky steering,
  extra jumps, steering target or guaranteed boarding.
- Lift flight ends on landing, passing the deck, death, completion or expiry.
  Retry constructs a fresh lift. An ordinary tray jump remains -700 px/s.
  All branch-specific logic is gated by the review scene and condition.

## Measured trajectories

Run Godot 4.7.1 with --headless --fixed-fps 60 --script res://tests/test_astra_launch.gd
from this checkout. The test logs PATH samples and PROFILE measurements.
Real physics with scripted input, not player evidence. Opening port, starting
32 px right of centre (belt moves player almost exactly to centre at capture).
Steer immediately toward tray, or leave neutral to miss it. Full flight
includes the takeoff step through the contact step. Activation is time zero.

| Measurement | B | C |
|---|---:|---:|
| Peak / rise | 417 ms / 208.333 px | 300 ms / 208.333 px |
| Samples within 10 px of top | 11 | 9 |
| Activation to tray | 617 ms | 483 ms |
| Belt jump to tray | 783 ms | 650 ms |
| Tray lifetime remaining on landing | 1.483 s | 1.617 s |
| Horizontal travel at contact | 155.33 px | 115.33 px |
| Coast after releasing at step 7 | 5 steps / 5.06 px | 5 steps / 5.06 px |
| Neutral activation to belt | 917 ms | 783 ms |
| Neutral full belt-to-belt | 1083 ms | 950 ms |
| Missed deck to centre y≥486 on descent | 14 steps | 14 steps |

This last measurement is a position proxy, not the exact time to a lethal
collision. C returns earlier relative to active hazards. The steering
window shrinks by 133 ms and at full input the player travels 40 px less.
This may matter more than the earlier apex. No retuning of the tray.

### Checks and risks

- All 40 focused checks passed. In C, 12/12 centre starts at 255 px/s
  reached the deck with immediate steering toward it (all four port indices,
  left/neutral/right). The two difficult reversals now land with only ~6 px
  of overlap. This is not proof that delayed human input will work.
  An additional local offset probe landed 28/28 on each profile after
  neutral entry. Port and speed fixtures are not full MAX playthroughs.
- Actual input after fixture placement reached all three upper Refunds at
  every port in C. A held jump without steering across 20 starts produced
  16 catches, 2 incidental landings and 10 pickups in each condition.
  The tray expired; no repeat launch in the tested window. Deliberate exit,
  missed-tray gravity, pause/retry, death and the forced OUT approach passed.
  No claim that camping, scoring exploits or all unfair returns are ruled out.
- Overload seed 6309, tools/qa/astra_run.gd, arguments air 740 climb plus
  assisted or pneumatic: B 4 boardings / 11 upper coins / electrical death
  tick 1733; C 3 / 6 / OUT tick 1416. Three C sweep passes underneath.
  These are reactive scripts with unequal survival; not an economy or preference
  comparison. A and B climb hashes matched Stage 2.1; C ignoring the lift
  matched the prior belt-only trace through tick 1774.
- Full suite 64/65 on first pass. The existing VM063 Retry sound/count
  and <80 ms music-position assertion failed once; two isolated real-time
  repeats passed unchanged. Cause unknown. Godot logged certificate,
  editor preference and exit-time resource diagnostics. No audio edits.
- Single-thread Web export, nine ZIP members passed. Chrome checked the
  selector, actual Standard pixels, steering, pause and Retry at 1152×648;
  emulated simultaneous Right + Jump at 640×360 Standard and 844×390 Overload.
  No page errors. Same two desktop WebGL INVALID_OPERATION warnings
  (bindBuffer, bufferSubData) after Retry; none on shorter touch paths.
  Phone feel, platform readability and human preference remain unverified.

### Local review media

In builds/qa: B-assist.mp4 and C-launch.mp4 are unaltered-speed gameplay
recorded by Godot Movie Maker with game audio and automated input, not
human footage or reconstructed paths. Offline capture skips the real-time
music warm-up guard. B-vs-C.mp4 crops the two 60 fps recordings side by side
at normal speed, C audio only. trajectory.png plots the separate matched
physics test. Inspect 1152-selected.png, 1152-deck.png, 640-touch.png and
844-touch.png for browser evidence. Builds and recordings are Git-ignored.

Founder review: alternate B and C in the same mode, hold Jump at the fan,
try neutral entry, a late reversal, a second jump and an intentional miss.
Can you tell the difference, steer without perfect timing, and read the
hazard below before returning? Stop for Startup Lab.
