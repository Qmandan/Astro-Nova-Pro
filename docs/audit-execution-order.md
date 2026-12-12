# Audit execution order

Approved 2026-12-11. Existing audit identifiers and historical results remain unchanged.

First release audit sequence (revised by user 2026-12-11): AUDIT-01–09 retain existing results and unresolved checks; continue AUDIT-10 (Uranian), AUDIT-11 (fixed stars and asteroids), AUDIT-16 (rectification), AUDIT-12 (horary and electional), AUDIT-19–22 (visuals and UI), AUDIT-23–25 (reference comparison, Android and release). Revisit unresolved earlier calculation dependencies before accepting rectification results. First release scope: 20 audit identifiers.

After first release: AUDIT-13–15, AUDIT-17–18 and AUDIT-26. Preserve all existing code and historical audit identifiers. Deferral does not certify deferred features; distinguish their verification status in release acceptance. No weakening of Uranian calculation acceptance criteria.

## Acceptance constraints

- All eight Hamburg hypothetical factors enabled by default, individually optional. Other planets, personal points, stars and asteroids selectable. At least 88 documented real asteroids, separate from hypothetical factors and other body classes.
- Excluded factors must not participate in equations. Persist selection profiles; display visibility is separate from calculation membership.
- Rectification uses verified primary directions, progressions, solar arcs, transits, returns and Uranian contacts. Configurable time range, event dates, factors, orbs and weights. Show candidate times, score breakdown, alternatives and sensitivity; no claim of scientifically validated birth-time determination.
- CI success alone does not establish independent reference accuracy or Android acceptance. No silent coordinate fallback or result truncation.

## Moving cardinal axes (AUDIT-10 / AUDIT-19)

User supplied three Solar Fire screenshots on 2026-12-11, including a Sun-referenced 22.5-degree cardinal display. Preserve the outer dial and original longitudes while automatically moving the pointer and relevant symmetry lines when the user selects a factor. Support planets, personal points, Hamburg factors, asteroids, midpoints and custom formula results. Keep folded harmonic dial mode separate from moving-pointer mode. Provide manual pointer movement, reference degree/minute display, selectable automatic cardinal interval (360, 180, 90, 45, 22.5 and 11.25 degrees) and configurable orb, and contact highlighting. Support single, double and triple chart layers with explicit reference layer. Do not infer exact Solar Fire line geometry or dial style from screenshots alone: verify the angular projection, pointer orientation, symmetry lines and contact rules against reference settings before claiming equivalence. Test wraparound, antipodes, rotation invariance, layer selection and touch behavior. No change to underlying astronomical longitudes.

## Asteroid glyph information (AUDIT-11 / AUDIT-19)

On tapping an asteroid glyph or its fallback label, show its verified name, catalog number, body class and astrological keywords. Support Turkish and English keywords, source attribution and editable personal keywords stored separately from sourced defaults. Never invent glyphs, identities or Wescott attributions; show unavailable keywords explicitly. Use stable numbered-body identifiers, including user-added bodies. Support classic wheels and all dial modes and layers; distinguish overlapping glyphs with a selection list. Provide a separate action to use the selected body as cardinal reference. Test touch selection, overlapping markers, missing metadata, persistence and offline operation. Astrological keywords are interpretive traditions, not established scientific properties.

Scope clarification: automatic cardinal drawing on factor selection applies to all six listed intervals, not only 22.5 degrees. Manual pointer movement remains available. Verify each interval independently.

## Post-AUDIT-10 source review (user requested 2026-12-11)

Before proceeding to the next audit, review the supplied Uranian and cosmobiology books, including Niggemann and Ebertin, against the existing implementation. Record exact source pages, equations, dial periods, orb conventions, timing keys, personal points, and worked examples; distinguish author-specific conventions and unresolved readings. Audit existing code first; add only verified missing functionality and regression tests. Do not reproduce copyrighted books or medical diagnosis/treatment claims. Preserve the approved release scope and audit identifiers.

Prepare a predictive-method catalog ordered approximately by familiarity and ease of use, from common transits, returns, secondary progressions and solar arcs through traditional, Uranian and specialized methods. This is a navigation proposal, not measured popularity or predictive accuracy. Clearly distinguish implemented, independently verified, and deferred methods. Combined analysis may display method-specific contacts and thematic overlap, never convert overlap into event probabilities. Keep calculation verification separate from interpretation. Complete this review before resuming AUDIT-11, then AUDIT-16 and AUDIT-12 in the approved order.


## First-release integrated forecasting center (approved 2026-12-12)
Preserve the existing audit order and engines. AUDIT-10 closes on verified Uranian calculations, source fixtures, contact/orb semantics and documented limitations; advanced graph work belongs to AUDIT-19/20. AUDIT-16 includes basic/advanced/expert rectification and historical event validation with separate calibration and holdout events. AUDIT-20/22 integrate verified predictive methods into topic-based date-range reports, exact contacts, orb windows, repeated contacts, shared themes and conflicting indicators. Avoid double counting correlated methods; show provenance, settings and uncertainty, never event probabilities or scientifically validated predictions. Deferred methods remain deferred. AUDIT-23/24/25 verify reference comparisons, offline/device behavior and regression coverage. AI interpretation is optional and must not invent calculations.


## Superseding V1.0 productization decision (2026-12-12)
User approved finishing AUDIT-11 then productizing existing functionality instead of adding new calculation methods. Current execution order: AUDIT-11, 19, 20, 21, 22, 23, 24, 25. AUDIT-16 and 12 join 13–15, 17–18 and 26 in post-release development; preserve all existing code and audit history. This supersedes earlier first-release ordering and new-method scope, not verification requirements.
Build a modular navigation shell with twelve destinations: Profiles, Natal, Forecasting, Uranian, Relationships, Asteroids and Stars, Rectification, Horary and Electional, Astrocartography, Advanced Astrology, Graphics, Reports. Keep future modules visible with explicit development status; never present placeholders as working calculations. Connect existing working features, share active profile and calculation settings, preserve data and preferences. Provide simple and advanced views with identical calculation accuracy. Shared chart screen supports single/double/triple layers, six dials, factor selection and information cards. Forecasting and reports integrate existing verified methods only; no new predictive engines before V1.0. Prioritize real Android APK, offline assets, device usability and regression checks. Missing sourced keywords must be explicitly labeled; never fabricate attribution.

## Medical Astrology extension (user requested 2026-12-12)
Reserve AUDIT-27 for post-V1.0 Medical Astrology. The V1.0 navigation now has thirteen destinations, adding an independent Medical Astrology destination explicitly marked as planned. Preserve the existing execution order and all existing audit identifiers. Future scope: historical traditional and Uranian symbolism, body correspondences, houses, midpoint formulas, minor-body symbolism, transit research and attributed source library. Treat these as historical and interpretive traditions, not medical evidence. Do not generate diagnoses, disease predictions, individual health-risk scores, treatment recommendations or advice to delay medical care. No new medical calculation or interpretation engine before V1.0.
