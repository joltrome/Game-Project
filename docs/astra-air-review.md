# GET CANNED! — Astra Stage 2.1 / Return Lift

22 December 2026 · founder comparison only · experiment/astra-stage-2-1

## Decision and hypothesis

The founder liked Stage 2 but reported frequent drift out of the arrows.
Startup Lab retained the experiment, not its balance or production adoption.
Test whether easier entry leaves meaningful steering, Refund and return choices.
Stage 2 was pushed and verified by fetching experiment/astra-stage-2 at
d706b834273926c9aeaecb933f9a43b56401c87f before finalizing this work.
VM-0.9.0 (7ca3dd2), Stage 1 (42eca72) and Stage 2 have separate checkouts.

## Run the comparison

Use Godot 4.7.1 F6 on scenes/experiments/astra_air_review.tscn, not F5.
Or use the single-threaded Web Astra Air Review export:

~~~sh
python3 -m http.server 0 --bind 127.0.0.1 --directory "/Users/jeromenicholaz/Documents/GameProject/get-canned-astra-stage21/builds/air"
~~~

Open the printed HTTP address on this Mac. Stop with Ctrl+C. The ignored ZIP
is builds/GET-CANNED-ASTRA-STAGE2-1-web.zip. No upload. To reproduce from
this checkout after import, use Godot --headless --path . --export-release
"Web Astra Air Review" builds/air/index.html with the output directory present.

Play → Select Mode → A or B by key or tap, then choose Standard or Overload.
A is initially selected. Retry keeps the choice, Menu → Play lets you change it.
Comparative score writes are disabled. The results template still has a best
placeholder; ignore it. Audio preferences use a separate review file.

Start with the same mode in each. Tap Jump under the grille to decline.
Next, hold Jump as you rise into the open fan. Try neutral, reverse once,
then aim at the mint tread. Release Jump and jump again from solid footing
if you want the high Refund. Watch the amber segments and live rail; choose
when to leave. Try B first on a phone. Note misses, unintended catches,
whether you could abandon a trip and whether the return was your choice.

## Controlled changes

- Both: port x = 584 / 400 / 532 / 448; upward crossing y=474 with Jump held.
  One activation per opportunity. First opens at 1s; same restock and
  D3 reservation guards, up to 4.4s to enter. Same -1020 px/s impulse,
  y=332 one-way tray, 172 px span and 2.10s duration. Three unchanged sockets,
  original scoring, Single Jump, belt and hazards. No added sound or controls.
- A: original ±58 px centre test and unmodified horizontal carry.
- B: ±80 px = painted half-grille 64 + half-body 16. No pre-entry force.
  Neutral while holding Jump sets vx to 5 × horizontal error toward the vent,
  limited to ±110 px/s for at most 0.18s; then stops the correction. Steering
  ends centring permanently for that ride. Reversing cancels opposing carry
  before the next movement step, then normal 1400 px/s² air acceleration
  applies. Neutral after steering brakes at 2100 px/s² on the initial rise.
  No assistance after apex, on subsequent jumps, or on descent. No x snap,
  aim toward the deck or added platform support.
- Identical review art: mint cooling fans and upward ribbons, louvres close
  on launch. Dashed tray preview, 0.18s extension, solid tread on activation,
  amber segment countdown in the last 0.60s. A 0.15s runner retracts without
  a tread or collision. Reduced motion stops rotation and moving ribbons and
  skips extension/retraction travel. Original Stage 2 scene keeps its artwork.

## Evidence, not balance conclusions

At 60 Hz, a centred leftward opening jump crossed 65.8 px left of centre.
A temporary physics probe compared the launch with setting vy to -840 for
six ticks starting at capture. Peak centre y was 264.9 vs 266.6; both came
back through deck height on tick 37. Seven ticks instead reached y253.3
and returned on tick 40. The sustained version did not correct sideways
drift. Kept the single impulse to avoid changing vertical timing.

tests/test_astra_air.gd fixes each port index at opening pressure and sets
initial x offsets -56/-28/0/28/56, then uses ordinary Godot input and physics.
This is a coverage grid, not players or random probabilities.

| Per condition | A | B |
|---|---:|---:|
| Left / neutral / right catches out of 20 each | 8 / 12 / 12 | 12 / 16 / 16 |
| Total catches | 32/60 | 44/60 |
| Centred neutral mean absolute x error 200ms after catch | 68.16 px | 13.98 px |
| Centred neutral landings / first pickups across 4 | 2 / 2 | 0 / 2 |
| All 20 no-steer starts: boardings / upper pickups | 6 / 10 | 2 / 10 |

Last row: separate local edge probe, same offsets, held Jump for 58 ticks.
An initial ±74 test missed a centred leftward crossing at -79.28 px when
the belt ran at 255 px/s. Matching the painted grille caught all 12 centred
B trials at this cap. This isolates speed, not a full MAX hazard fixture.
The pilot and edge probe are local diagnostics under builds/qa.

Overload, seed 6309, 60 Hz, tools/qa/astra_run.gd with arguments
"air 740 climb" and "air 740 climb assisted": A matched the old Stage 2
climb trace through tick 1208. B boarded 4 times, collected 11 upper Refunds
and had 5 sweep passes underneath before electrical death at tick 1733.
A boarded twice for 6 before electrical death. The steering policy reacts
to position; these are not identical input streams or comparable survival
rates. Without climb, A and B traces matched through tick 1774, 3 Refunds.
Neither test proves the absence of safe loops. Edge-aligned launches can
still intersect a socket or land naturally. No reward retuning.

## Validation and limitations

- Full suite 64/64 once. Final grille-width change: reran focused Astra air
  (29 checks), original return and remaster scripts, traces and browser checks.
  Covered reversal, decline, deliberate departure, all four landings,
  warning support and expiry, pause/retry, OUT, remastered KO, no record writes.
- Chrome: rendered desktop Standard 1152×648, emulated touch Standard 640×360
  and Overload 844×390, including simultaneous Right + Jump. Checked selector,
  actual gameplay pixels and tray. Nine ZIP members passed CRC. No page errors.
  Desktop reported WebGL INVALID_OPERATION bindBuffer and bufferSubData
  between Retry and OUT results, as in prior desktop testing. Results still
  appeared. No touch warnings on shorter paths. Root cause unresolved.
  Godot logged local certificate/editor settings restrictions and some
  resource-in-use/ObjectDB exit warnings; no gameplay script failures.
- Local builds/qa/original.mp4 and assisted.mp4 are actual Godot Movie Maker
  gameplay, 1152×648 at 60 Hz with game audio, automated steering, not human
  runs or reconstructed replays. Offline recording bypasses the real-time
  music warm-up gate only. Recorded before the final 6 px catch adjustment;
  both full climb traces matched their pre-adjustment versions. See also
  1152-selected.png, 1152-deck.png, tray-amber.png and the touch captures.
- Still pending: physical phone, perceived steering, visual comprehension,
  sound, balance and founder preference. No merge, publication or next phase.
