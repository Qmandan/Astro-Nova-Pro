import swisseph as s, datetime as d, random, json, pathlib
rng=random.Random(55)
def event(t,k,lat,lon):
 r,v=s.rise_trans(t,0,k|s.BIT_DISC_CENTER|s.BIT_NO_REFRACTION,(lon,lat,0),0,15,s.FLG_MOSEPH);return v[0] if r==0 else None
def midnight(t,o):return int(t+o+0.5)-0.5-o
def candidate(t,lat,lon,o):
 m=midnight(t,o);rs=sorted(set(x for i in range(-2,3) if (x:=event(m+i,1,lat,lon)) is not None));ss=sorted(set(x for i in range(-2,3) if (x:=event(m+i,2,lat,lon)) is not None));a=max(x for x in rs if x<=t);b=min(x for x in rs if x>t);c,=[x for x in ss if a<x<b];assert b-a<=1.5
 return a,int((t-a)*12/(c-a)) if t<c else 12+int((t-c)*12/(b-c))
def reference(t,lat,lon,o):
 m=midnight(t,o);a=event(m,1,lat,lon);c=event(m,2,lat,lon)
 if t<a:a=event(m-1,1,lat,lon);c=event(m-1,2,lat,lon);b=event(m,1,lat,lon)
 else:b=event(m+1,1,lat,lon)
 return a,int((t-a)*12/(c-a)) if t<c else 12+int((t-c)*12/(b-c))
match=0;fail=[]
for i in range(1000):
 lat=rng.uniform(-60,60);lon=rng.uniform(-179,179);o=round(lon/15)/24;t=s.julday(2025,1,1)+rng.random()*364
 if i%2==0:t=event(t,1 if i%4==0 else 2,lat,lon)+rng.uniform(-10,10)/1440
 try:
  a=candidate(t,lat,lon,o);b=reference(t,lat,lon,o);ok=abs(a[0]-b[0])<1e-7 and a[1]==b[1];match+=ok
  if not ok:fail.append([i,a,b])
 except Exception as e:fail.append([i,str(e)])
polar=0
for lat in [70,80,-70,-80]:
 for month in [6,12]:
  try:candidate(s.julday(2025,month,21),lat,0,0)
  except (ValueError,AssertionError):polar+=1
out=dict(samples=1000,matches=match,failures=fail,polar_rejected=polar,limitations='Python mirror, shared Moshier, not Dart or full Morinus; local offset fixed for each case')
pathlib.Path(__file__).with_suffix('.json').write_text(json.dumps(out,indent=2));print(out)
