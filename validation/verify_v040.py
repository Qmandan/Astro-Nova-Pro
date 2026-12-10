"""Compare bundled native C against installed PySwissEph (same algorithm, not independent astronomy)."""
import ctypes as c, json, math, pathlib, subprocess, tempfile
import swisseph as s
ROOT=pathlib.Path(__file__).resolve().parents[1]
SRC=ROOT/'vendor/sweph/native/sweph/src'; DATA=ROOT/'assets/ephemeris'
D=c.c_double; I=c.c_int; P=c.POINTER(D); B=c.c_char_p
with tempfile.TemporaryDirectory() as tmp:
 lib=pathlib.Path(tmp)/'libswe.so'
 subprocess.run(['gcc','-shared','-fPIC','-O2','-o',str(lib),*[str(SRC/(x+'.c')) for x in 'swedate swehouse swejpl swemmoon swemplan sweph swephlib swecl swehel'.split()],'-lm'],check=True)
 n=c.CDLL(str(lib)); n.swe_set_ephe_path.argtypes=[B]; n.swe_set_ephe_path(str(DATA).encode()); s.set_ephe_path(str(DATA))
 n.swe_calc_ut.argtypes=[D,I,I,P,B]; n.swe_calc_ut.restype=I
 n.swe_fixstar2_ut.argtypes=[B,D,I,P,B]; n.swe_fixstar2_ut.restype=I
 n.swe_houses.argtypes=[D,D,D,I,P,P]; n.swe_houses.restype=I
 rows=[]
 def delta(a,b):return abs((a-b+180)%360-180)
 def check(kind,key,year,a,b,flags=None):
  errors=[delta(x,y) if i==0 or kind=='house' else abs(x-y) for i,(x,y) in enumerate(zip(a,b))]; rows.append(dict(kind=kind,key=key,year=year,max_error=max(errors),ok=all(math.isfinite(x) and x<=1e-7 for x in errors) and (flags is None or flags&7==2),flags=flags))
 for year in [1900,1950,2000,2025,2050,2100]:
  jd=s.julday(year,1,1,0)
  for body in list(range(10))+[11,15,16,17,18,19,20,40,41,42,43,44,45,46,47]:
   x=(D*6)(); e=c.create_string_buffer(256); f=n.swe_calc_ut(jd,body,258,x,e)
   try: y,g=s.calc_ut(jd,body,258); check('body',body,year,list(x),y,f if f==g and f>=0 else 0)
   except Exception as exc: rows.append(dict(kind='body',key=body,year=year,ok=False,error=str(exc)))
  for body in [10000+i for i in [50000,90377,90482,136199,136108,136472,28978]]:
   if body==60000:continue
   x=(D*6)();e=c.create_string_buffer(256);f=n.swe_calc_ut(jd,body,258,x,e)
   try:y,g=s.calc_ut(jd,body,258);check('asteroid',body,year,list(x),y,f if f==g and f>=0 else 0)
   except Exception as exc:rows.append(dict(kind='asteroid',key=body,year=year,ok=False,error=str(exc)))
  for star in ['Regulus','Sirius','Aldebaran','Antares','Fomalhaut']:
   for flag in [258,2306]:
    x=(D*6)();e=c.create_string_buffer(256);name=c.create_string_buffer(star.encode(),256);f=n.swe_fixstar2_ut(name,jd,flag,x,e)
    try:y,_,g=s.fixstar2_ut(star,jd,flag);check('star',star+':'+str(flag),year,list(x),y,f if f==g and f>=0 else 0)
    except Exception as exc:rows.append(dict(kind='star',key=star,year=year,ok=False,error=str(exc)))
  for lat,lon in [(38.42,27.14),(0,0),(-33.87,151.21),(65,25)]:
   for h in 'PKWE':
    x=(D*13)();a=(D*10)();f=n.swe_houses(jd,lat,lon,ord(h),x,a)
    y,b=s.houses(jd,lat,lon,h.encode());check('house',f'{lat},{lon}:{h}',year,list(x)[1:]+list(a)[:2],list(y)+list(b)[:2]);rows[-1]['ok'] &= f==0
 report=dict(reference=s.version,tolerance=1e-7,scope='Native C vs PySwissEph, shared algorithm',total=len(rows),passed=sum(r['ok'] for r in rows),rows=rows)
 (ROOT/'validation/native_comparison_v040.json').write_text(json.dumps(report,indent=2));print(report['total'],report['passed']);print([r for r in rows if not r['ok']][:10])
