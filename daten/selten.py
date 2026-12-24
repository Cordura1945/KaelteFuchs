"""Seltene und alte Kältemittel. Zusammensetzung nach ASHRAE 34, Rechnung mit CoolProp wie gen.py.
Fehlende Zweistoffpaare siehe paare.py. praktischer Grenzwert (EN 378-1) nur, wo BITZER A-540 ihn nennt, sonst leer."""
import json,sys
import gen as G
from gen import r5
from paare import *
alle()
# GWP nach Verordnung (EU) 2024/573: HFKW Vierter Sachstandsbericht (Anhang I), HFO Anhang II. Alte Stoffe: Vierter Sachstandsbericht.
GWP={'R32':675,'R125':3500,'R134a':1430,'R143a':4470,'R23':14800,'R152A':124,'R227EA':3220,'R236FA':9810,'R245fa':1030,'R116':12200,'R218':8830,
 'R1234yf':.501,'R1234ze(E)':1.37,'R1336mzz(E)':17.9,'R1336mzz(Z)':2.08,'R1233zd(E)':3.88,'R13I1':.4,'R1130(E)':0,
 'CarbonDioxide':1,'Propane':.02,'IsoButane':0,'n-Butane':.006,'Propylene':0,'Ethane':.437,'Ethylene':0,'DimethylEther':1,'n-Pentane':0,'Isopentane':0,
 'R11':4750,'R12':10900,'R13':14400,'R114':10000,'R115':7370,'R22':1810,'R123':77,'R124':609,'R142b':2310}
