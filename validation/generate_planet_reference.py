import json
import sys
import swisseph as swe

swe.set_ephe_path(sys.argv[1])
rows = []
for year in (1900, 1950, 2000, 2025, 2050):
    jd = swe.julday(year, 1, 1, 12)
    points = []
    for body in range(10):
        values, flags = swe.calc_ut(jd, body, swe.FLG_SWIEPH | swe.FLG_SPEED)
        if flags & 7 != swe.FLG_SWIEPH:
            raise RuntimeError(f"Swiss file fallback: {year}, {body}, {flags}")
        points.append([values[0], values[1], values[3]])
    rows.append({"year": year, "points": points})
with open(sys.argv[2], "w") as f:
    json.dump(rows, f, indent=2)
