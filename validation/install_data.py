"""Offline installer for user-supplied Swiss Ephemeris files. Never overwrites."""
import argparse, hashlib, json, re, shutil, tempfile
from pathlib import Path

def relative(name):
    name=name.lower()
    if name in ('sefstars.txt','seasnam.txt') or re.fullmatch(r'se(?:pl|mo|as)_m?\d+\.se1',name) or re.fullmatch(r'de\d+\.eph',name): return Path(name)
    m=re.fullmatch(r'(?:se(\d{5})|s(\d{6,}))s?\.se1',name)
    if m: return Path(f'ast{int(m[1] or m[2])//1000}')/name
    return None

def digest(p):
    with p.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()

def install(source,dest):
    source,dest=Path(source).resolve(),Path(dest).resolve()
    if not source.is_dir() or source==dest or source in dest.parents: raise ValueError('Separate source and destination directories required')
    dest.mkdir(parents=True,exist_ok=True)
    rows=[]
    for p in sorted(source.rglob('*')):
        if not p.is_file() or p.is_symlink(): continue
        rel=relative(p.name)
        if rel is None: continue
        target=dest/rel; row={'file':str(rel)}; rows.append(row)
        try:
            if not target.resolve().is_relative_to(dest): raise ValueError('Unsafe destination')
            with p.open('rb') as f: prefix=f.read(256).strip().lower()
            if not prefix or prefix.startswith((b'<',b'version https://git-lfs')): raise ValueError('Invalid or empty file')
            if p.suffix.lower()=='.se1' and not prefix.startswith(b'swiss ephemeris'): raise ValueError('Invalid Swiss header')
            sha=digest(p); row['sha256']=sha
            if target.exists():
                row['status']='unchanged' if digest(target)==sha else 'conflict'; continue
            target.parent.mkdir(parents=True,exist_ok=True)
            if shutil.disk_usage(target.parent).free < p.stat().st_size: raise OSError('Insufficient disk space')
            with tempfile.NamedTemporaryFile(dir=target.parent,delete=False) as f: temp=Path(f.name)
            try:
                shutil.copyfile(p,temp)
                if digest(temp)!=sha: raise ValueError('Copy checksum mismatch')
                # Hard link publishes without overwriting a concurrent installation.
                target.hardlink_to(temp)
                row['status']='installed'
            finally: temp.unlink(missing_ok=True)
        except Exception as e: row.update(status='error',error=str(e))
    return rows

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__); parser.add_argument('source'); parser.add_argument('destination'); args=parser.parse_args()
    rows=install(args.source,args.destination); print(json.dumps(rows,indent=2)); raise SystemExit(2 if any(r['status'] in ('error','conflict') for r in rows) else 0)
