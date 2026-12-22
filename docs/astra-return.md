# GET CANNED! — Stage 2: Return Lift

**Founder review, 22 December 2026.** Isolated branch `experiment/astra-stage-2`
from `42eca72`. Stage 1 and VM-0.9.0 (`7ca3dd2`) remain in their own clean
checkouts. Local and cached tracking IDs agree; live remote verification timed
out. No release, merge, or push. The experiment is not a new selectable mode.

## Play

Open this checkout in Godot 4.7.1, select `scenes/experiments/astra_return.tscn`
and use Run Current Scene (F6). F5 remains unchanged. Web preset **Web Astra
Return**, single-threaded, index at ZIP root. On this Mac use:

```sh
python3 -m http.server 0 --bind 127.0.0.1 --directory "/Users/jeromenicholaz/Documents/GameProject/get-canned-astra-stage2/builds/return"
```

Open the HTTP address printed by Python. Port 0 chooses a free local port.
Keep the same address for persistence checks: opening a new port is a new
browser origin. To rebuild locally, from the experiment checkout:

```sh
mkdir -p builds/return builds/qa
godot --headless --path . --import
godot --headless --path . --export-release "Web Astra Return" builds/return/index.html
zip -j builds/GET-CANNED-ASTRA-STAGE2-web.zip builds/return/index.*
```

Try a Standard run without detouring. Next run, aim for the opening mint
arrows just left of spawn. Hold Jump through them, steer left in flight, let
go of Jump, then jump again **after** landing on the lit tray. Take the
upper coin or abandon it. Watch the fuse and the electrical lane below.
The next trip reverses direction. In Overload, try waiting out a sweep on
the tray rather than rushing for all three. Test a late exit, Pause, Retry
and ignoring the whole system. On a phone test both movement and sustained
Jump under real thumbs. Do not distribute on this evidence.

## Evidence and alternatives

The founder wanted to play Stage 1 longer, but reported only slightly better
professionalism and MAX intensity, no perceived improvement in controls or
hazard clarity, and a legacy KO. This is one experienced player. In the
preserved Stage 1 Overload film the upper rack predicts the drop at ~9–10s,
while the live sweep, moving support and grounded technician all compete
near the belt at 23.4s. The upper space is not simply dead decoration.

- At 1152×648 the HUD/header occupies about the top 13% of the image. The
  rack footprint (648×228) is ~20% of the image; the elevator housing
  (248×458) is ~15%. These are approximate rectangles, not a partition.
  Stored stock is scenery until selected; the rack lane, ordinary chute,
  active warnings, Refund outlet and left electrical source predict events.
  The original center range y560→452 spans only ~17% of the height. Its
  480 px nominal horizontal band allows moving left into danger beyond x280;
  it is not a sealed arena. On the ~416 px wide mobile monitor that belt jump
  spans only ~39 display pixels.
- **Crop/zoom:** doubling the belt jump on screen would cut a fixed
  height to ~324 logical px, losing source-to-belt context. Following the
  player would move the warning reference frame. Neither creates another
  decision. Keep Stage 1 as the layout control.
- **Universal extra jump or product bounce:** VM-0.8.2/2.1 showed the
  second impulse could skip the moving step. The old camping perch was
  actually the wall. A compulsory bounce would also remove useful support
  and might throw players into electricity. No standalone Product Bounce
  trial/report located in the checked-in materials; do not infer a failed
  playtest from discussion. Existing ballistic coin bounce is unrelated.
- **Connected scripting:** the preserved VM-0.8.3 report at 3044658 found
  ~5.93 vs 5.88 quiet seconds in faster vs linked 30s conditions. Rearranging
  the same offers did not establish a preference. VM-0.8.6 instead earned
  founder support for overlapping pressure. Keep that pressure running; use
  a temporary machine part to change how the player can respond.
- **Selected hypothesis:** a service lift lets the technician trade grounded
  safety for a specific destination, extra score and a decision about when
  to rejoin the belt. Higher reach alone does not validate this hypothesis.

## Exact differences from Stage 1

The opt-in session mounts `scripts/astra/return_lift.gd`. There is no alternate
controller. The fixed camera, right bound, grounded response, air steering,
gravity, normal −700 jump, single jump budget, support velocity, D3, rail,
products, hazard scheduler and both phase curves remain. Standard ends at 60s
(MAX 40); Overload continues past MAX 20. No added damage or immunity.

- Initial opportunity at 1s. Subsequent opportunities follow actual D3
  restock by 0.28s. One per cycle while stored, not pending, and more than
  3.25s from the next reservation. Wait at most 4.4s for entry and close
  admission 2.30s before reservation. The 2.10s ride therefore ends before
  the next rack warning. A jump from the disappearing support may still be
  airborne during warning. Existing products and sweeps continue.
- Ports x584/400/532/448 repeat, alternating left/right. Only rising across
  center y474 within ±58 while holding Jump sets vertical velocity to −1020.
  No second airborne input or teleport. Horizontal momentum survives. A
  launched rider cannot pass x132 in flight and miss the finite OUT sensor.
  Otherwise normal bounds apply. Once launched there is no retrigger.
- A dashed preview becomes a solid-top one-way tray at y332, 172 px wide,
  centered 132 px to the indicated side. The fuse turns amber in the last
  0.60s. Drop off, jump again from support or fall when the entire tray
  retracts. No stationary permanent perch. The spent opening closes even
  when the optional coins are missed.
