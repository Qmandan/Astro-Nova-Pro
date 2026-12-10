## DE440 validation

Local Python Swiss Ephemeris 2.10.03, user-supplied linux_p1550p2650.440 linked as de440.eph.
SHA256: 29915576d0a6555766b99485ac3056ee415e86df4fce282611c31afb329ad062

1900, 1950, 2000, 2025, 2050 January 1 at 12 UT; Sun through Pluto; geocentric default flags plus SPEED. Both engine flags checked (JPL=1, Swiss=2). Swiss data from uploaded ephe-master.zip.

150 comparisons; maximum absolute differences:
- longitude (wrapped): 0.0003466343491709267 degrees
- latitude: 0.00008743566607272157 degrees
- speed: 0.00000016848144668291098 degrees/day

All below 0.01 in respective units. This is a local Python native comparison, not an Android integration test or independent astronomical truth validation. Binary not committed.
