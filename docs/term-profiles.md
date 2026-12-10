# Term profile provenance

| Profile | Reference | Status |
|---|---|---|
| egyptian | Solar Fire 9 User Guide (2014), pp. 454–455, Egyptian terms | Reference-tested |
| solarFirePtolemaic | Same manual, section 10.12.3.2, Ptolemaic terms | Independent compatibility profile; reference-tested |
| lilly1647 | Christian Astrology (1647), p. 104; Deborah Houlding, Ptolemy’s Terms & Conditions, fig. 1 | Historical verification incomplete; currently numerically identical to Solar Fire |
| legacyPtolemy | Existing application table | Compatibility only; not an authenticated historical edition |

## Open historical questions

- Taurus: the reported printed Saturn endpoint of 20 after 22 is invalid as a cumulative endpoint. Current code uses 26, supported by the Solar Fire manual. Verify the original Lilly planet-specific text independently before declaring historical correction proven.
- Sagittarius: reported 19 versus 20 Mercury endpoint discrepancy requires original-text verification. Do not change the current 19 endpoint without evidence.
- Reported Mercury discrepancies in Leo and Virgo require primary-source inspection.
- Gemini: Houlding explicitly documents Lilly's Saturn-then-Mars sequence versus modern Tetrabiblos editions.

## Policy

Keep source-specific tables independent. Do not silently reconcile historical variants. Preserve Egyptian default and legacy compatibility. The Solar Fire manual describes zero-based half-open intervals and an optional first-degree reassignment to the preceding sign; both are implemented and reference-tested. Passing manual-based tests does not establish fidelity to every historical edition or to a running Solar Fire installation.

## Supported scope (V0.57)

Egyptian remains the default. Solar Fire Ptolemaic and Lilly-compatible scoring remain selectable; the latter is not claimed to be a fully authenticated 1647 transcription. Custom tables remain optional. Legacy Ptolemy is retained for compatibility only. Robbins, Houlding and Chaldean are outside the active feature scope by user decision; experimental Chaldean code is not exposed as a selectable profile. CI #97 passed mixed custom/built-in comparisons; CI #100 passed the current suite. Android device storage validation remains outstanding.
