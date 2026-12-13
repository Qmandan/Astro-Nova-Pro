# AUDIT-CORE — calculation reliability gate before AUDIT-20

Preserve existing implementations and audit history. No new forecasting methods.
AUDIT-19 development and regression closure precedes this gate. Independent reference and physical device acceptance remain separate.

## Inventory and order
1. Native state, ephemeris integrity, object identity, flags, fallback and time conversion.
2. Natal, houses, sidereal, angular arithmetic and aspects.
3. Transit searches, secondary progressions, solar arc, solar/lunar returns.
4. Primary directions and traditional techniques.
5. Synastry, composite and Davison.
6. Hamburg, midpoint, planetary pictures, formulas, dials and native scans.
7. Asteroids, fixed stars and catalog identity.
8. Cross-module regression and Android offline verification.

## Required evidence for each implemented method
- Record implementation entry points, mathematical convention, units, input domain and reference source.
- Compare against independent published examples or independent implementations where available. Same-library comparisons are regression evidence only.
- Test boundary values, wraparound, invalid input, missing or corrupted data, reordered and duplicated identities, stale state, execution order and concurrency where applicable.
- Use controlled mutations of formulas and flags in disposable test copies to check whether tests detect meaningful errors. Never commit deliberately broken production code.
- Verify errors propagate visibly and cannot become plausible fabricated coordinates.
- Record exact test commands, tolerances, commit, reference provenance, known limitations and status.
- No green independent-reference status without evidence. Unsupported conventions remain explicitly open.

## Immediate Hamburg follow-up
Pinned per-record checks and native name checks exist. Verify whole-file provenance and digest, parser/native interpretation consistency, duplicate and reorder cases beyond the first eight slots, all direct native fictional-body callers, and protection against silent defaults. Verify valid partial results only when identity and orbital elements are demonstrably trustworthy. Do not alter the established orbital model without source evidence.

## Release gate
Keep PR review and CI tied to the actual tested commit. No merge solely because CI is green. No weakened tests, silent fallbacks or fabricated references. Record unresolved findings before proceeding to AUDIT-20.
