"""Audit local ephemeris data without accepting silent fallback."""
import argparse, json, math, hashlib
from pathlib import Path
import swisseph as swe

def audit(path):
    path=Path(path).resolve()
    if not path.is_dir(): raise ValueError('Ephemeris directory does not exist')
    files={}
    for p in sorted(path.rglob('*')):
        if p.is_file() and p.suffix.lower() in {'.se1','.txt','.eph'}:
            with p.open('rb') as f: digest=hashlib.file_digest(f,'sha256').hexdigest()
            files[str(p.relative_to(path))]={'bytes':p.stat().st_size,'sha256':digest}
    rows=[]
    for year in (1900,1970,2000,2025,2100):
        for month,day in ((1,1),(7,1),(12,31)):
            jd=swe.julday(year,month,day,12)
            for kind,obj in [('body',n) for n in [*range(10),15,16,17,18,19,20,10433,100377,146199]]+ [('star',n) for n in [',alLeo',',alCMa',',alTau',',alSco',',alPsA']]:
                r={'date':f'{year:04}-{month:02}-{day:02}','kind':kind,'object':obj}
                try:
                    swe.close(); swe.set_ephe_path(str(path))
                    if kind=='star' and not (path/'sefstars.txt').is_file(): raise ValueError('Local sefstars.txt missing')
                    if kind=='star': x,_,flags=swe.fixstar2_ut(obj,jd,swe.FLG_SWIEPH|swe.FLG_SPEED)
                    else: x,flags=swe.calc_ut(jd,obj,swe.FLG_SWIEPH|swe.FLG_SPEED)
                    r.update(flags=flags,longitude=x[0],latitude=x[1],speed=x[3],status='accepted' if flags&7==swe.FLG_SWIEPH and all(map(math.isfinite,x)) else 'rejected')
                except Exception as e: r.update(status='error',error=str(e).replace(str(path),'EPHE_PATH'))
                rows.append(r)
    swe.close()
    return {'version':swe.version,'files':files,'rows':rows,'summary':{k:sum(r['status']==k for r in rows) for k in ('accepted','rejected','error')}}

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('directory');p.add_argument('--output',default='strict_data_audit.json');a=p.parse_args()
    report=audit(a.directory);Path(a.output).write_text(json.dumps(report,indent=2));print(report['summary'])
    raise SystemExit(0 if all(r['status']=='accepted' for r in report['rows']) else 2)
