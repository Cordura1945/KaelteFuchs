"""Ergänzte Zweistoffpaare. R125/R22 an die Druck-Temperatur-Tafel von Arkema (R402A, R402B, R408A) angepasst. Pentan-Spuren wie Butan, weil dafür keine Messdaten vorliegen."""
from anpassen import *
PAARE=[('R125','R22',.97733),('R22','R124',1.0),('R152A','R124',1.0),
 ('R125','n-Pentane',.9041),('R134a','n-Pentane',.8906),('R125','Isopentane',.9041),('R134a','Isopentane',.8906),('R32','Isopentane',.8699),('R227EA','Isopentane',.9017),
 ('R218','IsoButane',.875),('Propane','R218',.875)]
def alle():
    import io,contextlib
    with contextlib.redirect_stdout(io.StringIO()):
        for a,b,g in PAARE:
            x,y=CAS[a].encode(),CAS[b].encode(); H.paar(x,y,b'Lorentz-Berthelot')
            if g!=1 and H.setze(x,y,b'gammaT',g): H.setze(y,x,b'gammaT',g)
if __name__=='__main__':
    alle()
    B={'R437A':(-32.4,3.5),'R438A':(-42.3,6.6),'R442A':(-46.4,6.7),'R417A':(-39.1,5)}
    for n in ('R401A','R401B','R402A','R402B','R403B','R408A','R409A','R409B','R413A','R424A','R426A','R437A','R438A','R453A','R417A','R442A'):
        a=stoff(n); a.up(PQ,101325,0); b=a.g('T')-273.15; a.up(PQ,101325,1); d=a.g('T')-273.15
        a.up(QT,1,277.594); p=a.g('P'); a.up(PQ,p,0); g40=4.444-(a.g('T')-273.15)
        print(f'{n:7s} {b:6.1f} {d:6.1f} Gleit {d-b:4.1f}  bei 40 °F {g40*1.8:4.1f} °F', 'BITZER '+str(B[n]) if n in B else '')
