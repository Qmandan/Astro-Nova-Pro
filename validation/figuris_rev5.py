import swisseph as s, random, json, pathlib, math
from scipy.optimize import brentq
r=random.Random(555); s.set_ephe_path(str(pathlib.Path(__file__).resolve().parents[1]/'assets/ephemeris'))
def phase(t,flag):
 a,fa=s.calc_ut(t,0,flag); b,fb=s.calc_ut(t,1,flag)
 assert fa&flag and fb&flag
 return (b[0]-a[0])%360
def search(t,flag):
 q=phase(t,flag)
 for _ in range(160):
  lo=t-.25; a=phase(lo,flag); target=0 if q<180 else 180
  if (q-target)%360 <= (q-a)%360:
   l,h=lo,t
   while (h-l)*86400>1:
    m=(l+h)/2
    if (phase(m,flag)-target)%360<90:h=m
    else:l=m
   return h,target
  t,q=lo,a
 raise ValueError('no event')
def reference(t,flag):
 f=lambda x: math.sin(math.radians(phase(x,flag)))
 for i in range(1,81):
  a=t-i*.5;b=a+.5
  if f(a)*f(b)<=0:
   z=brentq(f,a,b,xtol=1e-9);return z,0 if math.cos(math.radians(phase(z,flag)))>0 else 180
 raise ValueError('no root')
maxerr=0; count=0; cross=0; systems={}; fallback=0
for flag in [s.FLG_MOSEPH,s.FLG_SWIEPH]:
 for i in range(100):
  t=s.julday(1900,1,1)+r.random()*46000
  a,k=search(t,flag); b,j=search(a-2/86400,flag)
  for x,y,start in [(a,k,t),(b,j,a-2/86400)]:
   z,v=reference(start,flag);err=abs(x-z)*86400;assert err<=1.01 and y==v;maxerr=max(maxerr,err);count+=1
  assert j!=k and b<a
for code in [b'P',b'K',b'W',b'E']:
 n=0; bad=0
 for i in range(500):
  t=s.julday(1900,1,1)+r.random()*46000;lat=r.uniform(-65,65);lon=r.uniform(-180,180)
  c,_=s.houses(t,lat,lon,code); sh=[(x-(5 if j%3==0 else 3))%360 for j,x in enumerate(c)]
  spans=[(sh[(j+1)%12]-sh[j])%360 for j in range(12)]
  if abs(sum(spans)-360)>1e-7 or min(spans)<1e-9:
   bad+=1;sh=list(c)
  for j in range(12):
   for d,expected in [(-1e-6,(j-1)%12),(1e-6,j)]:
    x=(sh[j]+d)%360; hits=[k for k in range(12) if (x-sh[k])%360<(sh[(k+1)%12]-sh[k])%360];assert hits==[expected];n+=1
 systems[code.decode()]={'charts':500,'boundary_checks':n,'invalid_shifted_charts':bad};fallback+=bad
out={'syzygy_checks':count,'max_error_seconds':maxerr,'house_systems':systems,'invalid_shifted_charts':fallback,'limitations':'Python algorithm port, common Swiss library per root comparison; not Dart or full Morinus/Solar Fire; latitude +/-65'}
pathlib.Path(__file__).with_suffix('.json').write_text(json.dumps(out,indent=2));print(out)
