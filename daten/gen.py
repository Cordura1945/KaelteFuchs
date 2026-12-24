import json, math, sys
from cp import *
GWP={'R32':675,'R125':3500,'R134a':1430,'R143a':4470,'R1234yf':0.501,'R1234ze(E)':1.37,'CarbonDioxide':1,'Propane':0.02,'IsoButane':0,'Propylene':0,'Ammonia':0}
HFC={'R32','R125','R134a','R143a'}; HFO={'R1234yf','R1234ze(E)'}
# name: (Komponenten Massenanteile, SK, prakt. Grenzwert BITZER kg/m3, Oele, Kategorie)
F={
'R22':({'R22':1},'A1',.3,'MO, AB'),'R32':({'R32':1},'A2L',.061,'POE, PVE'),'R134a':({'R134a':1},'A1',.25,'POE, PVE'),
'R290':({'Propane':1},'A3',.008,'PAO, PAG, POE'),'R404A':({'R125':.44,'R143a':.52,'R134a':.04},'A1',.52,'POE, PVE'),
'R407A':({'R32':.2,'R125':.4,'R134a':.4},'A1',.33,'POE, PVE'),'R407C':({'R32':.23,'R125':.25,'R134a':.52},'A1',.31,'POE, PVE'),
'R407F':({'R32':.3,'R125':.3,'R134a':.4},'A1',.32,'POE, PVE'),'R410A':({'R32':.5,'R125':.5},'A1',.44,'POE, PVE'),
'R422D':({'R125':.651,'R134a':.315,'IsoButane':.034},'A1',.26,'POE, PVE'),
'R448A':({'R32':.26,'R125':.26,'R1234yf':.2,'R134a':.21,'R1234ze(E)':.07},'A1',.388,'POE, PVE'),
'R449A':({'R32':.243,'R125':.247,'R1234yf':.253,'R134a':.257},'A1',.357,'POE, PVE'),
'R450A':({'R134a':.42,'R1234ze(E)':.58},'A1',.319,'POE, PVE'),'R452A':({'R32':.11,'R125':.59,'R1234yf':.3},'A1',.423,'POE, PVE'),
'R452B':({'R32':.67,'R125':.07,'R1234yf':.26},'A2L',.062,'POE, PVE'),'R454A':({'R32':.35,'R1234yf':.65},'A2L',.056,'POE, PVE'),
'R454B':({'R32':.689,'R1234yf':.311},'A2L',.061,'POE, PVE'),'R454C':({'R32':.215,'R1234yf':.785},'A2L',.059,'POE, PVE'),
'R455A':({'CarbonDioxide':.03,'R32':.215,'R1234yf':.755},'A2L',.105,'POE, PVE'),'R507A':({'R125':.5,'R143a':.5},'A1',.53,'POE, PVE'),
'R513A':({'R1234yf':.56,'R134a':.44},'A1',.319,'POE, PVE'),'R600a':({'IsoButane':1},'A3',.011,'MO, PAO, POE'),
'R717':({'Ammonia':1},'B2L',.00035,'MO, PAO'),'R744':({'CarbonDioxide':1},'A1',.07,'POE, PAG'),
'R1234yf':({'R1234yf':1},'A2L',.058,'POE, PVE'),'R1234ze(E)':({'R1234ze(E)':1},'A2L',.061,'POE, PVE'),'R1270':({'Propylene':1},'A3',.008,'PAO, PAG, POE')}
L.AbstractState_build_phase_envelope.argtypes=[C.c_long,C.c_char_p,C.POINTER(C.c_long),C.c_char_p,C.c_long]
def env(a): L.AbstractState_build_phase_envelope(a.h,b'none',ERR,MSG,2000); a.chk()
r5=lambda x:float('%.5g'%x)
def gen(n):
    comp,sk,pg,oel=F[n]; fl=list(comp); a=AS(fl,list(comp.values())); mix=len(fl)>1
    if mix: env(a)
    try: Tc=a.g('T_critical')-273.15; pc=a.g('p_critical')/1e5
    except Exception: Tc=pc=None
    z=n=='R744'; T0=-50 if z else (-70 if n in('R717','R744') else -60); dT=1 if z else 2
    a.un(); q=a.up(QT,0,273.15); hr=q.g('Hmass')/1e3-200; sr=q.g('Smass')/1e3-1
    o={k:[] for k in('pb','pd','hl','hv','sl','sv','rl','rv')}; T=T0; 
    while True:
        lim=(Tc-0.4) if not mix else 200
        if T>lim: break
        try:
            a.up(QT,0,T+273.15); b=[a.g('P')/1e5,a.g('Hmass')/1e3-hr,a.g('Smass')/1e3-sr,a.g('Dmass')]
            a.up(QT,1,T+273.15); d=[a.g('P')/1e5,a.g('Hmass')/1e3-hr,a.g('Smass')/1e3-sr,a.g('Dmass')]
        except Exception as e: break
        if d[3]>0.8*b[3] or d[1]-b[1]<25: break
        if o['pb'] and (b[0]<=o['pb'][-1] or d[0]<=o['pd'][-1] or b[3]>=o['rl'][-1] or d[3]<=o['rv'][-1]): break
        for k,v,e in(('pb',b[0],0),('pd',d[0],0),('hl',b[1],2),('hv',d[1],2),('sl',b[2],5),('sv',d[2],5),('rl',b[3],0),('rv',d[3],0)): o[k].append(round(v,e) if e else r5(v))
        T+=dT
    N=len(o['pb']); SH=[0,2.5]+list(range(5,61,5))+list(range(70,161,10)); st=2
    a.ph('phase_gas'); H=[];S=[];R=[]; bad=0
    for i in range(0,N,st):
        Td=T0+i*dT; p=o['pd'][i]*1e5; hh=[];ss=[];rr=[]
        for sh in SH:
            if sh==0: hh.append(o['hv'][i]);ss.append(o['sv'][i]);rr.append(o['rv'][i]);continue
            try: a.up(PT,p,Td+sh+273.15); hh.append(round(a.g('Hmass')/1e3-hr,2)); ss.append(round(a.g('Smass')/1e3-sr,5)); rr.append(r5(a.g('Dmass')))
            except Exception as e: hh.append(None);ss.append(None);rr.append(None);bad+=1
        H.append(hh);S.append(ss);R.append(rr)
    a.un()
    g=sum(w*GWP[c] for c,w in comp.items()) if n!='R22' else 1810
    m=dict(n=n,sk=sk,pg=pg,oel=oel,gwp=round(g,1) if g>=10 else round(g,3),hfc=round(sum(w*GWP[c] for c,w in comp.items() if c in HFC),1),hfo=round(sum(w for c,w in comp.items() if c in HFO),4),
      zus=[[{'CarbonDioxide':'R744','Propane':'R290','IsoButane':'R600a','Propylene':'R1270','Ammonia':'R717'}.get(c,c),round(w*100,1)] for c,w in comp.items()],T0=T0,dT=dT)
    if not mix: m['Tc']=round(Tc,1); m['pc']=round(pc,2)
    m.update(o); m.update(SH=SH,st=st,h=H,s=S,r=R)
    if z:
        Tg=list(range(10,24,2))+list(range(24,61))+list(range(62,101,2))+list(range(105,181,5)); pg_=list(range(74,141,2)); U=dict(p=pg_,T=Tg,h=[],s=[],r=[])
        for p in pg_:
            hh=[];ss=[];rr=[]
            for t in Tg: a.up(PT,p*1e5,t+273.15); hh.append(round(a.g('Hmass')/1e3-hr,2)); ss.append(round(a.g('Smass')/1e3-sr,5)); rr.append(r5(a.g('Dmass')))
            U['h'].append(hh);U['s'].append(ss);U['r'].append(rr)
        m['uk']=U
    a.up(PQ,101325,0) if n!='R744' else None
    if n!='R744': m['sb']=round(a.g('T')-273.15,1); a.up(PQ,101325,1); m['st1']=round(a.g('T')-273.15,1)
    print(n,'N',N,'Tmax',T0+(N-1)*dT,'pmax %.1f'%o['pb'][-1],'gwp',m['gwp'],'hfc',m['hfc'],'hfo',m['hfo'],'bad',bad,m.get('sb'),m.get('st1'),flush=True)
    return m
if __name__=='__main__':
    recs=[]
    for n in F:
        try: recs.append(gen(n))
        except Exception as e: print(n,'FAIL',e)
    recs.sort(key=lambda r:(int(''.join(c for c in r['n'][1:] if c.isdigit())),r['n']))
    open('stoffdaten.json','w').write('[\n'+',\n'.join(json.dumps(r,separators=(',',':')) for r in recs)+'\n]\n')
