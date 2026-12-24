import ctypes as C, json, sys
from zusammensetzung import *
H=C.CDLL(os.environ.get('PAAR_LIB','./libpaar.so')); H.paar.argtypes=[C.c_char_p]*3; H.setze.argtypes=[C.c_char_p]*3+[C.c_double]; H.hole.argtypes=[C.c_char_p]*3; H.hole.restype=C.c_double
CAS={'R22':'75-45-6','R124':'2837-89-0','R152A':'75-37-6','R125':'354-33-6','Propane':'74-98-6','R218':'76-19-7','R143a':'420-46-2','R142b':'75-68-3','R134a':'811-97-2','IsoButane':'75-28-5','n-Butane':'106-97-8','n-Pentane':'109-66-0','Isopentane':'78-78-4','R32':'75-10-5','R227EA':'431-89-0','R236FA':'690-39-1'}
PA=12.228 # psia auf 5000 ft
# Arkema Forane, Druck-Temperatur-Tafel fuer 5000 ft (Daten aus NIST REFPROP): °F -> psig, nur eindeutig positive Werte
TF=[0,20,40,60,80,100,120]
T={'R402A':{'L':[41.1,65.8,98.3,139.9,192.1,256.6,335.3]},'R402B':{'L':[37.1,60.1,90.4,129.4,178.4,239.0,312.7]},'R408A':{'L':[32.6,53.9,82.1,118.6,164.5,221.6,291.4]},
 'R401A':{'L':[15.4,29.5,48.6,73.6,105.7,145.8,195.1],'V':[9.9,22.1,38.9,61.5,90.8,128.2,174.9]},'R401B':{'L':[17.3,32.3,52.5,78.9,112.6,154.7,206.5],'V':[11.6,24.7,42.6,66.6,97.6,137.1,186.3]},
 'R409A':{'L':[17.0,31.7,51.3,76.9,109.4,150.0,199.6],'V':[8.7,20.4,36.6,58.3,86.6,122.8,168.0]},
 'R427A':{'L':[30.4,51.2,79.0,115.2,161.1,218.2,288.2],'V':[21.1,39.0,63.6,96.3,138.6,192.3,259.6]},'R407C':{'L':[31.9,53.7,82.7,120.4,168.3,227.9,301.0],'V':[21.9,40.3,65.6,99.2,143.0,198.6,268.2]},'R404A':{'L':[36.1,59.0,89.3,128.4,177.8,239.2,314.5]},'R507A':{'L':[37.3,60.7,91.7,131.6,182.1,244.7,321.6]}}
def abw(n):
    a=stoff(n); o=[]
    for ph,l in T[n].items():
        for f,p in zip(TF,l):
            t=(f-32)/1.8; a.up(PQ,(p+PA)*6894.757,0 if ph=='L' else 1); o.append((ph,f,a.g('T')-273.15-t))
    return o
def rms(l): return (sum(x[2]**2 for x in l)/len(l))**.5
def neu(a,b,gT=1.0,bT=1.0,gV=1.0,bV=1.0):
    x,y=CAS[a].encode(),CAS[b].encode(); H.paar(x,y,b'Lorentz-Berthelot')
    for k,v in(('gammaT',gT),('betaT',bT),('gammaV',gV),('betaV',bV)): 
        if H.setze(x,y,k.encode(),v): print('setzen ging nicht',a,b,k)
def min1(f,lo,hi,n=22):
    g=(5**.5-1)/2; c,d=hi-g*(hi-lo),lo+g*(hi-lo); fc,fd=f(c),f(d)
    for _ in range(n):
        if fc<fd: hi,d,fd=d,c,fc; c=hi-g*(hi-lo); fc=f(c)
        else: lo,c,fc=c,d,fd; d=lo+g*(hi-lo); fd=f(d)
    return (lo+hi)/2
if __name__=='__main__':
    for n in('R404A','R407C','R427A'): print(n,'ohne Anpassung, größte Abweichung %.2f K'%max(abs(x[2]) for x in abw(n)))
    neu('R125','R22'); print('R125/R22 LB:',{n:round(rms(abw(n)),2) for n in('R402A','R402B','R408A')})
    def f(g): neu('R125','R22',g); return rms(abw('R402A')+abw('R402B')+abw('R408A'))
    g=min1(f,.9,1.1); neu('R125','R22',g); print('R125/R22 gammaT=%.5f'%g,{n:(round(rms(abw(n)),2),round(max(abs(x[2]) for x in abw(n)),2)) for n in('R402A','R402B','R408A')})
    neu('R22','R124'); neu('R152A','R124'); print('R22/R124, R152a/R124 LB:',{n:(round(rms(abw(n)),2),round(max(abs(x[2]) for x in abw(n)),2)) for n in('R401A','R401B','R409A')})
    def f2(g): neu('R22','R124',g); return rms(abw('R409A'))
    g2=min1(f2,.9,1.1); neu('R22','R124',g2)
    def f3(g): neu('R152A','R124',g); return rms(abw('R401A')+abw('R401B'))
    g3=min1(f3,.9,1.1); neu('R152A','R124',g3)
    print('R22/R124 gammaT=%.5f, R152a/R124 gammaT=%.5f'%(g2,g3),{n:(round(rms(abw(n)),2),round(max(abs(x[2]) for x in abw(n)),2)) for n in('R401A','R401B','R409A')})
    for n in('R402A','R408A','R401A','R409A'): print(n,[(p,f,round(d,2)) for p,f,d in abw(n)])
