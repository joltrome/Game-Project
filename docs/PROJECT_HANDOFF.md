# GET CANNED! Project Handoff

This is the durable cross-session source of truth. Replace stale current-state
facts after an accepted milestone; do not append duplicate state snapshots.

## Current Accepted Baseline

- Accepted implementation: **VM-0.8.0 — Overload Mode**
- Branch: `release/vm-0.8.0-overload`
- Accepted HEAD: `dcc450a974c4c0a081910d23e252dbf47f29c1f0`
- Standard/mobile reference: **VM-0.7.4 Responsive Mobile Cabinet** at
  `f12c75758d5224a3b30607d7e51734a30c47a271`
- Current accepted build: `builds/VM-0.8.0-OVERLOAD.zip`
- Isolated review candidate: **VM-0.8.3 — Encounter Flow & Arcade Pacing**
  on `experiment/vm-0.8.3-encounter-flow`.
- Preserved parent: VM-0.8.2.1 at `89b000820471c0ce4263a85e115f7e5a303dde15`.
- Candidate report: `docs/vm083-encounter-flow.md`.
- Candidate build: `builds/VM-0.8.3-ENCOUNTER-FLOW-REVIEW/index.html`.
- Product direction: the conveyor game is primary. Standard remains an
  approachable 60-second shift; Overload is a separate veteran/mastery mode.

## Current Game

The player is a tiny technician trapped inside the malfunctioning VENTASTIC
vending machine. Move with A/D or Left/Right, jump with Space, restart with R,
and use the production Pause control. Standard ends after 60 seconds. Overload
continues until death, uses the existing systems at higher bounded intensity,
and records survival and Refund performance locally.

Desktop uses the full production presentation with no fake mobile controls.
Landscape mobile preserves a fixed 1152×648, 16:9 internal game: near-16:9 uses
the bottom arcade deck; sufficiently wide phones use side control wings.
Portrait shows `ROTATE DEVICE`.

## Frozen Gameplay Systems

- Shared player controller, collision, jump, coyote time, buffering, support
  velocity, and zero-inertia grounded response.
- Standard's 60-second timer, difficulty, hazard timing, completion, death,
  score behavior, VM-0.7.3 Refund Coin pressure, teaching coin, and D3 schedule.
- Left-moving physical conveyor, landed-can support behavior, current product
  geometry, and player-relative recovery limits.
- D3 source/rack logic, warning priority, reservations, fall behavior, and
  Standard's six authored background drops.
- One Concept C Refund Chute, ballistic coin planner, one-point Refunds,
  exactly-once collection, can support, and current placement safety.
- Existing horizontal Sweeper/carriage mechanics: 96×28 collider, y=518,
  left-to-right path, offscreen spawn, 200 ms warning, speed curves, live exit,
  clearance, collision, and death behavior. VM-0.8.1 may replace its visual
  presentation with the approved electrical short only; mechanics remain frozen.
- Prototype A and D2 remain preserved historical comparison/fallback scenes.

## Accepted Visual / UI Rules

- Production C2 is the source of truth. New UI must look native to the original
  GET CANNED! asset sheet, not merely reuse its palette.
- Primary actions use authored IDLE/FOCUS/PRESSED PNG states with visible
  physical depression. No default buttons, generic cards, or flat substitutes.
- Original logo, death headlines, OUT opening, technician/can/coin scene,
  conveyor, glyph matrices, control grammar, and composition anchors are kept.
- Internal gameplay remains 1152×648 and uniformly scaled, never cropped or
  distorted. Mobile uses the accepted geometry-derived deck/wing chooser.
- Pixel art uses nearest-neighbor filtering, integer-authored coordinates, no
  mipmap blur, and no unapproved full-screen tint, bloom, particles, or shake.

## Permanent QA Rules

- For layout, responsive, viewport, or scaling work, verify separately:
  intended outer geometry, actual internal render surface, and actual rendered
  gameplay pixels. A correctly positioned empty rectangle is a failure.
