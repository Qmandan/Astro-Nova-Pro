import sys,json
import swisseph as s
s.set_ephe_path(sys.argv[1]); rows=[]
for n in [0,1,17,18,19,20,15,16,38978,60000,100377,146108,146199,146472]:
 try:
  x,f=s.calc_ut(2460676.5,n,s.FLG_SWIEPH|s.FLG_SPEED)
  rows.append({'id':n,'flags':f,'longitude':x[0],'swiss_flag':bool(f&s.FLG_SWIEPH)})
 except Exception as e: rows.append({'id':n,'error':str(e)})
print(json.dumps(rows,indent=2))
