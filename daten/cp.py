import ctypes as C, os
L=C.CDLL(os.environ.get('COOLPROP_LIB','./libCoolProp.so'))
L.PropsSI.restype=C.c_double; L.PropsSI.argtypes=[C.c_char_p,C.c_char_p,C.c_double,C.c_char_p,C.c_double,C.c_char_p]
L.HAPropsSI.restype=C.c_double; L.HAPropsSI.argtypes=[C.c_char_p]+[C.c_char_p,C.c_double]*3
def P(o,a,x,b,y,f): return L.PropsSI(o.encode(),a.encode(),x,b.encode(),y,f.encode())
def HA(o,a,x,b,y,c,z): return L.HAPropsSI(o.encode(),a.encode(),x,b.encode(),y,c.encode(),z)
ERR=C.c_long(0); MSG=C.create_string_buffer(2000)
L.AbstractState_factory.restype=C.c_long; L.AbstractState_factory.argtypes=[C.c_char_p,C.c_char_p,C.POINTER(C.c_long),C.c_char_p,C.c_long]
L.AbstractState_set_mole_fractions.argtypes=L.AbstractState_set_mass_fractions.argtypes=[C.c_long,C.POINTER(C.c_double),C.c_long,C.POINTER(C.c_long),C.c_char_p,C.c_long]
L.AbstractState_update.argtypes=[C.c_long,C.c_long,C.c_double,C.c_double,C.POINTER(C.c_long),C.c_char_p,C.c_long]
L.AbstractState_keyed_output.restype=C.c_double; L.AbstractState_keyed_output.argtypes=[C.c_long,C.c_long,C.POINTER(C.c_long),C.c_char_p,C.c_long]
L.AbstractState_specify_phase.argtypes=[C.c_long,C.c_char_p,C.POINTER(C.c_long),C.c_char_p,C.c_long]
L.AbstractState_unspecify_phase.argtypes=[C.c_long,C.POINTER(C.c_long),C.c_char_p,C.c_long]
L.get_input_pair_index.restype=C.c_long; L.get_param_index.restype=C.c_long
pair=lambda s:L.get_input_pair_index(s.encode()); par=lambda s:L.get_param_index(s.encode())
QT,PQ,PT=pair('QT_INPUTS'),pair('PQ_INPUTS'),pair('PT_INPUTS')
K={k:par(k) for k in ['T','P','Dmass','Hmass','Smass','Cpmass','Q','molar_mass','T_critical','p_critical']}
class AS:
    def __init__(s,fl,massfrac=None):
        s.h=L.AbstractState_factory(b'HEOS','&'.join(fl).encode(),ERR,MSG,2000); s.chk()
        if len(fl)>1:
            a=(C.c_double*len(fl))(*massfrac); L.AbstractState_set_mass_fractions(s.h,a,len(fl),ERR,MSG,2000); s.chk()
    def chk(s):
        if ERR.value: m=MSG.value.decode()[:300]; ERR.value=0; raise RuntimeError(m)
    def up(s,p,a,b): L.AbstractState_update(s.h,p,a,b,ERR,MSG,2000); s.chk(); return s
    def ph(s,x): L.AbstractState_specify_phase(s.h,x.encode(),ERR,MSG,2000); s.chk()
    def un(s): L.AbstractState_unspecify_phase(s.h,ERR,MSG,2000); s.chk()
    def g(s,k): v=L.AbstractState_keyed_output(s.h,K[k],ERR,MSG,2000); s.chk(); return v
