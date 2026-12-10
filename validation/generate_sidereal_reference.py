import json
import sys
import swisseph as swe

swe.set_ephe_path(sys.argv[1])
rows = []
for year in (1900, 2000, 2025, 2050):
    jd = swe.julday(year, 1, 1, 12)
    for mode in (0,1,3,5,7):
        swe.set_sid_mode(mode)
        for system in ("P","W","E","K"):
            flags = swe.FLG_SWIEPH | swe.FLG_SPEED | swe.FLG_SIDEREAL
            planets = []
            for body in list(range(10))+[11]:
                values, returned = swe.calc_ut(jd,body,flags)
                assert returned & 7 == swe.FLG_SWIEPH
                planets.append([values[0],values[1],values[3]])
            houses, angles = swe.houses_ex(jd,38.46,27.1,system.encode(),swe.FLG_SIDEREAL)
            rows.append(dict(year=year,mode=mode,system=system,planets=planets,houses=houses,asc=angles[0],mc=angles[1],vertex=angles[3]))
with open(sys.argv[2],"w") as f:
    json.dump(rows,f)
