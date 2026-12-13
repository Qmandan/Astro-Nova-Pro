# SF-REF-01: inspected local source inventory
Reference mandate covers calculation and rendering, independent implementation.
Local ZIP inspection (no private chart contents copied):
User Files: 2357 files, 162 WH1–5, 212 DI1–5, 217 PAG, 37 ASP, 31 PTS, 1100 SE1.
SolarFire9: 1344 files, 148 WH1–5, 187 DI1–5, 226 PAG, 38 ASP, 30 PTS.
Both archives contain binary dial templates with readable header descriptions:
Dial360.di1 (962 bytes): Cosmo Dial - 360 Degrees
Dial90.di1 (962): Simple Dial - 90 Degrees
Dial45.di1 (962): Simple Dial - 45 Degrees
Dial225.di1 (962): Simple Dial - 22.5 Degrees
Dial180L.di1 (2964): Special Dial - 180 Degrees 0 Left
These headers establish template variants, not binary field semantics or rotation direction. Default Uranian zero north per user; optional anchor variants later. Classical ASC left remains distinct.
SolarFire9/Solfire.chm: 3250471 bytes, ITSF header verified; help contents not yet extracted.
Uploaded swedll32.dll SHA256: 05072f167b048c73a4a76d98b0a849683bcb57a4d4b2b0755fa1f627928da456. Windows binary not executed; version, flags and numerical parity unverified.
Next: read official manual/help sections, inspect ASP/PTS settings, map calculation conventions (time, zodiac, houses, nodes, ephemeris, predictive methods), compare matching reference fixtures; then implement geometry and renderer with independent tests. Do not infer binary fields from offsets alone. Do not commit proprietary assets or personal charts. No parity acceptance from inventory alone.