HFC={'R32','R125','R134a','R143a','R23','R152A','R227EA','R236FA','R245fa','R116','R218'}; HFO={'R1234yf','R1234ze(E)','R1336mzz(E)','R1336mzz(Z)','R1233zd(E)'}
FCKW={'R11','R12','R13','R114','R115'}; HFCKW={'R22','R123','R124','R142b'}
NAME={'CarbonDioxide':'R744','Propane':'R290','IsoButane':'R600a','n-Butane':'R600','Propylene':'R1270','Ethane':'R170','Ethylene':'R1150','DimethylEther':'RE170','n-Pentane':'R601','Isopentane':'R601a','R152A':'R152a','R227EA':'R227ea','R236FA':'R236fa'}
A,P_,MP='MO, AB','POE, PVE','MO, AB, POE'
# Name: (Sicherheitsgruppe, praktischer Grenzwert kg/m³ oder None, Öle, Starttemperatur)
L_={'R11':('A1',None,'MO',-40),'R12':('A1',.5,A,-60),'R13':('A1',None,A,-110),'R23':('A1',.68,'POE',-110),'R114':('A1',None,A,-40),'R123':('B1',None,'MO',-30),'R124':('A1',.11,'AB',-50),'R125':('A1',.39,P_,-60),'R142b':('A2',.049,A,-50),'R143a':('A2L',.048,P_,-60),'R152a':('A2',.027,P_,-60),'R170':('A3',.0086,'MO, PAO, POE',-110),'R227ea':('A1',.63,P_,-50),'R236fa':('A1',.59,P_,-40),'R245fa':('B1',None,P_,-30),'R600':('A3',None,'MO, PAO, POE',-50),'R1150':('A3',.006,'MO, PAO, POE',-120),'R1233zd(E)':('A1',None,'MO, POE',-30),'R1336mzz(E)':('A1',.048,P_,-40),'R1336mzz(Z)':('A1',.087,P_,-20),'RE170':('A3',None,'PAG, POE',-60),
 'R401A':('A1',None,'AB, POE',-60),'R401B':('A1',None,'AB, POE',-60),'R402A':('A1',None,'AB, POE',-60),'R402B':('A1',None,'AB, POE',-60),'R403B':('A1',None,MP,-60),'R408A':('A1',None,MP,-60),'R409A':('A1',None,A,-60),'R409B':('A1',None,A,-60),'R413A':('A2',None,MP,-60),'R500':('A1',None,A,-60),'R502':('A1',None,A,-60),'R503':('A1',None,A,-110),
 'R407B':('A1',None,P_,-60),'R407D':('A1',None,P_,-60),'R407H':('A1',None,P_,-60),'R410B':('A1',None,P_,-60),'R417A':('A1',.15,MP,-60),'R417B':('A1',.069,MP,-60),'R421A':('A1',None,MP,-60),'R422A':('A1',.29,MP,-60),'R422B':('A1',None,MP,-60),'R422C':('A1',None,MP,-60),'R424A':('A1',None,MP,-60),'R426A':('A1',None,MP,-60),'R427A':('A1',.29,'POE',-60),'R428A':('A1',None,MP,-60),'R434A':('A1',None,MP,-60),'R437A':('A1',.081,MP,-60),'R438A':('A1',.079,MP,-60),'R442A':('A1',.33,'POE',-60),'R453A':('A1',None,MP,-60),'R508A':('A1',.23,'POE',-110),'R508B':('A1',.25,'POE',-110),
 'R444B':('A2L',None,P_,-60),'R447A':('A2L',None,P_,-60),'R447B':('A2L',None,P_,-60),'R448B':('A1',None,P_,-60),'R449B':('A1',None,P_,-60),'R449C':('A1',None,P_,-60),'R451A':('A2L',None,P_,-60),'R451B':('A2L',None,P_,-60),'R452C':('A1',None,P_,-60),'R456A':('A1',.32,P_,-60),'R457A':('A2L',.043,P_,-60),'R459A':('A2L',None,P_,-60),'R459B':('A2L',None,P_,-60),'R460A':('A1',None,P_,-60),'R460B':('A1',None,P_,-60),'R463A':('A1',.299,P_,-60),'R464A':('A1',None,P_,-60),'R465A':('A2',None,P_,-60),'R466A':('A1',.099,P_,-60),'R469A':('A1',None,'POE',-90),'R471A':('A1',None,P_,-50),'R472A':('A1',None,'POE',-90),'R472B':('A1',None,'POE',-90),'R476A':('A1',None,P_,-50),
 'R513B':('A1',None,P_,-60),'R514A':('B1',None,'MO, POE',-30),'R515A':('A1',None,P_,-60),'R515B':('A1',.29,P_,-60),'R516A':('A2L',.042,P_,-60),'R432A':('A3',None,'MO, PAO, POE',-60),'R433A':('A3',None,'MO, PAO, POE',-60),'R436A':('A3',None,'MO, PAO, POE',-60)}
BITZER={'R12':-29.8,'R124':-12,'R142b':-9.1,'R143a':-47.2,'R152a':-24,'R125':-48.5,'R23':-82,'R227ea':-16.3,'R236fa':-1.5,'R417A':-39.1,'R417B':-44.9,'R422A':-46.5,'R427A':-43,'R437A':-32.4,'R438A':-42.3,'R442A':-46.4,'R456A':-30.8,'R457A':-42.6,'R463A':-59.9,'R466A':-51.7,'R471A':-16.9,'R508A':-87.6,'R508B':-87.6,'R515B':-18.8,'R516A':-29.4,'R170':-88.6,'R1150':-103.8,'R1233zd(E)':18.3,'R1336mzz(E)':7.6,'R1336mzz(Z)':33.5}
def komp(n):
    if n in REIN: return {REIN[n]:1.0}
    z=Z[n]; s=sum(z.values()); return {MAP[k]:v/s for k,v in z.items()}
