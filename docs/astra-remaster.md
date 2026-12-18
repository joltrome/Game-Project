# GET CANNED! — Astra 6.3 playable comparison

Private experiment, 18 December 2026. **Recommendation: refine after a blind
comparison; do not replace VM-0.9.0 yet.** Branch
`experiment/astra-6.3-remaster` starts from `7ca3dd2`, the documentation-only
successor of `df64bbc`. This checkout is disposable independently of the
external candidate. No inherited record, audio master or build is migrated.

## Play and compare

- Godot 4.7.1: open this checkout's project, select
  `scenes/experiments/astra_remaster.tscn` and run **Current Scene (F6)**.
  F5 is not the experiment. Web: serve the local export as below, then open
  http://127.0.0.1:8963/index.html. No public host required.
- Click CLOCK IN, choose Standard or Overload. A/D or arrows to move,
  Space to jump, Esc to pause, R to retry from pause/results.
  New local records are intentional: `user://astra_standard.cfg`,
  `user://astra_overload.cfg`, `user://astra_audio.cfg`.
- Play one Standard shift and two Overload runs. Once, ignore coins; once,
  pursue them. Compare the same passage in the clips **without** naming the
  build first. At ~9s watch the rack, ~13s the two pickups, 20s the MAX
  transition, 23.4s the safe sweep, and 29.53s the fatal one. Ask which
  object was dangerous, what changed at MAX and what caused death. After
  several retries, check whether the motor masks the switch, jump or coin.
  Note unprompted retries, not just stated preference.

From the experiment root with the Godot executable on PATH:

```sh
mkdir -p builds/astra builds/qa
godot --headless --path . --import
godot --headless --path . --export-release "Web Astra Remaster" builds/astra/index.html
zip -j builds/GET-CANNED-ASTRA-6.3-web.zip builds/astra/index.*
python3 -m http.server 8963 --bind 127.0.0.1 --directory builds/astra
```

## Audit and design decision

**Observed.** VM-0.9.0 already separates hazards by source and color. The
leftward support, immediate reversal and Single Jump produce a real choice:
a can can be a step or a liability under a live sweep. At 23.4s, however,
the harmless pass appears to cut through the old cap. Static elevator
packages do not resemble the actual stock, the sliding gate looks like a
colored block, and relatively little of the cabinet changes shape at high
pressure. The busiest HUD area already carries a useful large Refund total.
A large local pickup stamp can cover nearby movement. The results already
name the cause and offer direct Retry. Moving these controls or slowing down
death to feature more animation would interrupt that loop.

**Interpretation.** The strongest opportunity is to make a failing machine
legible from the corner of the eye. Put strain in the casing, keep danger in
the lane, and show contact at the feet. Prior Double Jump, route, cadence
and authored sequence comparisons did not provide convincing founder evidence
for replacing the core. This pass deliberately tests presentation together,
not a new difficulty configuration. It cannot isolate one effect as the cause
of a preference. It also does not solve any underlying repetition in the
opening, or establish human input latency, difficulty or replay value.

**Research.** Reviewed the Work handoffs, design specifications, stills,
sampled comparison footage and audio measurements under the project artifacts
root: `vm080_overload_revision` (C2 cabinet and HUD),
`vm080_emergency_electrical_study` (live electricity versus safe rail),
`vm0821_game_feel` (Arcade Punch B), `game_feel_stage2` (motion/contact),
and `game_feel_stage3` (Mechanical Breakdown versus Arcade Emergency).
Kept the counter and took the idea of lasting physical damage rather than a
global strobe or persistent camera movement. Reviewed the curated developer
notes; original social clips were not independently available in those
folders. No Work preview audio, third-party sprites or reference footage
were imported. Audio analysis here is technical, not an ear review.

## What actually changed

- The optional session flag adds a signal-driven layer to the VM-0.9.0
  scene. The default is off. The normal preset and F5 scene remain intact.
  `scripts/astra/press.gd` draws enamel seams, bolted dispensing jaws,
  muted stock, vents, fans and brass leftward tread marks. The lid opens
  0/4/10/16/24/42 logical pixels by stage; split panels and exposed copper
  sustain MAX. The ambient animation holds on warnings; the left contact
  brackets mark the charge, not a longer or larger lethal area. Reduced
  motion suppresses contact flourishes and holds ambient cycles, not belt
  motion or gameplay cues.
- `technician.gd` builds cached integer poses with a red service badge,
  gloved arm swing, lifted boot and open-handed descent. Grounded poses use
  a 50×60 canvas at native scale, registered to the soles. The actual 32×48
  body is unchanged; the decorative silhouette is not the hitbox. Review
  caught an inherited 1.25× scale on non-running poses; only the new art
  bypasses that scale. Grounded ink clears the bottom of the safe overhead
  sweep. The result is not a promise of pixel-perfect collisions.
- `machine.gd` listens for accepted jumps, landings, product impacts, warnings,
  pickups and outcomes. Short contact marks distinguish can and belt support;
  a small open burst replaces the opaque pickup stamp behind the technician.
  The live total still uses Arcade Punch B. Existing product tumble, KO
  timing and cause-specific outcomes stay. C2 menus/results share cabinet trim
  and technician art. The logo gains depth, blank legacy Best caption is
  hidden, and the volume controls clear the brand.