- Three additional stationary real pickups at directional offsets 22, 123
  and 238, y328/294/196. They expire with the window/ride, do not displace
  natural ballistic offers, and share the original one-point award path.
  Standard still counts Refunds; each adds 250 to Overload. **Supply and
  potential scores increase**; old records are not comparable. Paths:
  `user://return_standard.cfg`, `return_overload.cfg`, `return_audio.cfg`.
  The regular planner's telemetry excludes the three sockets.
- The KO uses five new 112×96 poses generated from a copy of the live
  technician. Product and rack impacts squash; electrical contact recoils
  with short arcs. OUT clips the current pose. Original 70ms hit stop,
  750ms result timing, cause headlines and manual Retry remain.

## Measured results, not human preference

Seed 6309, real 60 Hz collisions. The Stage 1 belt policy spent 1,605/1,773
Overload and 1,673/1,799 Standard samples at y≥486. No samples above y400.
Ignoring Stage 2 produced the same two full trajectory hashes, including
position, velocity, phase, warnings, hazard positions and score. Holding
Right alone still died around 13.1s in Overload. These are scripted policies,
not a representative distribution of players.

Matched first 20s of Overload, 100 position samples every 12 physics ticks:

| Player center | Stage 1 belt | Stage 2 pursue |
|---|---:|---:|
| Bottom quarter | 92 | 70 |
| Above y400 | 0 | 17 |
| Above y300 | 0 | 10 |
| Above y400 with a warning or active threat | 0 | 5 |

The policies differ after entry. One cannot credit a score or survival
difference purely to layout. The climb reached y199.9, landed on two trays,
took six upper Refunds and crossed over one live sweep. It died to electricity
at ~20.1s with 11 Refunds versus ~29.53s with 3 via the belt policy. A sweep
under a rider is not proof of a deliberate dodge. Four forced port fixtures
proved feasible steering and grounded follow-ups, not that late approaches
are all safe. A missed return under pressure, boarding accidentally on a
held jump, camping repeated cycles or over-rewarding expert routes remain
real review risks. The D3 interlock is deterministic; there is no solver
guaranteeing safe exit from every optional commitment.

Headless paired 60s Overload pressure probe, stationary isolated player
without collision, 60 fps cap. Each committed 84 patterns, spawned 83 sweeps,
15 ordinary products and 7 rack drops, peaked at four concurrent threats
(including cues) and logged 418 quiet physics samples, ~6.97s. Rejected
attempts in each: rack reservation 160, pending electrical cue 70, sweep
cap 33, falling cap 3. This checks preservation, not human survival.

| 2,400 MAX wall intervals | p95 / p99 / worst ms | >16.67 / >33.33 / >50 ms | Worst planning ms |
|---|---|---|---|
| Stage 1 | 19.552 / 20.428 / 22.047 | 1087 / 0 / 0 | 33.966 |
| Stage 2 | 20.507 / 22.517 / 27.028 | 1097 / 0 / 0 | 33.956 |

Both whole-run engine logs show two frames >50ms outside the measured MAX
window and one of 37 plans >33.33ms. Stage 2 tail was higher in this pair.
Other QA overlapped the measurements; no GPU/browser cost or causal overhead
estimate follows. Full suite 63/63 before a final KO image-copy safeguard;
36 focused assertions then passed including unchanged live art. macOS
certificate lookup, editor preferences save and headless resource shutdown
diagnostics occurred. Web export exited 0 and all nine ZIP members tested OK.

Chrome rendered real keyboard Standard, 640×360 touch Standard and 844×390
touch Overload with simultaneous Right/Jump on the first export. Desktop
logged two WebGL buffer warnings, no page errors; touch contexts logged no
errors or warnings. Those captures precede the rectangular socket/jet trim,
left overshoot guard and final KO copy. Final browser recapture timed out;
do not mark the warnings resolved. No physical phone or fresh browser
persistence round-trip was verified.

## Local evidence and reproducibility

The original film is in the Stage 1 checkout at `builds/qa/after.mp4`.
`builds/qa/spatial-replay.mp4` here is a silent 30 Hz diagnostic render
of both actual physics runs with a short position trail and sampled game
sprites. Full trace hashes matched the measured runs. It omits the HUD,
some visual layers and audio and is **not** a recording of the Web build.
`builds/qa/ko-review.mp4` samples the running reaction at set times on plain
backdrops; `ko.png` shows the sheets. Native Movie Maker and final browser
capture approvals timed out. To record the complete runs with sound locally,
from the Stage 2 checkout (substitute the installed Godot executable):

```sh
godot --path . --resolution 1152x648 --fixed-fps 60 --write-movie builds/qa/return.avi --script res://tools/qa/astra_run.gd -- stage2 740 climb movie
godot --path . --resolution 1152x648 --fixed-fps 60 --write-movie builds/qa/control.avi --script res://tools/qa/astra_run.gd -- after 740 movie
```

Use `--headless --fixed-fps 60 --script res://tools/qa/astra_run.gd -- stage2 740 climb positions`
for sampled positions. Omit `climb` for the belt policy and use `after` in
place of `stage2` for Stage 1. Stress only: use `--max-fps 60` instead of
fixed FPS and `-- stage2 soak`. Movie mode removes only the offline music
wall-clock guard; final KO tail can vary with rendering time.

**Recommendation: refine only after review.** Ask whether players deliberately
board, plan the descent around electricity and voluntarily retry a missed
route. If going up is always optimal or incidental, do not promote it.
