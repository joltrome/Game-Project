# Central Refund Counter — Variant B review

**Evidence:** The founder selected Work's Arcade Punch preview for playable
review. The reported Overload stuck-zero symptom was not reproduced on the
parent: real Area2D pickups advanced desktop 0→1 and brought the mobile
readout to 3 on subsequent pickups. Legacy mobile text is copied from the
HUD each frame; the new visible number reads the director immediately on
its accepted-score signal. This does not diagnose the original recording.

**Decision:** Enable Variant B only in the dedicated review preset. The
parent is VM-0.8.2.1 (`89b000820471c0ce4263a85e115f7e5a303dde15`): it retains
the perch fix without VM-0.8.3 encounter scheduling. Single Jump remains
default. VM-0.8.3 (`3044658`) remains separate; the rejected scoreboard was
not imported.

**Hypothesis:** A brief central punch makes pickups easier to register
without diverting attention from the next hazard or masking phase cues.

**Result:** Both modes use the production C2 glyph atlas, one visible
Refund value, and the existing pickup sound. Each accepted signal reads
the true total and restarts one bounded envelope. Pause hides and freezes
it; Resume retains the count; Retry starts at 00. Score formulas and both
record stores are unchanged.

| Elapsed since pickup | Desktop ink | Mobile ink | Color |
|---|---:|---:|---|
| 0–55 ms | 81 px | 45 CSS px | Gold |
| 55–108 ms | 63 px | 36 CSS px | Gold |
| 108–155 ms | 45 px | 18 CSS px | Gold |
| 155–160 ms | 54 px | 27 CSS px | Gold |
| 160 ms onward | 54 px | 27 CSS px | Cream |

Source: `/Users/jeromenicholaz/.codex/.chatgpt-projects/g-p-6a620f9598f48191b1f5f1a94286b5cd/artifacts/vm0821_game_feel/study.md`, `index.html` and `compare.mp4`.
Sizes and timings match the executable Variant B preview and are sampled
at display refresh. Desktop pivot (576,42), 310×86 plate, and three-digit
reserve keep the punch above the rack. Beyond three digits scale is capped
to fit. Standard timer moves right; Overload Score remains left and survival
moves right. Mobile bottom deck centers Refunds between the controls with
clock/Score flanking; the wide layout uses the space above the monitor.

## Play and verify

One review export: `builds/CENTRAL-REFUND-ARCADE-PUNCH-REVIEW/index.html`.
If needed, serve it from the repository with
`python3 -m http.server 8194 --bind 127.0.0.1 --directory builds`.
Click to focus, Clock In, and try both modes. Collect coins close together,
pause, resume, and retry. Check whether you see the increase without looking
away from the next hazard. Repeat on a physical landscape phone and once
with sound off. If the zero issue recurs, capture the mode, viewport and
pickup showing both Refunds and Overload Score.

All 58 headless test scripts passed on the review branch. The final focused run
passed all 18 checks, covering real Area pickups, 09→10 and 99→100, exact phase
boundaries, three-digit peak/caption clearance, Pause/Resume/Retry, and
Overload Score agreement. The Web export loaded over local HTTP with no
Chrome console or page errors. Actual gameplay pixels were inspected in
both modes at desktop 1152×648, deck 640×360 and side-wing 844×390 sizes.
Physical phone readability, phase-cue recognition,
Bluetooth audio latency and subjective distraction remain unverified.

Changed the central counter, live HUD, touch layout and session wiring,
one Web preset, focused tests, and project docs. No artwork, audio, score,
store, director, movement, hazard or scheduler changes.
