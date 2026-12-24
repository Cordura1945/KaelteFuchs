# Vergleich gegen veroeffentlichte Herstellerwerte + Testvektoren direkt aus der Referenzgleichung
import json,random
from gen import *
S={}
def st(n):
    if n not in S:
        c=F[n][0]; a=AS(list(c),list(c.values())); 
        if len(c)>1: env(a)
        S[n]=a
    return S[n]
psig=lambda x:(x+14.696)*6894.757; f2c=lambda f:(f-32)/1.8
hon={'R454B':[(0,-59.0,-57.3),(20,-25.2,-23.3),(60,10.9,13.0),(100,34.1,36.3),(310,101.9,104.1),(360,112.7,114.8)],
 'R454C':[(0,-50.0,-36.0),(20,-14.0,.2),(34,2.3,16.4),(135,67.3,80.6),(190,89.1,101.7)],
 'R454A':[(0,-54.1,-43.9),(15,-26.0,-15.7),(28,-9.6,.7)],
 'R448A':[(0,-51.0,-39.9),(43,8.2,18.7),(67,26.5,36.7),(304,115.9,123.8),(397,136.6,143.4)]}
vgl=[]
for n,rows in hon.items():
    for p,b,d in rows:
        a=st(n); a.up(PQ,psig(p),0); tb=a.g('T')-273.15; a.up(PQ,psig(p),1); td=a.g('T')-273.15
        vgl.append((n,'Honeywell PT-Chart',round(psig(p)/1e5,2),round(f2c(b),1),round(tb,1),round(f2c(d),1),round(td,1)))
for r in vgl: print(*r,'dBub %.1f dDew %.1f'%(r[4]-r[3],r[6]-r[5]))
print('max',max(abs(r[4]-r[3]) for r in vgl),max(abs(r[6]-r[5]) for r in vgl))
random.seed(7); D=json.load(open('stoffdaten.json')); T=[]
for m in D:
    n=m['n']; a=st(n); c=F[n][0]; hr=sr=None
    a.un(); a.up(QT,0,273.15); hr=a.g('Hmass')/1e3-200; sr=a.g('Smass')/1e3-1; N=len(m['pb']); v={'n':n,'sat':[],'dampf':[],'fl':[],'uk':[]}
    for _ in range(12):
        t=m['T0']+random.random()*(N-3)*m['dT']
        try: a.un(); a.up(QT,0,t+273.15); x=[a.g('P')/1e5,a.g('Hmass')/1e3-hr,a.g('Dmass')]; a.up(QT,1,t+273.15); y=[a.g('P')/1e5,a.g('Hmass')/1e3-hr,a.g('Smass')/1e3-sr,a.g('Dmass')]; v['sat'].append([t]+x+y)
        except Exception as e: continue
        sh=random.random()*90
        try: a.ph('phase_gas'); a.up(PT,y[0]*1e5,t+sh+273.15); v['dampf'].append([y[0],t+sh,a.g('Hmass')/1e3-hr,a.g('Smass')/1e3-sr,a.g('Dmass')])
        except Exception as e: pass
        try:
            sc=random.random()*20; a.un(); a.ph('phase_liquid'); a.up(PT,x[0]*1e5,t-sc+273.15); v['fl'].append([x[0],t-sc,a.g('Hmass')/1e3-hr,a.g('Dmass')])
        except Exception as e: pass
        a.un()
    if n=='R744':
        for _ in range(40): p=75+random.random()*60; t=15+random.random()*150; a.un(); a.up(PT,p*1e5,t+273.15); v['uk'].append([p,t,a.g('Hmass')/1e3-hr,a.g('Smass')/1e3-sr,a.g('Dmass')])
    T.append(v)
json.dump({'quelle':'CoolProp 8.2.0dev, direkt','faelle':T,'hersteller':vgl},open('testvektoren.json','w'))
print(sum(len(v['sat'])+len(v['dampf'])+len(v['fl'])+len(v['uk']) for v in T),'Vektoren')
