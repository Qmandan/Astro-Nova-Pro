import json
import sys
import swisseph as swe

rows = []
for year in (1900, 2000, 2025, 2050):
    for lat, lon in ((0,0),(51.4666666667,0),(38.46,27.1),(-33.86,151.21),(60,-120)):
        for system in ("P","K","W","E","R","C","O","B","T","M","A","V","X","H","U","F","N"):
            cusps, angles = swe.houses(swe.julday(year,1,1,12),lat,lon,system.encode())
            rows.append(dict(year=year,lat=lat,lon=lon,system=system,houses=cusps,asc=angles[0],mc=angles[1],vertex=angles[3]))
# Preserve the original 340 rows and append 4,760 diverse UTC cases.
for year in (1900, 1950, 2000, 2024, 2025, 2050, 2099):
    for month, day, hour, minute, second in (
        (1,1,0,0,0),(3,20,6,15,17),(6,21,12,30,59),
        (9,22,18,45,1),(12,31,23,59,59),(2,28,23,59,59),
        (3,1,0,0,1),(10,15,3,7,31)):
        for lat, lon in ((0,0),(51.4833333333,0),(38.46,27.1),(-33.86,151.21),(60,-120)):
            for system in ("P","K","W","E","R","C","O","B","T","M","A","V","X","H","U","F","N"):
                jd = swe.julday(year,month,day,hour+minute/60+second/3600)
                cusps, angles = swe.houses(jd,lat,lon,system.encode())
                rows.append(dict(year=year,month=month,day=day,hour=hour,minute=minute,second=second,lat=lat,lon=lon,system=system,houses=cusps,asc=angles[0],mc=angles[1],vertex=angles[3]))
with open(sys.argv[1],"w") as f:
    json.dump(rows,f)
