# Chart engine redesign (HM-01–12)

Baseline: CI 451 success, commit 232d57ac99223121c868269690d231f8ae301227.
Chart presentation is the current priority; defer new calculation methods. Preserve existing engines, data, settings, identity, and tests. CORE independent numerical audit remains open.

1. HM-01: inventory all existing result producers and chart consumers; use immutable ChartScene/ChartLayers/ChartMark snapshots where appropriate; explicit unsupported cases.
2. HM-02: consistent readable astronomical glyphs, text fallback and actual font verification on Android.
3. HM-03: true 360-degree geometry, houses, ASC/DSC/MC/IC, zodiac ticks, aspect chords.
4. HM-04: degree/minute labels, collision-aware layout, true anchors and leaders; disclose unplaced labels and provide accessible identity list.
5. HM-05: independent display filters and individual selection; never silently alter computation or discard results.
6. HM-06: six dial periods 360/180/90/45/22.5/11.25; preserve absolute longitudes and distinguish folded projection from moving axes.
7. HM-07: single/bi/tri layer rendering, distinct colors and explicit reference; preserve epoch and identity.
8. HM-08: hit testing shares painted layout, overlap chooser, full identity, available source-backed keywords, notes and aspects.
9. HM-09: preserve existing axis/time interactions and lifecycle safety; no new advanced gesture engines in this release.
10. HM-10: readable aspect lines, selected-factor highlighting and explicit aspect scope.
11. HM-11: integrate existing natal, transit, progression, solar arc, returns, relationship, Hamburg, catalog, midpoint and formula outputs where mathematically supported; do not fabricate positions for unsupported techniques.
12. HM-12: actual Flutter rendering, small portrait/landscape, light/dark, text scale, dense charts, Android physical acceptance and performance.

Gate each batch with CI. Never weaken numerical or behavioral assertions to pass a redesign; adapt navigation steps when necessary and test new paths. Keep chart first, compact controls, and direct access to all existing functionality. Do not claim mockups are working APKs. No merge or release acceptance before verified tests and user physical review.

## Mandatory Uranian orientation
All six Uranian dial periods, including 360, use fixed zero at twelve o'clock (north), independent of ASC. Classical 360 charts retain ASC-left orientation. Use explicit chart mode, not period alone, to distinguish these geometries. Project factors, ticks, moving axes, leaders and hit targets consistently; preserve absolute zodiac longitudes. Test zero, quarter periods, wrap and nonzero ASC for every dial. Preserve existing angular direction until explicitly verified against reference dial conventions.

## Professional rendering acceptance (HM02–04 joint gate)
Use a verified, redistribution-compatible astronomical glyph font with explicit text presentation; no emoji zodiac rendering. Audit glyph coverage for planets, signs, nodes, Chiron, Hamburg factors and aspects; use stable identity and readable text fallback for catalog objects without standard glyphs. Measure actual text bounds, preserve true longitude anchors, show leaders and disclose unplaced labels. Render degree/minute and retrograde status consistently. Verify ASC/DSC/MC/IC, house numbers, tick hierarchy and selected aspect chords. Require actual Android font and dense-chart screenshots in both themes; CI alone is insufficient. Solar Fire is the functional reference, not a source of copied proprietary artwork.

## Scope update: no chart feature deferral
HM12 includes chart designer and reusable templates; HM13 themes, palettes, frames and animation; HM14 export/print; HM15 numerical, visual and physical acceptance (including original HM12 gates). Keep all open until verified. Central ChartStyle is rendering-only; initial dark default preserved. Light style definition alone is not a completed theme or editor.
