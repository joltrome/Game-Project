# VM-0.8.6 — Arcade Difficulty Rebalance

Review branch `review/vm-0.8.6-arcade-difficulty`; parent
`review/vm-0.8.5-game-feel` at `acda6ee6fcefce999e5f6b3890d0635b6534e158`,
verified locally and on GitHub. No production changes accepted yet.

**Evidence:** The founder reported no meaningful takeoff effect in live play,
preferred more difficult play, and found Standard easy and Overload slow to
reach its most engaging intensity. This is feedback from an experienced player.

**Decision:** Keep Arcade Punch B and the takeoff toggle, defer both landing
treatments, and compare higher pressure before adding any gameplay mechanics.
Keep Single Jump, the production schedules and scoring unchanged.

**Hypothesis:** A demanding fixed shift and faster Overload escalation may
reward repeated attempts without making deaths hard to read. Difficulty,
fairness, enjoyment, and voluntary retries require distinct playtest evidence.

## Review conditions

| Mode | Condition | Phase entry times in active seconds | Outcome |
|---|---|---|---|
| Standard | A — Control | Existing Standard teaching and director, not the Overload curve | 60s shift |
| Standard | B — Escalating | UNSTABLE 0, WARNING 5, CRITICAL 10, SEVERE 15, CATASTROPHIC 25, MAX 40 | 60s shift |
| Overload | A — Current | UNSTABLE 0, WARNING 10, CRITICAL 20, SEVERE 30, CATASTROPHIC 45, MAX 60 | Endless |
| Overload | B — Compressed | UNSTABLE 0, WARNING 5, CRITICAL 10, SEVERE 15, CATASTROPHIC 25, MAX 40 | Endless |
| Overload | C — Accelerated | UNSTABLE 0, CRITICAL 5, CATASTROPHIC 10, MAX 20 (optional 15 or 30) | Endless |

Standard B uses the existing Overload director, rail/rack reservation and
reachability paths, ramp values, and concurrency limits. It uses the
repeatable rack scheduler up to the shift boundary rather than stopping at
the Standard A rack limit. Only Standard B ties its countdown to the
active physics clock; at 60 seconds it ends through Standard's normal
`CLOCKED OUT.` result with the same one-point Refund scoring. Pause does
not advance that clock. It does not inherit the Overload score formula.

In the first fixture, Standard's static tutorial coin could not find a valid
placement under B's new opening and starved subsequent Refunds (zero
spawns across 60 seconds). Standard B now uses the existing chute-based
opening, yielding 36 spawned Refunds in the matched fixture. Standard A
keeps its static teaching coin. No coin physics, points, or placement
validators changed.

C reuses pressure rows 0, 2, 4 and 5. The continuous ramps interpolate directly
between retained rows; WARNING and SEVERE do not activate. At 10 seconds
C unlocks the SEVERE/ CATASTROPHIC concurrency and validated overlap
capabilities together. MAX remains three sweepers/three falling products,
832 px/s sweeper and 254.8 px/s conveyor. An active hazard or pending
warning is not reset at a phase boundary. The 0.20s electrical, 0.45s ordinary
and 1.10s rack warnings, Overload score formula and independent rack phase
clock are unchanged.

## Matched delivery probe

60 Hz live scene ticks, first 60 seconds, default seeds, stationary
non-colliding technician at (640,420), no forced events. “Overlap” counts
time with two or more falling hazards, live sweepers, or active warnings;
nonlethal landed terrain is excluded. Refunds are spawned coins, not pickups.

| Condition | Commits | Live sweeps | Ordinary drops | Rack drops | Refunds | Peak active | Overlap | Quiet total | Longest gap |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Standard A | 25 | 23 | 18 | 6 | 40 | 2 | 15.92s | 9.85s | 1.33s |
| Standard B | 66 | 65 | 11 | 7 | 36 | 4 | 30.08s | 9.85s | 5.22s |
| Overload A | 44 | 43 | 6 | 7 | 32 | 3 | 19.52s | 13.28s | 5.22s |
| Overload B | 66 | 65 | 11 | 7 | 34 | 4 | 30.08s | 9.85s | 5.22s |
| Overload C | 84 | 83 | 15 | 7 | 29 | 4 | 41.48s | 6.97s | 5.22s |

First 20 seconds: A/B Standard committed 8/9 patterns and had 4.42s/2.78s
overlap. A/B/C Overload committed 9/9/16 and had 3.47s/2.78s/8.48s overlap.
Thus B Standard concentrates extra pressure later in this fixture, not in
its first 20 seconds. Its first warning/threat is 5.23s, versus 1.00s in
Standard A; all Overload conditions also start at 5.23s in the fixture.

B Standard's conveyor moves at 175/198.8/231/254.8 px/s at 0/10/25/40s.
C moves at 175/198.8/231/254.8 at 0/5/10/20s. Review phase timings and both
concurrency ceilings were verified. Rejections include D3 slot reservations
(Standard A/B 49/165; Overload A/B/C 208/165/160), live Sweeper cap
(132/60; 59/60/33), falling cap (53/8; 21/8/3) and pending electrical/ordinary
warnings. Standard A logged ten invalid rack-lane retries; the four other
conditions logged none in this fixture. No validation bypass was added.

The probe is not a player survival test. Standstill delivery and rule
adherence cannot prove avoidance, understandable deaths, Refund pursuit,
or replay desire. In particular, ask whether two concurrency capabilities
arriving at CATASTROPHIC in C are still legible under real movement.

## Validation

- 32 focused checks passed: real menu keys and Pause/Retry, 60.0-second
  completion, preservation of a live hazard across a skipped phase, observed
  emergency stage order, phase/curve/concurrency parity, scoring and record
  isolation.
- 59 of 60 headless scripts completed and passed in the batch. The legacy
  VM-0.6.3 audio test stalled waiting for its wall-clock start under accelerated
  fixed-fps; it passed unchanged at normal speed. Arcade Punch and the
  existing VM-0.8.5 checks passed. Headless session launch succeeded.
- One Web export was tested with actual desktop Standard B at 1152×648,
  Standard B deck at 640×360, and Overload C side wings at 844×390. The
  existing internal 1152×648 canvas remains intact. Condition labels and the
  native counter are visible in the sampled game frames. Chrome reported
  WebGL buffer warnings in the side-wing pass, but no script errors or
  observed render failure. Physical phone and human readability under
  sustained MAX pressure are still pending.

## Play

Build: `builds/VM-0.8.6-ARCADE-DIFFICULTY-REVIEW/index.html`. Serve from the
repo with `python3 -m http.server 8186 --bind 127.0.0.1 --directory builds`.
Clock In, then **F8** toggles Standard A/B, **F6** cycles Overload A/B/C,
and **F7** toggles takeoff. A/D or arrows, Space, R, Escape. With a touch
browser use `?standard=escalating`, `?pacing=compressed`,
`?pacing=accelerated&max=20` (15/20/30), or `?takeoff=off`. All conditions
in this build leave both record stores intact.

Keep takeoff constant. Alternate Standard A/B and try a full B clear; note
the first twenty seconds separately from the last twenty. Compare Overload
A/B/C at MAX 20 before testing alternate onsets. Record first sustained
pressure, clearly understood deaths, successful Refund pursuits and
voluntary Retry as separate observations.
