import json,base64,io
from cp import *
from fontTools import subset
from fontTools.ttLib import TTFont
# 1) Medien: Wasser + Antifrogen N/L (Vol.-%) aus CoolProp INCOMP
print('Tfreeze AN30', P('T_freeze','T',273.15,'P',1e5,'INCOMP::AN[0.30]')-273.15 if P('T_freeze','T',273.15,'P',1e5,'INCOMP::AN[0.30]')<1e10 else 'na')
T=list(range(-20,91,10)); med={}
def tab(name):
    r=[];c=[]
    for t in T:
        d=P('D','T',t+273.15,'P',2e5,name); k=P('C','T',t+273.15,'P',2e5,name)
        r.append(round(d,1) if d<1e5 else None); c.append(round(k/1000,3) if k<1e5 else None)
    return r,c
med['Wasser']={'0':tab('Water')}
med['Wasser']['0']=([None if t<0 else x for t,x in zip(T,med['Wasser']['0'][0])],[None if t<0 else x for t,x in zip(T,med['Wasser']['0'][1])])
for f in('AN','AL'):
    med[f]={}
    for v in(20,25,30,35,40,45,50): med[f][str(v)]=tab(f'INCOMP::{f}[{v/100}]')
json.dump({'T':T,'m':med},open('medien.json','w'),separators=(',',':'))
print(med['Wasser']['0']); print('AN30',med['AN']['30']); print('AL40',med['AL']['40'])
for f in('AN','AL'):
    for v in(20,30,40,50):
        x=P('T_freeze','T',273.15,'P',1e5,f'INCOMP::{f}[{v/100}]'); print(f,v,x-273.15 if x<1e6 else 'na',end=' | ')
print()
# Feuchte-Luft Referenz
json.dump([[t,rf,HA('H','T',t+273.15,'P',101325,'R',rf/100)/1000,HA('W','T',t+273.15,'P',101325,'R',rf/100)*1000,HA('D','T',t+273.15,'P',101325,'R',rf/100)-273.15] for t in(-15,-5,2,14,27,35) for rf in(30,60,90)],open('ha.json','w'))
# 2) Schrift B612 -> WOFF (Teilmenge)
uni=list(range(0x20,0x7f))+list(range(0xa0,0x100))+[0x2013,0x2014,0x201e,0x201c,0x2212,0x2026,0x2080,0x2082,0x20ac,0x2264,0x2265,0x0394,0x03b7,0x03c0,0x2248]
out={}
for w in('Regular','Bold'):
    f=TTFont(os.environ.get('B612','b612')+f'/B612-{w}.ttf'); o=subset.Options(); o.layout_features=['kern','tnum','lnum']; o.hinting=False; o.name_IDs=['*']; s=subset.Subsetter(o); s.populate(unicodes=uni); s.subset(f); f.flavor='woff'; b=io.BytesIO(); f.save(b); open(f'b612-{w.lower()}.woff','wb').write(b.getvalue()); print(w,len(b.getvalue()))
# 3) Helvetica-Breiten (metrisch gleich: Liberation Sans)
import glob
for w,pat in(('n','LiberationSans-Regular.ttf'),('b','LiberationSans-Bold.ttf')):
    g=glob.glob('/usr/share/fonts/**/'+pat,recursive=True); 
    if not g: print('keine',pat); continue
    f=TTFont(g[0]); cm=f.getBestCmap(); hm=f['hmtx']; u=f['head'].unitsPerEm; W=[]
    for c in range(32,256):
        try: ch=bytes([c]).decode('cp1252')
        except: ch=' '
        gl=cm.get(ord(ch)); W.append(round(hm[gl][0]*1000/u) if gl else 278)
    out[w]=W
json.dump(out,open('helv.json','w'),separators=(',',':')); print(out['n'][33:40],out['b'][33:40])