- Browser screenshots must contain the real game after entering the real scene.
  Final mobile acceptance still requires founder testing on physical devices.
- Pixel presence is not human readability. Inspect actual contrast, artwork
  intersections, final-pixel text size, clipping, fixed anchors and focus
  stability at desktop/mobile sizes; geometry/color diversity alone cannot pass
  a text-readability correction.
- Preserve deterministic safety/reachability/reservation validation and run the
  full repository test suite once after targeted work.
- Performance review emphasizes tail behavior: planning maximum, p95, p99,
  worst step, and counts above 16.67/33.33/50 ms—not average FPS alone.
- Configured intensity multipliers are not evidence of effective difficulty.
  Overload changes must report accepted event density, concurrency, scheduler
  rejection reasons and hazard-free downtime.
- Any displayed control/input hint must have an automated functional test where
  practical; tests must inject the real input path rather than only call the
  target transition directly.
- No paid API/service may be used without a prior cost estimate and approval.

## Current Audio

- Accepted run-owned Miraie master starts from position zero after CLOCK IN,
  continues through Pause, and stops/fades on outcome. Menu/Credits/Results are
  silent; Retry starts a new run-owned playback.
- Active SFX: Refund pickup, jump (+10 dB), landing, product landing, shared UI
  confirmation, impact death, and Standard completion. OUT is intentionally
  silent. `WarningSound1.wav` is preserved but excluded from runtime.
- Music/SFX have independent persistent 0–100% controls.
- Electrical charge/travel/death/clear sounds are deferred. Do not source or
  generate them during VM-0.8.1.

## Latest Playtest Evidence

- Founder and Startup Lab: additional traversal did not make challenges flow
  into each other. Single protects terrain decisions; full Double can bypass
  them. No further movement retune was approved.
- Founder VM-0.8.2: full Double Jump bypassed the can landing, felt floaty,
  enabled apparent chute camping, and the one opening did not sustain
  traversal decisions.
- 2026-11-26 founder review: Double Jump felt more dynamic but somewhat
  floaty; nearly everything it enabled was already possible with Single Jump,
  and play still felt repetitive. No permanent movement decision was made.
- External tests selected the conveyor over the vertical-only arena and showed
  voluntary restarts plus meaningful survival-versus-Refund risk taking.
- Experienced-player feedback asks why Standard stops at 60 seconds and reports
  limited long-term depth after mastery exposure.
- VM-0.8.0 was perceived as “Standard, but endless”; its added UI also appeared
  appended rather than native to the production screen.
- Players did not understand the horizontal carriage as a grabber.
- Founder VM-0.8.1.2 review found the persistent Best records visually
  unreadable over machine artwork, especially on mobile, and described movement
  as restrictive. This authorizes the isolated correction/experiment, not
  permanent Double-Jump adoption.
- These are qualitative product signals, not evidence that Standard should be
  retuned or that VM-0.8.1's proposed difficulty/score weights are validated.

## Current Hypotheses

- Connected hazard/terrain/Refund sequences may make planning and execution
  more satisfying than reducing the downtime between independent events.
- Recurring optional routes may make terrain relevant; Double 65 may add
  recovery without bypassing the same routes as Double 100.
- Optional vertical Refund routes may give the existing jump and landed cans
  meaning. Compare Single and Double on the same authored opening before
  attributing any improvement to the extra jump.
- Exactly one extra airborne jump may improve recovery and agency in late
  Overload without trivializing electrical threats, landed-can terrain, Refund
  choices or MAX pressure. Easier or smoother feel alone is not adoption
  evidence; this requires controlled founder comparison.
- Terminal Overload escalation may create genuine mastery pressure while each
  committed combination retains at least one validated response. MAX begins at
  60 seconds and is no longer intended to preserve a comfortable equilibrium.
- Combined Score `floor(100 × active survival seconds) + 250 × Refunds` may
  provide one comparable result; both weights remain experimental.
