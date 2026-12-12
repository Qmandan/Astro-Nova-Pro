# Astro Nova Pro — repository instructions

## Scope and workflow
- Preserve existing code and working features. Never restart the project.
- Read docs/audit-execution-order.md and relevant audit closure documents before changes. Report contradictions instead of silently choosing a new scope.
- V1.0 order after AUDIT-11 development closure: AUDIT-19, 20, 21, 22, 23, 24, 25. Defer new engines in 12–18, 26–27. Do not reopen earlier audits except necessary documented fixes.
- Work on a separate branch and submit a pull request. Do not merge or push directly to main. Group related changes and tests; avoid unnecessary commits.
- Preserve offline operation and accessibility for nonexpert users. Advanced options must use the same calculation engine.
- Never commit personal birth records, private screenshot details, credentials or generated large binaries.

## Calculation integrity
- Preserve existing formulas, precision, time scales, timezone handling, ephemeris flags and documented conventions unless a reproducible defect justifies a tested fix.
- Keep calculation settings and result snapshots immutable. Separate display choices from calculation membership. Explicitly identify profile, epoch, zodiac frame, method and reference layer.
- Audit Swiss Ephemeris process-global settings, including across isolates; do not assume isolate separation guarantees native state isolation. Prevent stale asynchronous results from replacing newer profile/settings results.
- Never silently substitute missing ephemeris data or unsupported methods. Preserve strict native data gates, including 88 catalog objects, 264 reference rows and 1320 coordinate comparisons.
- Do not weaken tests, tolerances, validation gates or CI to achieve green results. Report missing dependencies and data honestly.
- Distinguish same-library numerical comparisons from independent reference validation. Solar Fire screenshots are design/reference evidence, not proof of all numerical results. Cite actual sources and conventions; never invent mappings, keywords or references.

## AUDIT-19 requirements
- Preserve legacy natal wheel behavior until replacement is tested. Extend chart_layers.dart and layered_chart_wheel.dart rather than duplicating calculation engines.
- Support single, bi and tri wheels with explicit reference layer, stable factor identity, correct angular geometry, degree ticks, ASC/MC, layer legend and clear aspect semantics. Use stable name/ID glyph mapping, not list position.
- Keep true anchors even when labels shift. Dense clusters must remain accessible through overlap selection and a list fallback. Never silently hide a factor from selection.
- Provide touch cards for supported planets, personal points, Hamburg factors, asteroids and stars, with layer, position, available sourced bilingual keywords and personal notes. Do not fabricate unavailable fields. Reuse existing catalog storage and stable identifiers.
- Six dials: 360, 180, 90, 45, 22.5, 11.25 degrees. Keep original longitude distinct from folded coordinates. Preserve existing midpoint/formula conventions and all eight Hamburg factors with individual settings.
- Moving cardinal axes: explicit reference factor/layer, manual degree/minute selection, pointer and symmetry lines independent of outer dial, configurable orb/contact display. Support existing eligible factor types; document unavailable types.
- Time controls: minute/hour/day/month/year, play/pause, explicit target epoch, cancellation and stale-result protection. Never mutate natal data when advancing forecast time. Dispose timers and controllers.
- Add geometry, widget, interaction, persistence and regression tests, including wraparound, antipodes, rotation, overlapping factors, mixed zodiac rejection, profile changes and async races.
- Do not add new forecasting methods or unrelated UI redesign in AUDIT-19. Integrate existing supported engines only.

## Acceptance
- Inspect existing CI and use its Flutter version, native setup and data preparation. Run flutter analyze, full tests including native gates, and APK build where available.
- Report exact commands, test counts, failures, skipped tests, commit SHA, changed files and remaining limitations. Include reproducible visual evidence when available.
- Distinguish development completion, CI success, independent reference acceptance and physical Android device acceptance. Do not claim any unperformed check.
- Update relevant audit documentation. Record design decisions, known gaps, migration and rollback considerations.
- Human review is required before merge. If environment setup or required data is unavailable, report the blocker rather than weakening validation.
