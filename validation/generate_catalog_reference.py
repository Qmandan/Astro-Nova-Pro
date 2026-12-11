import sys,json,hashlib
from pathlib import Path
import swisseph as s
p=Path(sys.argv[1]); s.set_ephe_path(str(p)); cases=[]; errors=[]
objects=[(n,None) for n in [1,2,3,4,2060,5145,28978,50000,90377,136108,136199,136472]]+[(None,n) for n in [',alLeo',',alCMa',',alTau',',alSco',',alPsA']]
for jd in [2440587.5,2451545.,2460676.5]:
 for n,star in objects:
  try:
   def calc(flags):
    if n is None:
     x,_,f=s.fixstar2_ut(star,jd,flags)
    else: x,f=s.calc_ut(jd,{1:17,2:18,3:19,4:20,2060:15,5145:16}.get(n,10000+n),flags)
    return x,f
   x,f=calc(258); y,g=calc(2306)
   cases.append(dict(jd=jd,number=n,star=star,longitude=x[0],latitude=x[1],speed=x[3],ra=y[0],declination=y[1],flags=f,eq_flags=g,accepted=n is None or bool(f&2 and g&2)))
  except Exception as e: errors.append(dict(jd=jd,number=n,star=star,error=str(e).replace(str(p),'EPHE_PATH')))
hamburg=[]
for jd in [2415020.5,2440587.5,2451545.,2460676.5,2488069.5]:
 for n in range(40,48):
  x,flags=s.calc_ut(jd,n,260)
  assert flags&4, (jd,n,flags)
  hamburg.append(dict(jd=jd,number=n,longitude=x[0],speed=x[3]))
result=dict(hamburg=hamburg,version=s.version,files={str(f.relative_to(p)):hashlib.sha256(f.read_bytes()).hexdigest() for f in p.rglob('*') if f.is_file() and f.suffix in ['.se1','.txt']},cases=cases,errors=errors)
Path(__file__).with_name('catalog_reference.json').write_text(json.dumps(result,indent=2))
print('cases',len(cases),'accepted',sum(r['accepted'] for r in cases),'errors',len(errors))