- A dense traveling electrical short on the unchanged 96×28 danger envelope may
  communicate warning, active danger, and death better than the grabber art.
- Six persistent cabinet failure states aligned to 0/10/20/30/45/60 seconds
  may communicate increasing machine instability without timer reading.
- One validator-approved electrical/D3 overlap from 45 seconds onward may
  create distinct mastery pressure without speed-only tuning or a new hazard.
- Real checkpoint review may reduce tuning time and founder-survival bias while
  preserving real records through explicit debug-run isolation.
- Success still depends on unprompted voluntary Retry and score competition.

## VM-0.8.3 Decision and Candidate Result

- **Decision:** Freeze production movement, hazards and presentation. Compare
  Current Natural, Faster cadence and Connected in 30-second record-disabled
  runs, holding jump configuration constant in each comparison.
- **Result:** B/C delivered 9 drops, 9 sweeps and 18 Refunds each in one
  stationary reference probe. Longest quiet gap shortened from 1.33 to
  0.82 seconds. An elevated Single pickup from the landed can was verified.
  Live delivery, fairness and founder preference are unverified.

## Preserved VM-0.8.2.1 Result

- **Decision:** Remove the unintended right-wall perch while retaining the
  x760 control band. Keep all three movement settings experimental.
- **Implementation result:** Real contact traced the perch to the old right
  wall, not the Refund Chute. Both production modes share its removal; hazard
  and coin rules are untouched. The isolated review adds six recurring LOW,
  MEDIUM and HIGH windows, Natural/ Authored × three movement settings,
  and local run counters with writes disabled. Measured envelopes and real
  moving-can pickup tests guide placement; live fairness remains unverified.

## Preserved VM-0.8.2 Result

- **Decision:** Keep Double Jump experimental. Test a few authored vertical
  pickups in a development scene; freeze Standard/Overload and defer the
  unaccepted Work scoreboard and suspected, unverified Overload Refund HUD
  inconsistency.
- **Implementation result:** Four record-disabled conditions compare natural
  versus authored coins and Single versus Double from the same initial moving
  can with the same hazard settings. Real physics tests reached the high coin
  by jumping from the can with Single, or by staying airborne with Double.
  This does not validate natural generation or engagement.

## Preserved VM-0.8.1.3 Candidate

- Mode Select places each persistent Best directly beneath its own authored
  mode button on the cream control surface. Standard zero is explicit and
  Overload uses `--` only before a compatible result exists. Actual desktop,
  844×390 and 640×360 pixels show no art intersection, clipping or focus shift.
- The shared controller now has a default-zero optional airborne-jump budget.
  The Single build retains the frozen controller; the Double experiment enables
  exactly one 100% second impulse, resets only on legitimate support, reuses the
  existing input/SFX and rejects coyote/buffer triple-jump chains.
- Separate founder builds preserve clean Single/Double comparison. The review
  helper adds `J` movement and `F8` Standard/Overload toggles while retaining
  CLEAN/SATURATED checkpoints and disabling both record stores. The standalone
  Double Jump experiment also disables both record stores.

- Mode Select now shows fixed `STANDARD BEST` and `OVERLOAD BEST` fields at all
  times. Real isolated storage tests verify initial and improved values. Record
  text no longer moves with hover or changing ink width.
- Both mode buttons retain equal 344×94 IDLE/FOCUS canvases, centered alpha
  bounds, stable Artwork-node positions and stable hit rectangles.
- Active Overload uses current-run Score, Survival and Refunds only. Results use
  Score as the primary comparison number while retaining raw run explanation.
- Score is provisionally `floor(100 × active seconds) + 250 × Refunds`; weights
  are configurable and unvalidated. Historical independent raw records are not
  combined into a fake Best Score.
- Overload uses 0/10/20/30/45/60-second phases and reaches terminal MAX at 60.
  Overload-only concurrency rises to three Sweepers and three falling products;
  the 85% conveyor cap preserves 45.2 px/s rightward player recovery at MAX.
