# Pending Gameplay QA

This list archives gameplay observations from the visual transition. The
current VM-0.9.0 gameplay freeze applies pending external validation; see
`PROJECT_HANDOFF.md`. These are not active gates or tuning instructions.

## Refund Coin route footprint

- **Source:** external/manual observation carried into the VM-0.5.0 art audit.
- **Evidence:** some multi-coin offers have been perceived as locally clustered. The available observation is not a measured failure rate and does not isolate a specific authored template.
- **Hypothesis:** routes containing three or more coins may need an overall footprint around 35–60 percent of the usable horizontal playfield, or clearer vertical branching, to require an additional decision after the first coin.
- **Historical decision:** Startup Lab authorized one narrow final Standard Mode correction after VIS-04 external testing. That iteration kept two accessible ground coins and added a leftward low-air jump followed by an optional modest rightward tail. Simple horizontal trails and compact reward clusters were intentionally unchanged.
- **Automated result:** the revised route is collectible with the locked controller, is not completed by no input, unchanged left input, or one passive jump, and preserves a one-coin abandonment path. Three deterministic 60-second seeds retained the exact 54/55/55 offered-coin totals and 22-offer cadence from the measured baseline.
- **Then-planned manual validation:** observe whether later coins sometimes require another jump, horizontal adjustment, or continue/abandon choice, and whether the route is confusing, exhausting, or effectively automatic.
- **Visual-integration risk:** background detail, machine framing, or product art could make an already compact route harder to parse. That is a readability bug to correct visually, not automatic permission to retune the director.

## Accepted Standard baseline — 2026-09-08

Startup Lab accepted the final coin topology/spawn-safety micro-pass and
leftward conveyor visual correction for VM-0.6.0. This entry is historical.
