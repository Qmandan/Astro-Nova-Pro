# Release scope decision — 2026-12-12

User explicitly defers new Hermes/CosmosX-style advanced chart interactions until after the Android V1 release. This decision supersedes any release-blocking acceptance criteria for new interactions below. Preserve existing implemented chart features and their correctness tests. Existing functional defects, calculation integrity, AUDIT-CORE and original V1 release gates remain in scope. The following requirements are retained as a post-V1 backlog, not prerequisites for V1.

# AUDIT-19 — Interactive research workbench

User requirement: a chart is an interactive research surface, not merely a rotatable picture. Hermes and CosmosX are user-described UX references; their exact behavior has not been independently verified.

## Shared interaction contract
- Stable selection by layer and factor identity, not label or screen position. Direct touch on factors, houses, signs, aspects and supported midpoint markers; resolve overlapping targets with a chooser.
- Selection highlights actual computed relationships only. Inspect coordinates, houses, aspect type, orb, midpoint/formula contacts and provenance in a contextual panel without leaving the chart. Unsupported data must be explicitly unavailable.
- Allow two-factor angular measurement, selection-based alignment, independent moving research axes, and independent layer visibility. Distinguish view rotation, dial pointer movement and actual time recalculation.
- Pan, pinch zoom, optional rotation, reset and accessible non-gesture controls. Preserve readable glyphs and accurate transformed hit testing. Do not mutate astronomical longitudes or houses through view transforms.
- Shared interaction state across supported natal, predictive, relationship, catalog and six Uranian dial views. Preserve existing calculation conventions and immutable snapshots. Separate display filters from calculation filters.
- Time changes must use the existing calculation engine, reject stale results and show calculation errors. No invented contacts or interpretation data.
- Contextual personal notes use stable identities and existing persistence; no private data in test fixtures.

## Acceptance
Widget and geometry tests for transformed hit targets, overlap selection, cross-layer identities, actual aspect highlighting, angle wraparound, reset, visibility, and selection invalidation after recalculation. Verify gesture conflicts and readability on physical Android devices. Preserve all existing native and regression tests. Implement in bounded increments; no new forecasting engines or weakening of AUDIT-CORE gates. This document specifies requirements, not completed implementation.

## Direct circular drag (user video reference)
Support direct one-finger angular dragging on the chart ring, continuously following the touch angle around the chart center in both directions. No mandatory slider. Distinguish tap from drag with a movement threshold; avoid jumps across 0/360 and near the center. Preserve pinch zoom, readable glyphs and transformed hit testing. Keep view rotation, research-axis movement and time recalculation separate. Test gesture arbitration and physical Android behavior. Exact Hermes internal gesture mode is unverified.
