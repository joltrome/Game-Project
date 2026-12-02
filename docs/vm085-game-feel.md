# VM-0.8.5 — Game Feel Foundation & Overload Pacing Review

2026-12-02 JST · `review/vm-0.8.5-game-feel` · parent `3c18546`
(`review/central-refund-arcade-punch`, based on `89b0008`).
VM-0.8.3 (`3044658`) remains on its original branch. This is a review
candidate, not a production release.

## Evidence, decisions, hypothesis

- **Founder evidence:** Arcade Punch B was satisfying and legible without
  looking away, including rapid pickups and Overload's three readouts.
  Work's takeoff preview looked more expressive; the belt and moving-can
  landing treatments did not show a clear improvement. Standard felt too easy
  to the practiced founder; Overload stayed dynamic but became substantially
  challenging around 40 seconds. Familiarity bias is possible.
- **Decision:** Keep Arcade Punch B as the preferred presentation. Implement
  takeoff only; defer both landings. Preserve Standard and production
  Overload. Physical-phone acceptance is still pending.
- **Hypothesis:** Bringing the same Overload intensity forward will improve
  early engagement without materially reducing perceived fairness. Human
  playtest data is required.

## Implementation

Takeoff consumes the existing physics-accepted signals after the controller
has already moved. A first impulse selects the 50×54 visual immediately,
50×64 at 50 ms, then normal rise at 120 ms. An accepted experimental second
impulse selects a slightly broader 54×50 boot tuck for 100 ms; rejected taps
do not animate. The 32 upper rows of the nearest-neighbor S1-scaled source
are identical, and the lower rows alone change height/width. Each pose is
bottom-centred on the existing sole anchor. A landing or interrupted rise
ends the pose; Pause freezes it and Retry creates a fresh sprite. The
collider, gravity, motion, input buffering, landing animations and audio
routing are untouched. Single Jump remains the default.

Authoritative Work artifacts:
`/Users/jeromenicholaz/.codex/.chatgpt-projects/g-p-6a620f9598f48191b1f5f1a94286b5cd/artifacts/game_feel_stage2/HANDOFF.md`
and its companion `takeoff.mp4`.

| Overload condition | UNSTABLE | WARNING | CRITICAL | SEVERE | CATASTROPHIC | MAX |
|---|---:|---:|---:|---:|---:|---:|
| A — Current | 0 | 10 | 20 | 30 | 45 | 60 |
| B — Compressed | 0 | 5 | 10 | 15 | 25 | 40 |

The same breakpoints drive phase weights, cooldowns, fall/Sweeper/conveyor
ramps, emergency stage and the late electrical visual. D3/electrical
coexistence and the second falling slot move 30→15; the second Sweeper slot
moves 45→25; three/three concurrency moves 60→40. MAX values remain identical
(832 px/s sweeper, 254.8 px/s conveyor) and warning durations remain 0.20 s
electrical, 0.45 s ordinary, and 1.10 s D3. The independent D3 reservation
cadence and Refund clock are not phase gates and are not retimed.

## Effective delivery and verification

Matched 120 Hz deterministic fixture, 0–40 s, same seed, stationary
non-interactive technician at (640,420), normal scheduler/reservations,
no forced spawns. Active count includes falling products, Sweeper actors,
and active warnings, not landed nonlethal terrain.

| Condition | Pattern commits | Live sweeps | Ordinary warnings | D3 releases | Peak active | 2+ active | No pressure | Longest gap |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| A | 21 | 20 | 3 | 4 | 2 | 7.42 s | 12.05 s | 5.21 s |
| B | 29 | 29 | 7 | 4 | 4 | 13.09 s | 9.66 s | 5.21 s |

Most common rejection: D3 slot reserved (A 162 / B 145), followed by active
Sweeper cap (29 / 33) and falling cap (24 / 8). No validator bypass. The
unchanged longest gap is the shared opening. This is one fixture, not a
survival, representative difficulty, or fairness study.

20 focused assertions passed. Of 59 headless scripts, 57 passed in the
fixed-step batch; two legacy presentation/audio scripts passed unchanged when
rerun individually at normal speed (VM-0.6.0 death/result and VM-0.6.4 Pause
ducking). The existing Arcade Punch tests passed. Typical sandbox macOS
certificate and Godot shutdown diagnostics were printed.

Chrome displayed real Standard gameplay on desktop at 1152×648 and
the 640×360 mobile deck, and B Overload at 844×390 in the side wings.
The internal scene remains 1152×648. The render, cabinet controls, and
readouts were visible without overlap in the sampled mobile frames.
Chrome reported two WebGL buffer warnings in the 640×360 test, with no
observed render failure or script error; the side-wing test had none.

## Play

One Web build: `builds/VM-0.8.5-GAME-FEEL-REVIEW/index.html`. Start a local
server with `python3 -m http.server 8185 --bind 127.0.0.1 --directory builds`.
Clock In. On Mode Select use **F6** to choose A/B and **F7** to choose takeoff
on/off. Then choose Overload or Standard. On a touch device, add
`?pacing=compressed` or `?takeoff=off` to the same build URL; both may be
combined with `&`. No URL parameter means Current and takeoff On. A/D or
arrows, Space, R, Escape. This build never writes either record.

First compare two Standard attempts with takeoff on/off, with sound muted
once. Then keep takeoff fixed and alternate A/B for at least two runs each.
Note when sustained pressure begins, whether the first difficult overlap has
a readable response, and whether you want to Retry. Check on a physical
landscape phone before accepting mobile presentation. Do not infer retention
or fairness from a staged clip or the automated counts.
