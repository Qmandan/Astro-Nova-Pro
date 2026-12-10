import json
import sys
import swisseph as swe

rows = []
for year in (1900, 2000, 2025, 2050):
    for lat, lon in ((0,0),(51.4666666667,0),(38.46,27.1),(-33.86,151.21),(60,-120)):
        for system in ("P","K","W","E","R","C","O","B","T","M","A","V","X","H","U","F","N"):
            cusps, angles = swe.houses(swe.julday(year,1,1,12),lat,lon,system.encode())
            rows.append(dict(year=year,lat=lat,lon=lon,system=system,houses=cusps,asc=angles[0],mc=angles[1]))
with open(sys.argv[1],"w") as f:
    json.dump(rows,f)
