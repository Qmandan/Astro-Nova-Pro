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