def gen(n):
    sk,pg,oel,T0=L_[n]; comp=komp(n); fl=list(comp); a=AS(fl,list(comp.values())); mix=len(fl)>1
    if mix:
        try: G.env(a)
        except Exception as e: print(n,'Hüllkurve',str(e)[:60])
    try: Tc=a.g('T_critical')-273.15; pc=a.g('p_critical')/1e5
    except Exception: Tc=pc=None
    dT=2; a.un(); q=a.up(QT,0,273.15); hr=q.g('Hmass')/1e3-200; sr=q.g('Smass')/1e3-1
    o={k:[] for k in('pb','pd','hl','hv','sl','sv','rl','rv')}; T=T0
    while T<220:
        if not mix and T>Tc-.4: break
        try:
            a.up(QT,0,T+273.15); b=[a.g('P')/1e5,a.g('Hmass')/1e3-hr,a.g('Smass')/1e3-sr,a.g('Dmass')]
            a.up(QT,1,T+273.15); d=[a.g('P')/1e5,a.g('Hmass')/1e3-hr,a.g('Smass')/1e3-sr,a.g('Dmass')]
        except Exception: break
        if d[3]>0.8*b[3] or d[1]-b[1]<18: break
        if o['pb'] and (b[0]<=o['pb'][-1] or d[0]<=o['pd'][-1] or b[3]>=o['rl'][-1] or d[3]<=o['rv'][-1]): break
        for k,v,e in(('pb',b[0],0),('pd',d[0],0),('hl',b[1],2),('hv',d[1],2),('sl',b[2],5),('sv',d[2],5),('rl',b[3],0),('rv',d[3],0)): o[k].append(round(v,e) if e else r5(v))
        T+=dT
        if T>130: break
    N=len(o['pb']); SH=[0,2.5]+list(range(5,61,5))+list(range(70,161,10)); st=2
    a.ph('phase_gas'); H_=[];S=[];R=[]; bad=0
    for i in range(0,N,st):
        Td=T0+i*dT; p=o['pd'][i]*1e5; hh=[];ss=[];rr=[]
        for sh in SH:
            if sh==0: hh.append(o['hv'][i]);ss.append(o['sv'][i]);rr.append(o['rv'][i]);continue
            try: a.up(PT,p,Td+sh+273.15); hh.append(round(a.g('Hmass')/1e3-hr,2)); ss.append(round(a.g('Smass')/1e3-sr,5)); rr.append(r5(a.g('Dmass')))
            except Exception: hh.append(None);ss.append(None);rr.append(None);bad+=1
        H_.append(hh);S.append(ss);R.append(rr)
    a.un(); g=sum(w*GWP[c] for c,w in comp.items())
    m=dict(n=n,sk=sk,pg=pg,oel=oel,gwp=round(g,1) if g>=10 else round(g,3),hfc=round(sum(w*GWP[c] for c,w in comp.items() if c in HFC),1),hfo=round(sum(w for c,w in comp.items() if c in HFO),4),zus=[[NAME.get(c,c),round(w*100,1)] for c,w in comp.items()],selten=1,T0=T0,dT=dT)
    if set(comp)&FCKW: m['oz']='FCKW'
    elif set(comp)&HFCKW: m['oz']='HFCKW'
    if not mix: m['Tc']=round(Tc,1); m['pc']=round(pc,2)
    m.update(o); m.update(SH=SH,st=st,h=H_,s=S,r=R)
    a.up(PQ,101325,0); m['sb']=round(a.g('T')-273.15,1); a.up(PQ,101325,1); m['st1']=round(a.g('T')-273.15,1)
    print(f"{n:12s} N {N:3d} {T0}..{T0+(N-1)*dT} °C  p {o['pb'][0]:.3f}..{o['pb'][-1]:.1f}  GWP {m['gwp']}  HFKW {m['hfc']} HFO {m['hfo']} {m.get('oz','')}  Siede {m['sb']} Tau {m['st1']}  leer {bad}"+(f"  BITZER {BITZER[n]} ({m['sb']-BITZER[n]:+.1f})" if n in BITZER else ''),flush=True)
    return m
if __name__=='__main__':
    out=[]
    for n in L_:
        try: out.append(gen(n))
        except Exception as e: print(n,'FEHLER',str(e)[:150],flush=True)
    json.dump(out,open('selten.json','w'),separators=(',',':')); print(len(out),'Stoffe')
