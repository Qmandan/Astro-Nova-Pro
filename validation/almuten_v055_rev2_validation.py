import ast,zipfile,types as T,re,random,datetime,json,swisseph as s
from pathlib import Path
z=zipfile.ZipFile('/mnt/data/morinus-codeP37S.zip'); root=Path('/mnt/data/astro_nova_pro_v0_55_rev2/lib'); N=T.SimpleNamespace
opt=ast.parse(z.read('options.py').decode()); o=N()
for n in ast.walk(opt):
 if isinstance(n,ast.Assign):
  for t in n.targets:
   if isinstance(t,ast.Attribute) and t.attr in ['trips','terms','decans','dignityscores','housescores','sunphases','dayhourscores','seltrip','selterm','seldecan','oneruler','useexaltationmercury','orbiscuspH','orbiscuspAscMC','traditionalaspects']:
    try:setattr(o,t.attr,ast.literal_eval(n.value))
    except:pass
# Execute original reference methods, without GUI dependencies.
g={'chart':N(Chart=N(SIGN_DEG=30)), 'util':N(normalize=lambda x:x%360)}
a=ast.parse(z.read('almutens.py').decode()); h=ast.parse(z.read('houses.py').decode());
for tree,cl,methods in [(a,'Essentials',['getData']),(a,'Accidentals',['inorbsinister']),(h,'Houses',['getHousePos'])]:
 c=next(x for x in tree.body if isinstance(x,ast.ClassDef) and x.name==cl); c.body=[x for x in c.body if isinstance(x,ast.FunctionDef) and x.name in methods];
 if cl=='Houses':
  c.body[0].body=[x for x in c.body[0].body if not isinstance(x,ast.ImportFrom)]; g['_Chart']=g['chart'].Chart
 exec(compile(ast.fix_missing_locations(ast.Module(body=[c],type_ignores=[])), '<Morinus>', 'exec'),g)
g['Houses'].HOUSE_NUM=12
ref=g['Essentials']();ref.chart=N(options=o);ref.doms=[4,3,2,1,0,2,3,4,5,6,6,5];ref.exals=[0,1,-1,5,-1,2,6,-1,-1,4,-1,3];ref.tripls=[0,3,1,2]*3
src=(root/'classical.dart').read_text(); tables=[re.findall("'([^']+)'",re.search(r'const '+k+r'=\[(.*?)\];',src).group(1)) for k in ['egyptian','ptolemy']]; w=ast.literal_eval(re.search(r'defaultFigurisWeights=(\[.*?\])',(root/'figuris.dart').read_text()).group(1));
def nova(x,day,pt):
 sign=int(x//30); bound=next(int(v.split(':')[0]) for v in tables[pt][sign].split() if x%30<int(v.split(':')[1])); ids=[ref.doms[sign],(-1 if sign==5 else ref.exals[sign]),[[0,5,6],[3,1,4],[6,2,5],[3,4,1]][sign%4][not day],bound,[4,0,3,2,1,6,5][int(x//10)%7]];return [sum(w[j] for j,v in enumerate(ids) if v==i) for i in range(7)]
r=random.Random(55); counts={k:[0,0] for k in ['essential','house','phase','total','winner']}; examples=[]
def check(k,a,b):counts[k][0]+=1;counts[k][1]+=a==b
for j in range(100):
 jd=s.julday(r.randrange(1900,2026),r.randrange(1,13),r.randrange(1,28),r.random()*24); lat=r.uniform(-55,55);lon=r.uniform(-180,180); p=[s.calc_ut(jd,i)[0][0] for i in range(7)]; cus,asc=s.houses(jd,lat,lon,b'P'); day=s.azalt(jd,s.ECL2HOR,(lon,lat,0),0,15,(p[0],0,1))[1]>=0; pt=j%2;o.selterm=pt
 # independent root for common syzygy input, not testing Dart event search
 def ph(t):return (s.calc_ut(t,1)[0][0]-s.calc_ut(t,0)[0][0])%180
 hi=jd;lo=hi-.25
 while ph(lo)<=ph(hi):hi=lo;lo-=.25
 for _ in range(35):
  m=(lo+hi)/2
  if ph(m)<90:hi=m
  else:lo=m
 sy=s.calc_ut(hi,1)[0][0]; points=[p[0],p[1],asc[0],(asc[0]+(p[1]-p[0])*(1 if day else -1))%360,sy]; A=[0]*7;B=[0]*7; hh=g['Houses']();hh.cusps=[0]+list(cus)
 for x in points:
  aa=nova(x,day,pt);bb=[ref.getData(i,x,day)[0] for i in range(7)]
  for i in range(7):check('essential',aa[i],bb[i]);A[i]+=aa[i];B[i]+=bb[i]
 for i,x in enumerate(p):
  shift=[(v-(5 if k%3==0 else 3))%360 for k,v in enumerate(cus)];ha=next(k for k in range(12) if (x-shift[k])%360<(shift[(k+1)%12]-shift[k])%360);hb=hh.getHousePos(x,o,True);check('house',w[7+ha],o.housescores[hb]);A[i]+=w[7+ha];B[i]+=o.housescores[hb]
  if i>=4:
   arc=(p[0]-x)%360;pa=3 if 40<arc<80 else 2 if 30<arc<100 else 1 if 18<arc<120 else 0;pb=0; edges=[18,30,40,80,100,120]
   for k in range(5):
    orb=(edges[k+1]-edges[k])/2
    if g['Accidentals']().inorbsinister(p[0]+orb,p[0]-orb,x,edges[k]+orb):pb+=[1,2,3,2,1][k]
   check('phase',pa,pb);A[i]+=pa;B[i]+=pb
 # common day/hour rulers to isolate scoring; synthetic, not astronomical validation
 d=j%7;hr=(j*3)%7;A[d]+=7;B[d]+=7;A[hr]+=6;B[hr]+=6
 for i in range(7):check('total',A[i],B[i])
 check('winner',[i for i in range(7) if A[i]==max(A)],[i for i in range(7) if B[i]==max(B)])
 if A!=B and len(examples)<5:examples.append(dict(jd=jd,lat=lat,lon=lon,nova=A,morinus=B))
report={'charts':100,'counts_total_match':counts,'examples':examples,'limitations':'Python transcription of Dart scoring; actual Morinus methods executed; shared syzygy input and synthetic common day/hour rulers; not Dart runtime or end-to-end.'};print(json.dumps(report,indent=2));Path('/mnt/data/almuten_v055_rev2_validation.json').write_text(json.dumps(report,indent=2))