- UNSTABLE/WARNING/CRITICAL/SEVERE/CATASTROPHIC/MAX decoration adds localized
  cabinet lighting, a 2 px/0.18 s threshold jolt and a 1 px/8 Hz MAX vibration
  without moving gameplay coordinates. The electrical
  replacement preserves the one existing 96×28, y=518 carriage actor, 200 ms
  warning, path, timing, collision, live exit, and cleanup; electrical contact
  reports `FRIED.`
- Later Overload projects D3/ordinary footprints and uses an Overload-specific
  electrical response solver; Standard retains its exact previous gates.
- Deterministic MAX delivered 116 accepted patterns/minute, 116 sweeps/minute,
  16 ordinary drops/minute, 100% time with at least two meaningful threats and
  five simultaneous threats, versus 76/76/8/92.5%/four at 45 seconds.
- The review helper selects 0/10/20/30/45/60/75/90 states and toggles CLEAN /
  SATURATED with F10; all forced runs remain visibly record-disabled.
- Three current 120-second stress profiles measured 10.953–14.570 ms worst
  steps, 0.221–0.228 ms p99, and zero steps above 16.67/33.33/50 ms. Browser
  loads of Single, Double and review builds had zero console/page errors.
  Two full sequential test runs each passed 53/54; the same unrelated `<0.08 s`
  audio playback-position timing assertion failed under batch load and passed
  unchanged on both immediate isolated reruns. No audio code/test was changed.
  Double-Jump adoption, physical-phone input, hosted record readability and
  human MAX fairness remain pending founder review.

## Deferred / Backlog

Electrical SFX; second Refund Chute; new hazards; power-ups/items; coin magnet;
slowdown; characters/cosmetics; progression/economy; global leaderboards;
daily challenges; ads/IAP/Steam integration; monetization; Prototype A machine
jam; additional modes; and broader presentation polish. Double Jump is an
isolated experiment, not an adopted movement feature. None is authorized
beyond the VM-0.8.3 founder comparison.

## Current Work / Codex Artifacts

- Approved production-faithful Overload UI handoff:
  `/Users/jeromenicholaz/.codex/.chatgpt-projects/g-p-6a620f9598f48191b1f5f1a94286b5cd/artifacts/vm080_overload_revision/HANDOFF.md`
- Approved emergency/electrical handoff:
  `/Users/jeromenicholaz/.codex/.chatgpt-projects/g-p-6a620f9598f48191b1f5f1a94286b5cd/artifacts/vm080_emergency_electrical_study/HANDOFF.md`
- VM-0.8.0 report: `docs/vm080-overload.md`
- VM-0.8.1.1 report: `docs/vm0811-overload-qa-tuning.md`
- VM-0.8.1.2 report: `docs/vm0812-terminal-overload.md`
- VM-0.8.1.3 report: `docs/vm0813-movement-record-readability.md`
- VM-0.7.4 mobile report: `docs/vm074-responsive-mobile-cabinet.md`
- Accepted build references:
  `builds/VM-0.8.0-OVERLOAD.zip` and
  `builds/VM-0.7.4-RESPONSIVE-MOBILE-CABINET.zip`

## Recent Milestones

- VM-0.8.0: separate bounded endless Overload experiment with independent raw
  records and local telemetry.
- VM-0.7.4: geometry-derived responsive bottom-deck/side-wing mobile cabinet.
- VM-0.7.3: bounded player-relative single-event Refund Coin pressure.
- VM-0.7.2.1: corrected real-game rendering inside the mobile monitor.
- VM-0.7.0: consolidated ballistic Refund System.
- VM-0.6.4: persistent audio levels, shared UI confirmations, and pre-test pass.

## Next Recommended Step

Run the same-movement A/B/C protocol in `docs/vm083-encounter-flow.md`;
return to Startup Lab with examples of linked maneuvers, abandoned routes,
fairness concerns and voluntary retries.
Do not adopt Double Jump, merge, upload, retune or add systems before review.
