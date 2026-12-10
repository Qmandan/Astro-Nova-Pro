import math,json
from pathlib import Path
R=math.radians
D=math.degrees
norm=lambda x:x%360
err=lambda a,b:abs((a-b+180)%360-180)
rows=[]
for method in ['regiomontanus','campanus','morinus']:
 for lat in [-65,-38,0,38,65]:
  for dec in [-60,-20,0,20,60]:
   for hour in range(0,360,15):
    h,d,f=map(R,[hour,dec,lat]); scale=1 if method=='campanus' else 1/math.cos(f)
    if method=='morinus': phase=norm(hour); roots=[phase]
    else:
     phase=norm(D(math.atan2(math.cos(d)*math.sin(h),scale*(math.sin(f)*math.sin(d)+math.cos(f)*math.cos(d)*math.cos(h)))))
     p=R(phase);a=math.cos(d)*math.cos(p);b=-scale*math.cos(f)*math.cos(d)*math.sin(p);c=scale*math.sin(f)*math.sin(d)*math.sin(p);r=math.hypot(a,b)
     q=math.asin(max(-1,min(1,c/r)));shift=math.atan2(b,a);roots=[norm(D(q-shift)),norm(D(math.pi-q-shift))]
    error=min(err(x,hour) for x in roots);rows.append(dict(method=method,latitude=lat,declination=dec,hour=hour,error=error,passed=error<1e-5))
report=dict(scope='Python translation of projection/inverse equations; not Dart or classical method validation',total=len(rows),passed=sum(x['passed'] for x in rows),max_error=max(x['error'] for x in rows),cases=rows)
Path(__file__).with_name('directions_v046.json').write_text(json.dumps(report,indent=2));print({k:v for k,v in report.items() if k!='cases'})
