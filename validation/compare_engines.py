"""Strict backend audit. Run: python validation/compare_engines.py /path/to/ephe [de431.eph]."""
import json, sys, math
from pathlib import Path
import swisseph as s
path=Path(sys.argv[1]).resolve(); jpl=sys.argv[2] if len(sys.argv)>2 else 'de431.eph'
rows=[]
for jd in [2440587.5,2451545.,2460676.5]:
 for body in [*range(10),11,17,18,19,20,15,16,10433,100377]:
  for name,flag in [('moshier',4),('swiss',2),('jpl',1)]:
   r=dict(jd=jd,body=body,requested=name)
   try:
    s.close(); s.set_ephe_path(str(path)); s.set_jpl_file(jpl)
    x,f=s.calc_ut(jd,body,flag|s.FLG_SPEED)
    r.update(flags=f,actual={1:'jpl',2:'swiss',4:'moshier'}.get(f&7,'unknown'),longitude=x[0],latitude=x[1],speed=x[3],status='accepted' if f&7==flag and all(map(math.isfinite,x)) else 'fallback')
   except Exception as e:r.update(status='error',error=str(e).replace(str(path),'EPHE_PATH'))
   rows.append(r)
comparisons=[]
for i in range(0,len(rows),3):
 a,b,c=rows[i:i+3]
 for other in [b,c]:
  if a['status']==other['status']=='accepted':
   comparisons.append(dict(jd=a['jd'],body=a['body'],engine=other['requested'],longitude_delta=abs((a['longitude']-other['longitude']+180)%360-180),speed_delta=abs(a['speed']-other['speed'])))
result=dict(version=s.version,rows=rows,comparisons=comparisons)
Path(__file__).with_name('engine_comparison.json').write_text(json.dumps(result,indent=2))
from collections import Counter
print(Counter((r['requested'],r['status']) for r in rows)); print('comparisons',len(comparisons))