- `sound.gd` synthesizes five original 24 kHz mono sounds at startup with
  private seeded noise: latch, motor pull, electrical relay, tin and impact.
  Four dedicated SFX voices cannot steal the existing voices. The motor
  backs off 12 dB for warnings and brief action windows. New layers stop on
  death/completion. No new OUT sting. The [inventory](audio-source-inventory.md)
  identifies founder-supplied SFX and Miraie's accepted unedited master.
  No stems, replacements, rejected warning sample or new license assumptions.
  Confirm commercial permission and credits before commercial release.
- **Gameplay differences: none intended.** Same Single Jump, provisional
  Takeoff, hazards, reservation checks, 0.20/0.45/1.10s electrical/ordinary/rack
  warnings, collisions, scoring, pause, Retry and controls. Standard advances
  at 0/5/10/15/25/40s and ends at 60s; endless Overload at 0/5/10/20s.
  Standard counts Refunds; Overload uses `floor(active seconds × 100) + 250 × Refunds`.
  No imported traversal
  or encounter experiment. Presentation may change perceived reaction time.

## Evidence and limits

**Matched gameplay.** Local `builds/qa/before.mp4` and `after.mp4` are
1152×648 60 fps Godot Movie Maker runs with stereo 48 kHz AAC. No immunity
or forced spawns. The same seed (6309), input policy and actual collisions
produced Refunds on ticks 777, 794 and 1707, then FRIED at 29.53s with
3,703 points. Equal recorded traces through tick 1774: SHA-256
`1e85d241d00fc85cd8dd189039a7c5abe8deddebaac6eda32ce3c0fed421bbc2`.
The sampled fields are active time, player position and velocity, Refunds,
phase, cue flags and hazard positions, not an exhaustive state comparison.
The fixed-step Standard soak also matched through the 3,600-tick cutoff
with a stationary isolated player; completion is tested separately.
Movie mode bypasses the redundant wall-clock music guard, keeping the
game timer. Compare through the hit: the wall-clock KO tail varies in offline
rendering. Full-clip mean/peak dBFS: −15.8/−2.0 before, −15.9/−1.7 after.
These levels cannot verify listening comfort, synchronization on a phone or
cue recognition. Media and logs are local only, not part of the commit.

To reproduce a capture, use a new filename and substitute `before` for
`after` to disable the remaster. For real-time stress, omit movie flags
and use `--max-fps 60 --script res://tools/qa/astra_run.gd -- after soak`.

```sh
godot --path . --write-movie builds/qa/review.avi --fixed-fps 60 --script res://tools/qa/astra_run.gd -- after movie
ffmpeg -i builds/qa/review.avi -c:v libx264 -crf 16 -pix_fmt yuv420p -c:a aac -b:a 192k builds/qa/review.mp4
godot --headless --path . --script res://tests/test_astra_remaster.gd
```

**Native frame pacing.** One paired 60s real-time sample on Apple M4 Pro,
Godot 4.7.1 Compatibility, 1152×648 capped at 60. The stress harness disables
player physics, collision layer and left failure to sustain pressure; it does
not represent a player surviving. MAX intervals use monotonic wall time between
process frames, from 20s until cutoff. Real-time runs are not frame-locked.

| 2,400 MAX intervals each | p95 ms | p99 ms | worst ms | >16.67 / >33.33 / >50 ms |
|---|---:|---:|---:|---:|
| VM-0.9.0 | 17.537 | 18.161 | 25.124 | 1,184 / 0 / 0 |
| Astra | 17.569 | 18.195 | 22.221 | 1,210 / 0 / 0 |

Separate whole-run engine deltas registered two frames above 33.33 ms
and two above 50 ms in **each** run (worst 148.357/150.000 ms). No such
stall appeared in the timed MAX sample. Worst of 37 planning events per
run: 30.260/32.727 ms; three above 16.67 ms per run. No causal attribution
or general speedup claimed. The timing pass preceded the final menu and
sprite-scale cleanup. These are not Web or physical-device benchmarks.

**Regression.** All 61 inherited test scripts plus the Astra script passed;
no previous assertions changed. The 15 new checks cover separate stores,
render surface, post-update pose registration, sweep clearance, jump, two
pickups and displayed total, Pause/Retry, stages, sound attenuation and
outcomes. Headless macOS printed a system certificate lookup diagnostic;
the malformed-save test intentionally logs a parser error. Some earlier
fast exits also reported audio resource cleanup warnings. No script failures.

**Web.** Single-thread export and nine ZIP entries verified with root
`index.html`. Chrome loaded real gameplay with zero console errors/warnings
at 1152×648 (keyboard jump, pause, Retry and OUT), 640×360 Standard bottom
deck and 844×390 Overload side controls (two simulated touches: right+jump).
Local captures: `builds/qa/1152-menu.png`, `1152-playing.png`, `1152-out.png`,
`640-touch.png`, `844-touch.png`, `old-max.png` and `overload-max.png`.
At phone scale the rack labels are small; verify the character, incoming
warnings and button spacing with real thumbs. No physical phone, Safari,
commercial clearance, subjective listening or external acceptance claimed.
The main review risks are copper vents competing with warnings, motor fatigue
and whether the changed stance remains readable on small screens.
Do not merge, publish or promote without founder and Startup Lab review.
