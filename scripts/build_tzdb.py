import pathlib,sys,json,struct,datetime as dt
from zoneinfo import ZoneInfo
root=pathlib.Path(sys.argv[1]); out=pathlib.Path(sys.argv[2]); start=-5364662400; end=4165516800; zones={}
for p in sorted(root.rglob('*')):
 if not p.is_file(): continue
 b=p.read_bytes()
 if b[:4]!=b'TZif': continue
 def header(i): return struct.unpack_from('>6I',b,i+20)
 g,s,l,n,k,c=header(0); i=44+n*5+k*6+c+l*8+s+g; g,s,l,n,k,c=header(i); i+=44
 times=struct.unpack_from(f'>{n}q',b,i); i+=8*n; idx=b[i:i+n]; i+=n
 offsets=[struct.unpack_from('>i',b,i+6*j)[0] for j in range(k)]
 with p.open('rb') as f: z=ZoneInfo.from_file(f)
 initial=int(dt.datetime.fromtimestamp(start,dt.timezone.utc).astimezone(z).utcoffset().total_seconds()); rows=[[start,initial]]
 for t,j in zip(times,idx):
  off=offsets[j]
  if start<t<end and off!=rows[-1][1]: rows.append([t,off])
 zones[str(p.relative_to(root))]=rows
out.write_text(json.dumps({'version':'2026f','start':start,'end':end,'zones':zones},separators=(',',':')))
print(len(zones),sum(map(len,zones.values())))
