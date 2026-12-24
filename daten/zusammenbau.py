"""Baut kern/stoffdaten.json (häufige und seltene Stoffe) und Prüfpunkte direkt aus der Zustandsgleichung"""
import json,random,sys
from selten import *
KERN=os.environ.get('KERN','../kern/')
D=json.load(open('selten.json')); ALT=[r for r in json.load(open(KERN+'stoffdaten.json')) if not r.get('selten')]
SPALTEN=[0,5,10,20,30,40,60,80,100,130,160]
def glatt(m):
    # Lücken einzelner Heißdampfpunkte aus den Nachbarn füllen, Ausreißer melden
    for k in 'hsr':
        for z in m[k]:
            for j,v in enumerate(z):
                if v is None:
                    l=[i for i in range(len(z)) if z[i] is not None]; a=max([i for i in l if i<j],default=None); b=min([i for i in l if i>j],default=None)
                    z[j]=round(z[a]+(z[b]-z[a])*(m['SH'][j]-m['SH'][a])/(m['SH'][b]-m['SH'][a]),5)
    for i,z in enumerate(m['h']):
        d=[(z[j+1]-z[j])/(m['SH'][j+1]-m['SH'][j]) for j in range(len(z)-1)]
        if min(d)<=0 or any(d[j]>3*d[j+1] or d[j+1]>1.6*d[j] for j in range(len(d)-1)): print('  auffällig',m['n'],'Zeile',i,[round(x,2) for x in d][:8])
    if any(m['r'][i][j+1]>=m['r'][i][j] for i in range(len(m['r'])) for j in range(len(m['r'][0])-1)): print('  Dichte nicht fallend',m['n'])
    return m
out=[]
for m in D:
    glatt(m); ix=[m['SH'].index(x) for x in SPALTEN]
    for k in 'hsr': m[k]=[[z[i] for i in ix] for z in m[k]]
    m['SH']=SPALTEN; out.append(m)
nr=lambda r:(int(''.join(c for c in r['n'].split('(')[0][1:] if c.isdigit()) or 0),r['n'])
alle_=sorted(ALT,key=nr)+sorted(out,key=nr)
for r in ALT:
    if r['n']=='R22': r['oz']='HFCKW'
open(KERN+'stoffdaten.json','w').write('[\n'+',\n'.join(json.dumps(r,separators=(',',':')) for r in alle_)+'\n]\n')
random.seed(11); V=[]
for m in out:
    n=m['n']; c=komp(n); a=AS(list(c),list(c.values())); 
    if len(c)>1:
        try: G.env(a)
        except Exception: pass
    a.un(); a.up(QT,0,273.15); hr=a.g('Hmass')/1e3-200; sr=a.g('Smass')/1e3-1; N=len(m['pb']); v={'n':n,'sat':[],'dampf':[]}
    for _ in range(7):
        t=m['T0']+random.random()*(N-4)*m['dT']
        try:
            a.un(); a.up(QT,0,t+273.15); x=[a.g('P')/1e5,a.g('Hmass')/1e3-hr,a.g('Dmass')]; a.up(QT,1,t+273.15); y=[a.g('P')/1e5,a.g('Hmass')/1e3-hr,a.g('Smass')/1e3-sr,a.g('Dmass')]
            v['sat'].append([round(q,6) for q in [t]+x+y]); sh=random.random()*90; a.ph('phase_gas'); a.up(PT,y[0]*1e5,t+sh+273.15); v['dampf'].append([round(q,6) for q in [y[0],t+sh,a.g('Hmass')/1e3-hr,a.g('Smass')/1e3-sr,a.g('Dmass')]])
        except Exception as e: pass
        a.un()
    V.append(v)
json.dump({'quelle':'CoolProp 8, Zusammensetzung nach ASHRAE 34','faelle':V},open(KERN+'tests/testvektoren2.json','w'),separators=(',',':'))
print(len(alle_),'Stoffe',sum(len(v['sat']) for v in V),'Prüfpunkte')
