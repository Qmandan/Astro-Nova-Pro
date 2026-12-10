import hashlib
import pathlib
import sys
import tempfile
import swisseph as swe

source = pathlib.Path(sys.argv[1]).resolve()
with source.open("rb") as f:
    digest = hashlib.file_digest(f, "sha256").hexdigest()
assert digest == "29915576d0a6555766b99485ac3056ee415e86df4fce282611c31afb329ad062", digest
with tempfile.TemporaryDirectory() as folder:
    pathlib.Path(folder, "de440.eph").symlink_to(source)
    swe.set_ephe_path(folder)
    swe.set_jpl_file("de440.eph")
    for year, month, expected in [(1549,1,4),(1550,7,1),(1900,1,1),(2000,1,1),(2050,1,1),(2650,1,1),(2651,1,4)]:
        jd = swe.julday(year, month, 1, 12)
        for body in list(range(10)) + [swe.TRUE_NODE]:
            values, flags = swe.calc_ut(jd, body, swe.FLG_JPLEPH | swe.FLG_SPEED)
            assert flags & 7 == expected, (year, body, flags)
        print(year, month, "11 checks passed", expected)
    swe.close()
