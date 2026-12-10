import swisseph as s, random, math, json, pathlib
r=random.Random(554); maxerr=0; matches=0; bounds=0
for i in range(1000):
 t=s.julday(1900,1,1)+r.random()*46000; u=t+r.uniform(0,15); lat=r.uniform(-65,65); lon=r.uniform(-180,180)
 ra,dec,*_=s.calc_ut(t,1,s.FLG_MOSEPH|s.FLG_EQUATORIAL)[0]
 alt=s.azalt(u,s.EQU2HOR,(lon,lat,0),0,15,(ra,dec,1))[1]
 h=math.radians((s.sidtime(u)*15+lon-ra)%360); p=math.radians(lat); d=math.radians(dec)
 ref=math.degrees(math.asin(math.sin(p)*math.sin(d)+math.cos(p)*math.cos(d)*math.cos(h)))
 maxerr=max(maxerr,abs(alt-ref));matches+=(alt>=0)==(ref>=0)
for i in range(12):
 c=[(350+j*30)%360 for j in range(12)]; c=[(x-(5 if j%3==0 else 3))%360 for j,x in enumerate(c)]
 def house(x):return next(j for j in range(12) if (x-c[j])%360<(c[(j+1)%12]-c[j])%360)
 for delta,expected in [(-1e-6,(i-1)%12),(0,i),(1e-6,i)]:
  assert house((c[i]+delta)%360)==expected;bounds+=1
out={'horizon_samples':1000,'horizon_matches':matches,'max_altitude_error_deg':maxerr,'equal_house_boundary_tests':bounds,'limitations':'Python Swiss Moshier and independent spherical formula; not Dart, not full Morinus; equal spaced cusps only'}
pathlib.Path(__file__).with_suffix('.json').write_text(json.dumps(out,indent=2));print(out)
