"""Weitere Kältemittel: Zusammensetzung aus der ASHRAE-Liste (CoolProp-Quellbaum), Rechnung wie gen.py. Erst nur Siede- und Taupunkt als Plausibilitätsprüfung."""
import re,sys,json
sys.argv=[sys.argv[0]]+sys.argv[1:]
from cp import *
MAP={'12':'R12','114':'R114','22':'R22','152a':'R152A','124':'R124','125':'R125','290':'Propane','218':'R218','143a':'R143a','134a':'R134a','142b':'R142b','C318':'RC318','32':'R32','600a':'IsoButane','600':'n-Butane','601a':'Isopentane','601':'n-Pentane','1270':'Propylene','E170':'DimethylEther','227ea':'R227EA','236fa':'R236FA','170':'Ethane','744':'CarbonDioxide','1234ze(E)':'R1234ze(E)','1234yf':'R1234yf','13I1':'R13I1','1132a':'R1132a','1132(E)':'R1132(E)','1336mzz(E)':'R1336mzz(E)','1336mzz(Z)':'R1336mzz(Z)','23':'R23','116':'R116','115':'R115','13':'R13','1130(E)':'R1130(E)'}
Z={}
for l in open(os.environ.get('COOLPROP','CoolProp')+'/dev/mixtures/ASHRAE_predefined_2026.tsv',encoding='utf8'):
    m=re.match(r'^(\d+[A-Z]?)\t(.*?)\s*\((.*?)\)?\s*$',l)
    if not m or l.startswith('#'): continue
    m=re.match(r'^(\d+[A-Z]?)\tR-?(.*)\s+\(([\d./ ]+)\)?\s*$',l) or m
    k=[x.strip() for x in m[2].replace('R-','').split('/')]; w=[float(x) for x in m[3].split('/')]
    Z['R'+m[1]]=dict(zip(k,w))
Z.update({'R500':{'12':73.8,'152a':26.2},'R502':{'22':48.8,'115':51.2},'R503':{'23':40.1,'13':59.9},'R508A':{'23':39,'116':61},'R508B':{'23':46,'116':54},'R509A':{'22':44,'218':56},'R512A':{'134a':5,'152a':95},'R513B':{'1234yf':58.5,'134a':41.5},'R514A':{'1336mzz(Z)':74.7,'1130(E)':25.3},'R515A':{'1234ze(E)':88,'227ea':12},'R515B':{'1234ze(E)':91.1,'227ea':8.9},'R516A':{'1234yf':77.5,'134a':8.5,'152a':14}})
REIN={'R11':'R11','R12':'R12','R13':'R13','R14':'R14','R23':'R23','R41':'R41','R114':'R114','R123':'R123','R124':'R124','R125':'R125','R141b':'R141b','R142b':'R142b','R143a':'R143a','R152a':'R152A','R161':'R161','R170':'Ethane','R218':'R218','R227ea':'R227EA','R236fa':'R236FA','R245fa':'R245fa','R600':'n-Butane','R1150':'Ethylene','R1233zd(E)':'R1233zd(E)','R1224yd(Z)':'R1224yd(Z)','R1336mzz(Z)':'R1336mzz(Z)','R1336mzz(E)':'R1336mzz(E)','RE170':'DimethylEther'}
def stoff(n):
    if n in REIN: return AS([REIN[n]])
    z=Z[n]; s=sum(z.values()); return AS([MAP[k] for k in z],[v/s for v in z.values()])
if __name__=='__main__':
    for n in list(REIN)+list(Z):
        try:
            a=stoff(n); a.up(PQ,101325,0); b=a.g('T')-273.15; a.up(PQ,101325,1); d=a.g('T')-273.15
            print(f'{n:12s} {b:7.1f} {d:7.1f}  Gleit {d-b:4.1f}  {"" if n in REIN else "/".join(Z[n])}')
        except Exception as e: print(f'{n:12s} FEHLER {str(e)[:110]}')
