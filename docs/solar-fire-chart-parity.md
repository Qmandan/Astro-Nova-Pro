# Solar Fire chart parity
User mandate: Solar Fire is the functional reference. Implement independently; do not copy proprietary fonts, artwork or code. Preserve existing engines and mobile simplicity.
Sources: https://alabe.com/ProgramDocs/SolarFire_v9.pdf (Wheel Designer p317, FAQ p513); https://alabe.com/support/faqs.asp (biwheel); https://sfx.alabe.com/features/charting/ (X capability inventory); https://alabe.com/downloads/ (dial guide and manuals).
Use v9 as initial documented geometry baseline, X as expanded feature inventory. This is an initial inventory, not certified parity.
## Acceptance matrix (all open until evidence)
- HM01–03: explicit wheel/dial mode; classical ASC-left, dial fixed zero north; configurable fixed anchor; inner chart default reference, swap layers. Verify direction against reference.
- HM02–04: glyph identity, degrees, cusps, readable placement, collision leaders, colors per point/sign/aspect.
- HM05: displayed point sets, user points, extra rings, independent computation/display settings.
- HM06: six required dial periods, extensible modulus, independent pointer and midpoint orb, source-verified geometry.
- HM07: single, dual, bi, tri; extend existing three-layer limit to four/five for X parity only after layout and data tests; explicit superimposition.
- HM08–10: point inspection, aspect grid, highlight/filter, configurable aspects/orbs, time controls.
- HM11: chart type inventory against X official charting page; existing supported producers first, missing methods separately tracked, never fake positions. Include returns, progressions, directions, relationship/locality, harmonics/transforms, traditional and Vedic chart families in gap audit.
- HM12: wheel design presets and configurable rings, lines, cusps, glyph positions, reusable page layouts, export/print; mobile readability and physical tests.
For each feature record source section, current implementation, missing behavior, numerical/geometry fixture, CI commit, and actual device evidence. Documentation is not implementation. Independent Solar Fire comparison requires actual reference output with matching settings; public manuals alone cannot certify numerical parity. No merge until user acceptance. Existing release deferrals remain visible as gaps, not silently marked complete.

## CL472 user-approved visual target
Use the approved Solar Fire-style professional wheel references as the visual acceptance target, with independently implemented glyphs and artwork. Default to a clean light chart; retain dark mode. Every natal chart must visibly identify the active person's name, local birth date, local birth time and birthplace. Also display the recorded time zone/offset, coordinates, zodiac and house system when available. Do not infer missing birthplace or local time from UTC alone. For multi-layer charts distinguish natal identity from each event/partner layer's own date, time and location. Keep the header visible in full-screen and exported chart layouts; offer explicit privacy redaction for sharing. Use synthetic profiles in fixtures, never personal records. Verify compact mobile layout, landscape, light/dark contrast, profile switching and export consistency. These are acceptance requirements, not a claim of implementation.
