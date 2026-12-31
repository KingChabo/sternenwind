"""Enemies and bosses from formulas. Same bone names as the heroes where it fits (anim.gd moves both)."""
import numpy as np
from figur import *
from helden import feder,stern,fix,ketten_an
from netz import *
class Tier(Fig):
    def __init__(s,g,B,E={}):
        """B {bone:(parent,(x,y,z))}, names with R are mirrored; E ends of the last limbs"""
        s.m=False; s.g=g; s.parts=[]; s.haar=[]; s.bones=[]; s.chains=[]; s.J={}; s.seg=[]; s.kk=1.; F=np.array([-1,1,1.]); k={}
        for n,(p,x) in B.items():
            for S in('R','L') if n.endswith('R') else('',):
                q=n[:-1]+S if S else n; e=p if p is None or not p.endswith('R') or not S else p[:-1]+S; X=np.array(x,float)*g*(F if S=='L' else 1); s.J[q]=X; s.bone(q,e,X); k.setdefault(e,q)
        for n,p,x in s.bones:
            b=n[:-1]+'R' if n.endswith('L') and n[:-1]+'R' in E else n; e=E.get(b); f=F if n.endswith('L') else 1
            if e is not None: e=np.array(e,float)*g*f
            elif n in k: e=s.J[k[n]]
            else: e=x+[0,.02*g,0]
            s.seg.append((n,np.array(x),e))
        s.kinn=s.J.get('head',np.zeros(3)); s.weich=.03
    def gewicht(s,P):
        W=np.stack([np.linalg.norm(P-a-np.clip(((P-a)@(b-a))/((b-a)@(b-a)+1e-9),0,1)[:,None]*(b-a),axis=1)+(1e3*(P[:,0]<-.01*s.g) if n.endswith('R') else 1e3*(P[:,0]>.01*s.g) if n.endswith('L') else 0) for n,a,b in s.seg],1); E=np.exp(-(W-W.min(1,keepdims=True))/(s.weich*s.g)); o=np.argsort(-E,1)[:,:4]; w=np.take_along_axis(E,o,1); w=w/w.sum(1,keepdims=True); n=4-o.shape[1]; return np.pad(o,((0,0),(0,n))),np.pad(w,((0,0),(0,n)))
    def b(s,n): return s.idx(n) if isinstance(n,str) else n
    def haut_(s,fn,box,h,farbe,mat=STOFF,ziel=6000,bone=None,line=1.,sym=True):
        g=s.g; s.form(lambda p:(fn(np.stack([np.abs(p[...,0]) if sym else p[...,0],p[...,1],p[...,2]],-1).astype(np.float32)/np.float32(g))*g).astype(np.float32),[(a*g,b*g) for a,b in box],h*g,farbe,mat,s.gewicht if bone is None else s.b(bone),ziel=ziel,line=line)
    def flach(s,P,T,C,mat,bone,line=1.):
        H=hull(P,T); Q=P[T].reshape(-1,3); fn=facenormals(P,T); fn=fn/(np.linalg.norm(fn,axis=1,keepdims=True)+1e-12); C=np.asarray(C,float); C=np.broadcast_to(C,(len(P),3))[T].reshape(-1,3); bi,bw=s.gewicht(Q) if bone is None else ((s.b(bone),0,0,0),(1,0,0,0)); s.add(Q,np.arange(len(Q)).reshape(-1,3),np.repeat(fn,3,0),C,mat,bi,bw,line=line,H=H[T].reshape(-1,3))
    def huelle(s,P,farbe,mat,bone,farbe2=None,line=1.,mitte=None):
        """convex body from points, flat faces"""
        from scipy.spatial import ConvexHull
        P=np.asarray(P,float); T=ConvexHull(P).simplices; P,T=compact(P,T); g=((facenormals(P,T))*(P[T].mean(1)-P.mean(0))).sum(1)<0; T[g]=T[g][:,::-1]; y=(P[:,1]-P[:,1].min())/(np.ptp(P[:,1])+1e-9); C=hx(farbe) if farbe2 is None else hx(farbe)*(1-y[:,None])+hx(farbe2)*y[:,None]; s.flach(P,T,C,mat,bone,line)
    def block(s,o,gr,farbe,bone,fase=.18,dreh=(0,0,0),mat=STOFF,seed=0,wackel=.05,farbe2=None,line=1.,keil=1.):
        """hewn stone: box with broken edges; keil <1 = narrower at the bottom"""
        r=np.random.default_rng(seed); gr=np.array(gr,float)/2; f=fase*gr.min(); L=[]
        for a in(-1,1):
            for b in(-1,1):
                for c in(-1,1):
                    for k in range(3): q=gr-f; q[k]=gr[k]; q=q*(1+r.normal(0,wackel,3)*.5); z=np.array([a,b,c])*q; z[[0,2]]*=1 if b>0 else keil; L.append(z)
        from scipy.spatial.transform import Rotation as R; P=R.from_euler('yxz',dreh,degrees=True).apply(np.array(L))+o; s.huelle(P*s.g,farbe,mat,bone,farbe2,line)
    def kristall(s,o,ri,l,r,farbe,farbe2,bone,mat=GLUEH,n=6,seed=0,line=.7):
        ri=np.array(ri,float); ri/=np.linalg.norm(ri); a=np.cross(ri,[.31,.2,.93]); a/=np.linalg.norm(a); b=np.cross(ri,a); w=np.arange(n)/n*2*np.pi+seed; K=lambda t,q:np.asarray(o)+ri*l*t+(np.cos(w)[:,None]*a+np.sin(w)[:,None]*b)*r*q; P=np.concatenate([K(-.1,.6),K(.35,1.),K(.72,.82),[np.asarray(o)+ri*l+a*r*.1]])*s.g
        from scipy.spatial import ConvexHull; T=ConvexHull(P).simplices; P,T=compact(P,T); g=(facenormals(P,T)*(P[T].mean(1)-P.mean(0))).sum(1)<0; T[g]=T[g][:,::-1]; t=np.clip(((P/s.g-o)@ri)/l,0,1)[:,None]; s.flach(P,T,hx(farbe)*(1-t)+hx(farbe2)*t,mat,bone,line)
    def zacke(s,o,ri,l,b,d,c1,c2,bone,mat=STOFF,biege=0.,auf=(0,0,1),n=7,blatt=True,flach=False,line=.8):
        """leaf, thorn, feather, horn: diamond in cross-section"""
        o,ri,auf=[np.array(x,float) for x in(o,ri,auf)]; ri/=np.linalg.norm(ri); sd=np.cross(ri,auf); sd/=np.linalg.norm(sd)+1e-9; nm=np.cross(sd,ri); t=np.linspace(0,1,n); w=np.maximum(np.sin(np.pi*(t*.93+.07))**.8 if blatt else (1-t)**.85,.02); C=o+ri*(l*t)[:,None]+nm*(biege*l*t*t)[:,None]; P=(C[:,None]+np.stack([sd*b/2,nm*d/2,-sd*b/2,-nm*d/2])[None]*w[:,None,None]).reshape(-1,3)*s.g; T=np.concatenate([grid(n,4,True),[[0,1,2],[0,2,3]]]); 
        fn=facenormals(P,T); 
        if (fn[:-2]*(P[T[:-2]].mean(1)-np.repeat(C*s.g,4,0)[T[:-2,0]])).sum()<0: T=T[:,::-1]
        c=hx(c1)*(1-np.repeat(t,4)[:,None])+hx(c2)*np.repeat(t,4)[:,None]
        if flach: s.flach(P,T,c,mat,bone,line)
        else: N=vnormals(P,T); bi,bw=s.gewicht(P) if bone is None else ((s.b(bone),0,0,0),(1,0,0,0)); s.add(P,T,N,c,mat,bi,bw,line=line)
    def kugel(s,o,r,farbe,bone,mat=GLUEH,line=.4,ziel=220): o=np.array(o,float); r=np.broadcast_to(np.asarray(r,float),(3,)); s.haut_(lambda q:ell(q,o.astype(np.float32),r.astype(np.float32)),[(o[i]-r[i]*1.4,o[i]+r[i]*1.4) for i in range(3)],r.min()*.30,farbe,mat,ziel,bone,line,sym=False)
def misch(y,L):
    """colour gradient over the height: [(y,colour),...]"""
    X=[a for a,_ in L]; C=np.array([hx(c) for _,c in L]); return np.stack([np.interp(y,X,C[:,i]) for i in range(3)],1)
def augen(F,x,y,z,r,farbe,bone,hoch=1.3,schraeg=0.):
    for s in(1,-1): F.kugel((s*x,y,z),(r,r*hoch,r*.5),farbe,bone)
# ---------------------------------------------------------------- Dripling
def tropf(el):
    c={'glut':('#ffd27a','#ff7a3c','#c8322c'),'frost':('#f0fbff','#8ed4f8','#4a86dc'),'blitz':('#f8ecff','#b88cf6','#6a3cc4'),'wind':('#f4fff0','#86e4c4','#2ea08e')}[el]
    F=Tier(.95,{'hips':(None,(0,.06,0)),'spine':('hips',(0,.34,0)),'head':('spine',(0,.62,.02))},{'head':(0,.92,.08)}); F.weich=.07
    f=lambda q:np.maximum(smin(smin(ell(q,V(0,.31,0),(.40,.31,.38)),ell(q,V(0,.10,0),(.44,.12,.42)),.10),cone(q,V(0,.52,.01),V(0,.86,.10),.17,.022),.15),-q[...,1]+.0)
    F.haut_(f,[(-.5,.5),(-.03,.95),(-.5,.5)],.021,lambda p:misch(p[:,1]+p[:,2]*.12,[(0,c[0]),(.20,c[0]),(.46,c[1]),(.85,c[2])]),LEDER,2600)
    for s in(1,-1): F.kugel((s*.135,.33,-.362),(.040,.066,.022),'#2b2140','spine',LEDER); F.kugel((s*.135+.012,.358,-.382),(.013,.018,.008),'#ffffff','spine',GLUEH,0.,80); F.kugel((s*.235,.255,-.325),(.036,.018,.010),c[1],'spine',STOFF,0.,80)
    F.haut_(lambda q:np.maximum(ell(q,V(0,.262,-.376),(.030,.018,.012)),-(.262-q[...,1])*0-1e3*0+(q[...,1]-.262)),[(-.05,.05),(.23,.28),(-.40,-.35)],.004,'#7a2440','spine' and STOFF,120,'spine',0.)
    if el=='glut':
        for i in range(9): a=i*2.4; r=.10+.010*i; F.zacke((np.cos(a)*r*.8,.66-.012*i,.03+np.sin(a)*r*.8),(np.cos(a)*.35,1,np.sin(a)*.35+.25),.34-.012*i,.10,.06,'#ff9a3c','#ffe27a','head',GLUEH,.25,auf=(np.cos(a),0,np.sin(a)))
        for s in(1,-1): F.zacke((s*.26,.50,-.05),(s*.8,.8,-.1),.24,.09,.08,'#5a2430','#2c1420','spine',LEDER,.5,auf=(s*.6,-1,0),blatt=False)
    if el=='frost':
        for i in range(9): a=np.pi*(.0+i/8); r=.30; F.kristall((np.cos(a)*r,.40+.12*np.sin(a),.08+np.sin(a)*.18),(np.cos(a)*.9,.9,np.sin(a)*.5+.2),.24+.12*np.sin(a*1.),.045,'#8ecbf4','#f2fdff','spine',METALL,5,i)
        F.kristall((0,.80,.07),(0,1,.2),.24,.055,'#9ad8fa','#ffffff','head',GLUEH)
    if el=='blitz':
        for s in(1,-1):
            Q=np.array([(s*.10,.62,.02),(s*.20,.82,.0),(s*.13,.88,.02),(s*.27,1.10,.0)])*F.g; F.rohr(Q,[.020,.018,.016,.006],'#5a34a4',LEDER,F.b('head'),6,14); F.kugel((s*.28,1.13,0),.045,'#f0c8ff','head')
        for i in range(5): F.zacke((0,.60-.085*i,.17+.052*i),(0,.7,1),.17,.10,.05,'#7a4cd0','#e8c8ff','spine',LEDER,0,auf=(1,0,0),flach=True)
    if el=='wind':
        for i in range(5): a=i*1.257; F.zacke((np.cos(a)*.05,.74,.05+np.sin(a)*.05),(np.cos(a),.75,np.sin(a)),.34,.13,.02,'#2f9c78','#c8f49a','head',STOFF,-.5,auf=(np.cos(a),-1.2,np.sin(a)))
        for s in(1,-1):
            for k in range(3): F.zacke((s*.36,.34-.05*k,.06),(s,.55-.35*k,.35),.30-.05*k,.10,.018,'#ffffff','#8fe8d0','spine',STOFF,-.3,auf=(0,0,1))
    return F
# ---------------------------------------------------------------- Rootling
HUM={'hips':(None,(0,.42,.02)),'spine':('hips',(0,.52,.02)),'chest':('spine',(0,.66,.02)),'neck':('chest',(0,.80,-.01)),'head':('neck',(0,.86,-.03)),'uarmR':('chest',(.19,.75,.0)),'larmR':('uarmR',(.30,.52,.02)),'handR':('larmR',(.35,.29,-.03)),'ulegR':('hips',(.105,.40,.02)),'llegR':('ulegR',(.125,.23,-.01)),'footR':('llegR',(.125,.06,.03))}
def wurzling(art):
    F=Tier(1.12,HUM,{'handR':(.36,.20,-.05),'footR':(.13,.03,-.10),'head':(0,1.15,-.02)}); w=art=='wurf'; ho,hd,hk,kr=('#74503a','#432c24','#f4ead6','#a8488c') if not w else ('#5c4a6c','#332a44','#efe2d2','#efe2d2'); g1,g2,mo=('#3f8a46','#b4dc62','#4f8a4a') if not w else ('#2f6f9a','#58c4c8','#4a7a5a')
    def f(q):
        J={k:np.array(v[1],np.float32) for k,v in HUM.items()}; t=smin(ell(q,V(0,.63,.03),(.185,.19,.155)),ell(q,V(0,.44,.03),(.165,.13,.145)),.06); t=smin(t,ell(q,V(0,.95,.0),(.185,.175,.165)),.05); a=smin(cone(q,J['uarmR'],J['larmR'],.052,.042),cone(q,J['larmR'],J['handR'],.046,.056),.02); a=smin(a,ell(q,V(.358,.235,-.045),(.058,.070,.062)),.02)
        l=smin(cone(q,J['ulegR'],J['llegR'],.075,.055),cone(q,J['llegR'],J['footR'],.055,.050),.02); l=smin(l,ell(q,V(.128,.035,-.05),(.062,.040,.105)),.02); return np.maximum(smin(smin(t,a,.03),l,.03),-q[...,1])
    ring=lambda p,k: .035*np.sin(p[:,1]*k+2*np.sin(p[:,0]*9)+1.5*np.sin(p[:,2]*11))
    F.haut_(f,[(-.46,.46),(-.02,1.16),(-.24,.24)],.0135,lambda p:misch(p[:,1]+ring(p,46),[(0,hd),(.30,ho),(.62,hd),(.80,ho),(1.1,ho)]),STOFF,7000)
    r=np.random.default_rng(5); bl=lambda o,ri,l,b_,biege,bone,auf=(0,.3,-1),c1=g1,c2=g2: F.zacke(o,ri,l,b_,.014,c1,c2,bone,STOFF,biege,auf=auf)
    # head: a wrinkled beet with a root for a snout, the mouth is notched
    def kopf(q):
        x,y,z=q[...,0],q[...,1],q[...,2]; k=smin(ell(q,V(0,.985,-.005),(.225,.200,.200)),ell(q,V(0,1.13,.0),(.120,.110,.110)),.09); k=smin(k,ell(q,V(0,.86,-.03),(.150,.090,.130)),.06); k=k+.0030*np.sin(y*70+2.6*np.sin(x*7))
        for s in(1,-1): k=np.maximum(k,-(np.sqrt(((x*s-.090)+(y-1.0)*.25)**2/.062**2+((y-1.0)-(x*s-.090)*.28)**2/.050**2+((z+.205)/.055)**2)-1)*.045)
        m=.022+.011*np.abs(np.mod(x/.036,2)-1); return np.maximum(k,-np.maximum(np.maximum(np.abs(y-.888-1.9*x*x)-m,np.abs(x)-.105),np.abs(z+.20)-.05))
    def kf(p):
        C=misch(p[:,1]+ring(p,34)*.8,[(.76,'#d8c6a4'),(.90,hk),(1.02,hk),(1.10,kr),(1.25,kr)]); d=(p[:,2]<-.08)&((np.abs(kopf0(p))>.012)); C[d]=hx('#2c1826'); return C
    kopf0=lambda q:smin(smin(ell(q,V(0,.985,-.005),(.225,.200,.200)),ell(q,V(0,1.13,.0),(.120,.110,.110)),.09),ell(q,V(0,.86,-.03),(.150,.090,.130)),.06)
    F.haut_(kopf,[(-.27,.27),(.72,1.28),(-.32,.24)],.0105,kf,STOFF,6400,'head',sym=False); augen(F,.088,1.000,-.172,.024,'#ffd84a' if not w else '#7dffe0','head',1.25)
    for s in(1,-1):
        for j in range(3): F.zacke((s*(.05+.045*j),.835-.0*j,-.10+.03*j),(s*(.35+.2*j),-1,-.15),.13-.02*j,.022,.022,ho,hd,'head',LEDER,.25,auf=(0,0,-1),blatt=False)
    if not w:      # tuft of leaves like on a beet
        for i in range(7): c=i/7*2*np.pi+.3; bl((np.cos(c)*.035,1.215,np.sin(c)*.035),(np.cos(c)*.62,1,np.sin(c)*.62),.34+.07*(i%3),.150,.50,'head',(np.cos(c),-.3,np.sin(c)))
        for i in range(3): c=i/3*2*np.pi; bl((np.cos(c)*.012,1.22,np.sin(c)*.012),(np.cos(c)*.16,1,np.sin(c)*.16),.30,.09,.15,'head',(np.cos(c),-.3,np.sin(c)),g2,'#eef7a8')
    else:          # mushroom cap with glowing dots
        def hut(q): x,y,z=q[...,0],q[...,1],q[...,2]; rr=np.sqrt(x*x+z*z); return np.maximum(ell(q,V(0,1.06,.01),(.365,.255,.355)),1.075-.045*np.cos(rr*8)-y)
        F.haut_(hut,[(-.40,.40),(.98,1.36),(-.38,.40)],.0125,lambda p:misch(p[:,1]+.02*np.sin(p[:,0]*14)*np.cos(p[:,2]*13),[(1.03,'#efe6cf'),(1.075,'#d8c8b8'),(1.09,g1),(1.32,g2)]),STOFF,5200,'head')
        for i in range(11): c=i*2.4; e=.10+.235*np.sqrt((i+.5)/11); e=min(e,.315); y=1.06+.255*np.sqrt(max(0,1-(e/.360)**2)); F.kugel((np.cos(c)*e,y-.004,.01+np.sin(c)*e),(.030+.010*(i%3),.016,.030+.010*(i%3)),'#c8fff0','head')
    # collar of moss and hair roots instead of clothes
    for i in range(12): c=i/12*2*np.pi; bl((np.cos(c)*.125,.775,.01+np.sin(c)*.105),(np.cos(c),-.12,np.sin(c)),.12+.025*(i%2),.095,-.35,'chest',(np.cos(c)*.2,1,np.sin(c)*.2),mo,g2 if not w else '#a8d8a0')
    for i in range(9): c=i/9*2*np.pi+.2; F.zacke((np.cos(c)*.125,.375,.03+np.sin(c)*.105),(np.cos(c)*.45,-1,np.sin(c)*.45),.10+.05*r.random(),.026,.026,ho,hd,'hips',LEDER,.2,auf=(np.cos(c),.2,np.sin(c)),blatt=False)
    for k,(yy,rx,rz,n) in enumerate([(.55,.150,.128,9),(.45,.158,.138,10)]):
        for i in range(n): c=(i+.5*k)/n*2*np.pi; bl((np.cos(c)*rx,yy,.03+np.sin(c)*rz),(np.cos(c)*.42,-1,np.sin(c)*.42),.20,.135,.22,'spine' if k==0 else 'hips',(np.cos(c),.2,np.sin(c)),mo if k else g1,g2)
    for s in(1,-1):
        for o,ri in(((s*.20,.72,.02),(s*.8,.7,.1)),((s*.31,.45,.0),(s*1,.25,.3))): bl(o,ri,.12,.07,-.2,'uarm'+('R' if s>0 else 'L') if o[1]>.6 else 'larm'+('R' if s>0 else 'L'),(0,0,-1),mo,g2)
    if not w:      # stone hammer: a field stone tied to a branch with vines
        F.rohr(np.array([(.36,.20,.14),(.36,.212,-.10),(.36,.245,-.36),(.36,.285,-.60)])*F.g,np.array([.017,.020,.022,.026])*F.g,'#6a4a30',LEDER,F.b('handR'),8,18)
        F.block((.36,.285,-.56),(.17,.25,.17),'#8f98a8','handR',.24,(.15,.1,.2),seed=3,farbe2='#b9c2cc')
        for A in(lambda c:(np.cos(c)*.094,0,np.sin(c)*.094),lambda c:(np.cos(c)*.094,np.sin(c)*.134,0)): F.rohr(np.stack([(np.array([.36,.285,-.56])+np.sign(np.array(A(c)))*np.abs(np.array(A(c)))**.6*np.array([.094,.134 if abs(A(c)[1])>0 else 1,.094])**.4)*F.g for c in np.linspace(0,2*np.pi,28)]),.012*F.g,g1,LEDER,F.b('handR'),6,40)
    else:          # glowing seed in a husk of leaves
        F.kugel((.36,.19,-.10),(.075,.085,.075),'#ff8a3c','handR'); [F.zacke((.36,.26,-.10),(np.cos(c),.5,np.sin(c)),.13,.06,.015,mo,'#7ac05a','handR',STOFF,-.3,auf=(np.cos(c),-1,np.sin(c))) for c in(0,2.1,4.2)]
    return F
# ---------------------------------------------------------------- Four-legged
def vb(k=1.,hals=0.): return {'hips':(None,(0,.82,.42)),'spine':('hips',(0,.84,.12)),'chest':('spine',(0,.84,-.20)),'neck':('chest',(0,.96,-.40)),'head':('neck',(0,1.14+hals,-.60)),'jaw':('head',(0,1.10+hals,-.66)),'vuR':('chest',(.13*k,.74,-.26)),'vlR':('vuR',(.15*k,.42,-.21)),'vfR':('vlR',(.15*k,.11,-.25)),'huR':('hips',(.12*k,.76,.42)),'hlR':('huR',(.145*k,.47,.35)),'hfR':('hlR',(.15*k,.25,.53))}
VE={'vfR':(.15,.02,-.33),'hfR':(.15,.03,.44),'jaw':(0,1.05,-.86),'head':(0,1.12,-.90)}
def bestie(q,k=1.,hals=0.,b=1.,bein=1.,schn=1.):
    J={n:np.array(v[1],np.float32) for n,v in vb(k,hals).items()}; t=smin(ell(q,V(0,.80,-.18),(.175*b,.225*b,.29)),ell(q,V(0,.83,.16),(.128*b,.150*b,.30)),.08); t=smin(t,ell(q,V(0,.82,.42),(.145*b,.180*b,.20)),.08); t=smin(t,cone(q,V(0,.90,-.32),J['head']+V(0,-.01,.04),.135*b,.095*b),.08); h=smin(ell(q,J['head']+V(0,.02,-.03),(.108,.100,.135)),cone(q,J['head']+V(0,-.005,-.12),J['head']+V(0,-.045,-.12-.20*schn),.064,.040),.045); t=smin(t,h,.04)
    v=smin(cone(q,J['vuR'],J['vlR'],.085*bein,.050*bein),cone(q,J['vlR'],J['vfR'],.050*bein,.036*bein),.03); v=smin(v,ell(q,J['vfR']+V(0,-.065,-.045),(.052*bein,.042,.078*bein)),.025); h2=smin(cone(q,J['huR'],J['hlR'],.105*bein,.055*bein),cone(q,J['hlR'],J['hfR'],.052*bein,.034*bein),.03); h2=smin(h2,cone(q,J['hfR'],V(.15*k,.06,.47),.036*bein,.036*bein),.02); h2=smin(h2,ell(q,V(.15*k,.040,.42),(.052*bein,.042,.080*bein)),.025)
    return np.maximum(smin(smin(t,v,.05),h2,.05),-q[...,1])
def dornwolf():
    F=Tier(1.15,vb(),VE); d,m,h='#2c2a44','#4a4a72','#a8a4d0'; F.haut_(bestie,[(-.27,.27),(-.02,1.32),(-1.02,.70)],.0165,lambda p:misch(p[:,1]-.10*(p[:,2]<-.6)*0+.02*np.sin(p[:,2]*30),[(0,d),(.35,m),(.62,h),(.80,m),(1.02,d)]),STOFF,8000); r=np.random.default_rng(2)
    for i in range(46):       # mane
        a=r.uniform(-2.0,2.0); t=r.uniform(0,1); o=np.array([np.sin(a)*.13,.93+.20*t+np.cos(a)*.10,-.30-.26*t]); F.zacke(o,(np.sin(a)*.9,.35+.5*np.cos(a),.95),.22+.09*r.random(),.085,.03,d,'#7c78b4','neck' if t>.45 else 'chest',STOFF,-.12,auf=(np.sin(a),np.cos(a),0))
    for i in range(20): w_=(i%10-4.5)*.22; t=i//10; F.zacke((np.sin(w_)*.12,.93-.10*t,-.44-.02*t+.10*abs(np.sin(w_))),(np.sin(w_)*.6,-1,-.42),.24,.09,.03,d,'#8a86c0','chest',STOFF,.12,auf=(np.sin(w_),0,-1))
    for i in range(9): z=-.34+i*.105; l=.30-.018*abs(i-3)*1.2; F.kristall((0,.985-.012*abs(i-2),z),(0,.9,.55),l,.036,'#7a3cc8','#ff8ae0','chest' if i<3 else 'spine' if i<6 else 'hips',GLUEH,5,i)
    for s in(1,-1):
        for i in range(4): F.kristall((s*.13,.90-.02*i,-.24+i*.075),(s*.8,.7,.5),.19-.02*i,.026,'#7a3cc8','#ff8ae0','chest',GLUEH,5,i)
        F.zacke((s*.062,1.225,-.55),(s*.35,1,.25),.20,.10,.05,d,'#8a86c0','head',STOFF,.1,auf=(0,0,-1)); F.kugel((s*.080,1.178,-.715),(.012,.017,.030),'#ff7ad8','head')
        for i in range(3): F.zacke((s*.085,1.13-.02*i,-.60),(s*.55,-.1-.3*i,.9),.17,.07,.02,m,h,'head',STOFF,-.1,auf=(s,0,0))
        for z in(-.80,-.85): F.zacke((s*.026,1.075,z),(0,-1,-.1),.055,.018,.018,'#ffffff','#ffffff','head',LEDER,0,auf=(1,0,0),blatt=False)
    F.kugel((0,1.105,-.945),(.020,.016,.014),'#1a1626','head',LEDER); K=F.kette('schw','hips',np.array([(0,.88,.60),(0,.86,.78),(0,.76,.98),(0,.70,1.18),(0,.68,1.36)])*F.g,steif=.8,luft=.35,schwer=.12,rad=.04)
    for i in range(34): t=(i/33)**.9; c=np.array([(0,.88,.56),(0,.86,.78),(0,.76,.98),(0,.70,1.18)]); k=min(int(t*3),2); o=c[k]+(c[k+1]-c[k])*(t*3-k); a=i*2.4; F.zacke(o+np.array([np.cos(a)*.03,np.sin(a)*.03,0]),(np.cos(a)*.45,np.sin(a)*.45,1),.26,.10,.03,d if i%3 else m,'#8a86c8' if i%4 else '#ff8ae0',K[min(k,3)],STOFF,.05,auf=(np.cos(a),np.sin(a),0))
    return F
def eiskoloss():
    F=Tier(3.3,vb(1.25,.10),VE); a,b,c='#5a86c4','#b4d4f0','#f4fbff'; F.haut_(lambda q:bestie(q,1.25,.10,1.32,1.45,.75),[(-.36,.36),(-.02,1.50),(-1.02,.74)],.0185,lambda p:misch(p[:,1]+.03*np.sin(p[:,2]*18+p[:,0]*9),[(0,a),(.4,b),(.75,c),(1.05,b)]),STOFF,9000); r=np.random.default_rng(4)
    for i in range(80): w=r.uniform(-1.9,1.9); t=r.uniform(0,1); o=np.array([np.sin(w)*(.20-.05*t),.88+.28*t+np.cos(w)*.12,-.20-.34*t]); F.zacke(o,(np.sin(w)*.8,-.35+.6*np.cos(w),.75),.25+.12*r.random(),.11,.03,'#dcebfa','#ffffff' if i%3 else '#9cc8f0','neck' if t>.5 else 'chest',STOFF,-.10,auf=(np.sin(w),np.cos(w),0))
    for i in range(26): w=r.uniform(-1.4,1.4); z=r.uniform(-.25,.55); F.kristall((np.sin(w)*.17,.92+np.cos(w)*.10,z),(np.sin(w)*1.1,.9*np.cos(w)+.25,.35),r.uniform(.16,.38),r.uniform(.028,.055),'#5aa8ea','#e8fbff','chest' if z<-.05 else 'spine' if z<.27 else 'hips',GLUEH if i%3==0 else METALL,6,i)
    for s in(1,-1):          # antlers of ice
        Q=np.array([(s*.07,1.32,-.60),(s*.24,1.50,-.52),(s*.36,1.74,-.46),(s*.34,2.02,-.48)]); F.rohr(Q*F.g,np.array([.034,.030,.022,.006])*F.g,'#8cc4f2',METALL,F.b('head'),7,22)
        for k,(o,d,l) in enumerate(((Q[0]*.4+Q[1]*.6,(s*.3,.5,-1),.30),(Q[1],(s*1,.45,-.3),.34),(Q[2]*.6+Q[1]*.4,(s*.1,.6,-1),.28),(Q[2],(s*1,.7,.2),.30),(Q[2]*.5+Q[3]*.5,(-s*.6,.8,-.4),.22))): F.kristall(o,d,l,.026,'#8cc4f2','#ffffff','head',GLUEH if k%2 else METALL,5,k)
        F.kugel((s*.082,1.285,-.735),(.014,.020,.034),'#7af0ff','head'); F.zacke((s*.09,1.28,-.55),(s*1,.1,.3),.20,.09,.04,'#dcebfa','#9cc8f0','head',STOFF,-.2,auf=(0,1,0))
        for z,kn in((-.29,'vf'),(.42,'hf')):
            for i in range(9): w=i/9*2*np.pi; F.zacke((s*.188+np.cos(w)*.05,.24,(z if kn=='vf' else .50)+np.sin(w)*.05),(np.cos(w)*.35,-1,np.sin(w)*.35),.20,.08,.03,'#dcebfa','#ffffff',kn+('R' if s>0 else 'L'),STOFF,.1,auf=(np.cos(w),0,np.sin(w)))
    K=F.kette('schw','hips',np.array([(0,.90,.62),(0,.84,.80),(0,.72,.95),(0,.60,1.05)])*F.g,steif=1.,luft=.4,schwer=.2,rad=.05)
    for i in range(24): t=i/23; w=i*2.4; F.zacke((np.cos(w)*.03,.90-.24*t,.60+.34*t),(np.cos(w)*.5,-.4+np.sin(w)*.5,1),.26,.10,.03,'#dcebfa','#9cc8f0',K[min(int(t*3),2)],STOFF,.0,auf=(np.cos(w),np.sin(w),0))
    return F
# ---------------------------------------------------------------- Stone beings
ST={'hips':(None,(0,.66,0)),'spine':('hips',(0,.80,0)),'chest':('spine',(0,1.00,0)),'neck':('chest',(0,1.26,-.02)),'head':('neck',(0,1.30,-.04)),'uarmR':('chest',(.38,1.20,0)),'larmR':('uarmR',(.50,.86,.0)),'handR':('larmR',(.52,.50,-.05)),'ulegR':('hips',(.16,.62,0)),'llegR':('ulegR',(.18,.36,-.02)),'footR':('llegR',(.18,.10,.02))}
def steinwesen(titan):
    g=2.05 if not titan else 5.2; F=Tier(g,ST,{'handR':(.52,.36,-.06),'head':(0,1.5,-.04),'footR':(.18,.03,-.1)}); s1,s2,s3=('#8f93a4','#c4c6cf','#6a6e80') if not titan else ('#7e7a70','#b8b09c','#5c5850'); gl,g2=('#6ff0e0','#e8fffb') if not titan else ('#ffd05a','#fff6cc'); go='#d8b062'; B=F.block; mo='#6fa84a'
    B((0,1.08,.01),(.60,.38,.36),s1,'chest',.32,farbe2=s2,keil=.72,seed=1); B((0,1.10,-.14),(.34,.28,.14),s2,'chest',.4,seed=2); B((0,.86,.0),(.26,.14,.22),s3,'spine',.3,seed=3); B((0,.68,.0),(.38,.17,.28),s1,'hips',.35,farbe2=s2,seed=4); B((0,.60,-.12),(.15,.20,.08),s2,'hips',.4,seed=5,keil=.5)
    F.rohr(np.stack([np.array([np.cos(a)*.108,1.10+np.sin(a)*.108,-.212])*g for a in np.linspace(0,2*np.pi,24)]),.014*g,go,METALL,F.b('chest'),7,48); F.kugel((0,1.10,-.195),(.080,.080,.035),gl,'chest'); stern(F,np.array([0,1.10,-.236])*g,.062*g,g2,F.b('chest'),GLUEH,4,dick=.006*g)
    B((0,1.385,-.05),(.21,.19,.22),s1,'head',.38,farbe2=s2,seed=6,keil=.8); B((0,1.475,-.03),(.26,.05,.25),s3,'head',.4,seed=7); F.kugel((0,1.375,-.155),(.050,.022,.022),gl,'head'); B((0,1.315,-.125),(.12,.055,.09),s2,'head',.4,seed=8,keil=.7)
    for s in(1,-1): F.zacke((s*.10,1.47,-.02),(s*.7,1,.1),.24,.07,.07,go if not titan else s2,'#fff0c0' if not titan else s3,'head',METALL if not titan else STOFF,.35,auf=(s*.8,-.6,0),blatt=False,flach=True)
    for S,s in(('R',1),('L',-1)):
        k=1.0 if not titan or s<0 else 1.18; B((s*.415,1.235,0),(.27*k,.25*k,.30*k),s1,'uarm'+S,.38,(0,0,-s*14),farbe2=s2,seed=10+s); B((s*.44,1.02,0),(.145,.24,.16),s3,'uarm'+S,.3,(0,0,s*16),seed=12+s); F.kugel((s*.50,.86,.0),.058,gl,'larm'+S); B((s*.515,.68,-.02),(.21*k,.30,.23*k),s1,'larm'+S,.32,(0,0,s*4),farbe2=s2,seed=14+s,keil=1.18); B((s*.525,.44,-.05),(.21*k,.20,.24*k),s2,'hand'+S,.36,seed=16+s); [B((s*(.48+.055*i-.0),.335,-.10),(.052,.12,.10),s3,'hand'+S,.35,(0,20,0),seed=20+i) for i in range(3)]; B((s*.44,.40,-.14),(.06,.10,.07),s3,'hand'+S,.35,seed=26)
        F.rohr(np.stack([np.array([s*.512+np.cos(a)*.128*k,.79,-.02+np.sin(a)*.130*k])*g for a in np.linspace(0,2*np.pi,9)]),.011*g,go,METALL,F.b('larm'+S),6,24); F.kugel((s*.18,.60,0),.060,gl,'uleg'+S); B((s*.172,.485,-.005),(.18,.22,.19),s1,'uleg'+S,.32,farbe2=s2,seed=30+s,keil=.85); F.kugel((s*.18,.355,-.01),.050,gl,'lleg'+S); B((s*.18,.215,.0),(.21,.25,.22),s1,'lleg'+S,.32,farbe2=s2,seed=32+s,keil=1.15); B((s*.18,.055,-.045),(.24,.11,.32),s3,'foot'+S,.32,seed=34+s,keil=1.05); B((s*.172,.37,-.10),(.11,.12,.06),s2,'lleg'+S,.4,seed=36)
        B((s*.415,1.372,.01),(.21*k,.035,.23*k),mo,'uarm'+S,.4,(0,0,-s*14),seed=40+s,farbe2='#a4cc62'); stern(F,np.array([s*.52,.69,-.145*k])*g,.05*g,go,F.b('larm'+S),METALL,4,dick=.004*g)
    r=np.random.default_rng(8); [B((r.uniform(-.24,.24),1.285,r.uniform(-.10,.14)),(.12,.03,.10),mo,'chest',.4,(r.uniform(0,90),0,0),seed=50+i,farbe2='#a4cc62') for i in range(5)]
    if titan:
        for i in range(16): w=r.uniform(-2.6,2.6); o=(np.sin(w)*.26,1.10+r.uniform(-.05,.16),.12+.08*np.cos(w)*0); F.kristall(o,(np.sin(w)*.8,.6,.9),r.uniform(.16,.34),r.uniform(.026,.045),'#f0a03c','#fff2b0','chest',GLUEH,6,i)
        for i,(x,y,z,k) in enumerate(((-.42,1.40,.05,'uarmL'),(.43,1.42,.04,'uarmR'),(.10,1.30,.12,'chest'),(-.18,1.30,.10,'chest'))):
            for j in range(11): a=j*2.4; F.zacke((x+np.cos(a)*.03,y,z+np.sin(a)*.03),(np.cos(a)*.8,1.1,np.sin(a)*.8),.13+.02*(j%3),.05,.012,'#4a8a3a','#b8dc5a',k,STOFF,-.4,auf=(np.cos(a),-1,np.sin(a)))
        F.rohr(np.array([(.40,1.38,.08),(.42,1.55,.10),(.38,1.70,.08),(.44,1.84,.06)])*g,np.array([.030,.022,.018,.010])*g,'#6a4a34',LEDER,F.b('uarmR'),7,14)
        for j in range(44): a=j*2.4; q=np.sqrt(j/44); y=1.86+.09*(1-q*q); F.zacke((.43+np.cos(a)*.17*q,y,.07+np.sin(a)*.17*q),(np.cos(a)*q,.75-.6*q,np.sin(a)*q),.12,.075,.02,'#4c9a44','#cbe66a','uarmR',STOFF,-.25,auf=(np.cos(a),-.6,np.sin(a)))
    return F
# ---------------------------------------------------------------- Wisp Mage
MA={'hips':(None,(0,.42,.0)),'spine':('hips',(0,.56,.0)),'chest':('spine',(0,.70,.0)),'neck':('chest',(0,.84,.0)),'head':('neck',(0,.88,-.01)),'uarmR':('chest',(.13,.78,.0)),'larmR':('uarmR',(.27,.66,-.03)),'handR':('larmR',(.36,.58,-.16))}
def magier():
    F=Tier(1.25,MA,{'handR':(.40,.57,-.22),'head':(0,1.3,.02)}); d,m,h,go,gl='#251f48','#46398a','#8a78e0','#e8c46a','#8fe8ff'; g=F.g
    F.haut_(lambda q:smin(smin(ell(q,V(0,.66,0),(.13,.18,.11)),ell(q,V(0,.98,-.01),(.150,.140,.140)),.04),smin(cone(q,V(.12,.78,0),V(.27,.66,-.03),.045,.030),cone(q,V(.27,.66,-.03),V(.37,.575,-.17),.030,.026),.02),.03),[(-.42,.42),(.44,1.16),(-.24,.18)],.012,d,STOFF,3000)
    for q0,(y0,y1,r0,r1,c1,c2) in enumerate(((.74,.10,.11,.29,m,h),(.70,.34,.125,.27,d,m))):
        f=lambda u,v,y0=y0,y1=y1,r0=r0,r1=r1,q0=q0:np.stack([np.sin(2*np.pi*u)*(r0+(r1-r0)*v**.8+.018*v*np.cos(2*np.pi*u*9)),y0+(y1-y0)*v-.09*v*np.abs(np.cos(2*np.pi*u*(3.5+q0)))+.03*v,-np.cos(2*np.pi*u)*(r0+(r1-r0)*v**.8+.018*v*np.cos(2*np.pi*u*9))*.92],-1)*g; K=ketten_an(F,'robe%d_'%q0,f,(0,.17,.33,.5,.67,.83,1),4,'chest',steif=.8,schwer=.35,luft=.45); F.bahn(f,57,12,c1,d,K,borte=(go,.06,0,1),um=True,verlauf=(c2,.3,1.),dicke=.004,falt=9.)
    # hat with a brim and a bent tip
    def hut(q): x,y,z=q[...,0],q[...,1],q[...,2]; r=np.sqrt(x*x+(z*1.0)**2); k=np.maximum(np.abs(y-1.055+.30*(r-.17)**1.*np.where(r>.17,1,0)*.5-.10*z)-.011,r-.36); return smin(k,smin(cone(q,V(0,1.06,0),V(0,1.30,.06),.165,.085),cone(q,V(0,1.30,.06),V(.0,1.46,.26),.085,.018),.05),.03)
    F.haut_(hut,[(-.40,.40),(.90,1.52),(-.40,.42)],.0125,lambda p:misch(p[:,1],[(1.0,d),(1.12,m),(1.45,h)]),STOFF,5200,'head'); F.rohr(np.stack([np.array([np.cos(a)*.168,1.10-.015*np.sin(a),np.sin(a)*.168+.005])*g for a in np.linspace(0,2*np.pi,20)]),.014*g,go,METALL,F.b('head'),6,40); stern(F,np.array([0,1.12,-.185])*g,.055*g,go,F.b('head'),METALL,5,dick=.01*g); F.kugel((0,1.45,.27),.030,gl,'head'); augen(F,.058,.965,-.136,.024,gl,'head',1.5)
    for S,s in(('R',1),('L',-1)):
        f=lambda u,v,s=s:(np.array([s*.17,.755,-.005])+(np.array([s*.37,.57,-.17])-np.array([s*.17,.755,-.005]))*v[...,None]+np.stack([s*np.cos(2*np.pi*u)*.35,np.sin(2*np.pi*u)-.35*v,.5*np.cos(2*np.pi*u)],-1)*(.045+.075*v**1.6)[...,None])*g; F.bahn(f,17,9,m,d,None,borte=(go,.10,0,1),um=True,verlauf=(h,.2,1.),dicke=.004,bw=lambda P,u,v:F.gewicht(P))
    F.rohr(np.array([(.385,.02,-.20),(.385,.55,-.20),(.385,1.02,-.20),(.385,1.16,-.26),(.385,1.20,-.36),(.385,1.13,-.42)])*g,.013*g,'#6a4a5a',LEDER,F.b('handR'),7,40); F.kugel((.385,1.02,-.42),(.060,.075,.060),gl,'handR'); [F.rohr(np.array([(.385,1.12,-.42),(.385+np.cos(a)*.072,1.03,-.42+np.sin(a)*.072),(.385,.93,-.42)])*g,.006*g,go,METALL,F.b('handR'),5,14) for a in np.linspace(0,2*np.pi,5)[:-1]]
    for i in range(3): a=i*2.1+.5; F.kristall((np.cos(a)*.34,.62+.10*np.sin(i*2.),.05+np.sin(a)*.30),(0,1,0),.12,.026,'#6ab8ff','#ffffff','spine',GLUEH,6,i)
    return F
# ---------------------------------------------------------------- Ember Knight
def glutritter():
    import helden2 as H; c=dict(jacke='#2a2228',hemd='#5a1c1e',hemd2='#c8402a',hose='#2c262c',stiefel='#332a30',hand='#241e24',leder='#3c2a28',gold='#e0903c',akzent='#e8502a',akzent2='#ff9a3c',futter='#8a2018',glanz='#ffb04a',umhang='#7a1a1a',platte='#4a3c44')
    F=Fig(True,1.85,'#3a2a2c'); H.koerper(F,c,dict(jacke='zu',aermel='eng',stiefel=.52,saum=.985,bein=.008,kragen='')); H.mantel(F,c,.48,((26,84),(96,172),(188,264),(276,334)),(.21,.23)); H.umhang(F,c,.22,'ganz',7); H.schulterplatte(F,c,'RL',1.55); g=F.g; k=F.b('head') if hasattr(F,'b') else F.idx('head'); T=Tier.__new__(Tier); T.__dict__=F.__dict__; T.seg=[]
    he=lambda q:np.maximum(np.maximum(smin(ell(q,V(0,1.475,.004),(.112,.130,.122)),cone(q,V(0,1.40,-.03),V(0,1.375,-.075),.085,.050),.04),-(np.sqrt(((np.abs(q[...,0])-.045)/.050)**2+((q[...,1]-1.462-.25*np.abs(q[...,0]))/.0125)**2)-1)*.012+1e3*(q[...,2]>-.03)*-1),-(np.maximum(np.abs(q[...,0])-.006,np.maximum(q[...,1]-1.44,1.36-q[...,1]))+1e3*(q[...,2]>-.05)))
    F.form(lambda p:(he((p/g).astype(np.float32))*g).astype(np.float32),[(-.15*g,.15*g),(1.31*g,1.63*g),(-.17*g,.15*g)],.0062*g,c['platte'],METALL,k,ziel=4200); F.form(lambda p:(ell((p/g).astype(np.float32),V(0,1.46,.0),(.098,.10,.104))*g).astype(np.float32),[(-.12*g,.12*g),(1.34*g,1.58*g),(-.12*g,.12*g)],.012*g,'#ff8a2c',GLUEH,k,ziel=400,line=0)
    for s in(1,-1):
        T.zacke((s*.085,1.545,.0),(s*.9,.75,.15),.34,.062,.062,'#4a3c44','#ff9a3c','head',METALL,.75,auf=(s*.7,-.9,0),blatt=False,n=11)
        for i in range(3): T.zacke((s*(.205+.015*i),1.33+.02*i,.05-.05*i),(s*.7,1,.15),.17-.02*i,.05,.04,'#e0903c','#ffd080','uarm'+('R' if s>0 else 'L'),METALL,.2,auf=(s,0,0),blatt=False,flach=True)
        for i in range(2): T.zacke((s*.33,1.02+.06*i,.02),(s*.8,.5,.5),.12,.04,.03,'#e0903c','#ffd080','larm'+('R' if s>0 else 'L'),METALL,.1,auf=(0,0,1),blatt=False,flach=True)
    r=np.random.default_rng(3)
    for i in range(22): t=i/21; T.zacke((r.normal(0,.012),1.60-.13*t,.02+.115*t),(r.normal(0,.25),.75-.9*t,.8),.22+.10*r.random(),.055,.03,'#ff6a24','#ffd86a','head',GLUEH,.15,auf=(1,0,0))
    return F
# ---------------------------------------------------------------- Nyxar
DR={'hips':(None,(0,1.0,.45)),'spine':('hips',(0,1.06,.12)),'chest':('spine',(0,1.10,-.25)),'hals0':('chest',(0,1.26,-.52)),'hals1':('hals0',(0,1.52,-.72)),'hals2':('hals1',(0,1.78,-.80)),'head':('hals2',(0,1.96,-.96)),'jaw':('head',(0,1.90,-1.02)),'sw0':('hips',(0,1.0,.74)),'sw1':('sw0',(0,.90,1.10)),'sw2':('sw1',(0,.76,1.46)),'sw3':('sw2',(0,.66,1.82)),'sw4':('sw3',(0,.64,2.18)),'vuR':('chest',(.21,.98,-.28)),'vlR':('vuR',(.27,.54,-.16)),'vfR':('vlR',(.27,.14,-.28)),'huR':('hips',(.20,.98,.46)),'hlR':('huR',(.28,.58,.34)),'hfR':('hlR',(.28,.26,.58)),'fa':None}
DR.pop('fa'); DR.update({'flaR':('chest',(.17,1.30,-.18)),'flbR':('flaR',(.85,1.86,-.10)),'flcR':('flbR',(1.60,1.92,-.05))})
def nyxar():
    F=Tier(3.4,DR,{'jaw':(0,1.82,-1.40),'head':(0,1.94,-1.40),'sw4':(0,.66,2.55),'vfR':(.27,.03,-.42),'hfR':(.28,.03,.46),'flcR':(2.75,1.45,.35)}); J={k:np.array(v[1],np.float32) for k,v in DR.items()}; d,m,h,gl,gl2='#1c1a38','#3a3470','#8a7cd0','#7a3cff','#ff9af0'; C=lambda q,a,b,r1,r2:cone(q,J[a],J[b],r1,r2)
    def f(q):
        t=smin(ell(q,V(0,1.06,-.20),(.255,.285,.40)),ell(q,V(0,1.0,.36),(.205,.225,.38)),.12); t=smin(t,C(q,'chest','hals0',.20,.155),.10); t=smin(t,C(q,'hals0','hals1',.155,.118),.05); t=smin(t,C(q,'hals1','hals2',.118,.098),.05); t=smin(t,C(q,'hals2','head',.098,.092),.05); t=smin(t,ell(q,V(0,1.985,-1.00),(.115,.098,.165)),.05); t=smin(t,cone(q,V(0,1.965,-1.12),V(0,1.925,-1.42),.082,.050),.05)
        for a,b,r1,r2 in(('hips','sw0',.19,.145),('sw0','sw1',.145,.108),('sw1','sw2',.108,.078),('sw2','sw3',.078,.052),('sw3','sw4',.052,.030)): t=smin(t,C(q,a,b,r1,r2),.05)
        v=smin(C(q,'vuR','vlR',.125,.072),C(q,'vlR','vfR',.072,.052),.04); v=smin(v,ell(q,V(.27,.065,-.35),(.085,.065,.13)),.04); w=smin(C(q,'huR','hlR',.155,.080),C(q,'hlR','hfR',.078,.052),.04); w=smin(w,cone(q,J['hfR'],V(.28,.08,.52),.052,.052),.03); w=smin(w,ell(q,V(.28,.065,.44),(.085,.065,.13)),.04); a=smin(cone(q,J['flaR'],J['flbR'],.080,.048),cone(q,J['flbR'],J['flcR'],.046,.034),.03); return np.maximum(smin(smin(smin(t,v,.07),w,.07),a,.06),-q[...,1])
    F.weich=.045; F.haut_(f,[(-1.68,1.68),(-.02,2.12),(-1.52,2.26)],.026,lambda p:misch(p[:,1]-np.interp(p[:,2],[-1.4,-.96,-.72,-.5,-.2,.4,1.1,2.2],[1.96,1.96,1.52,1.24,1.06,1.0,.9,.64]),[(-.9,d),(-.35,m),(-.10,h),(-.02,m),(.16,d)]),LEDER,15000)
    F.haut_(lambda q:np.maximum(smin(cone(q,V(0,1.885,-1.04),V(0,1.845,-1.38),.060,.036),cone(q,V(.05,1.93,-.98),V(0,1.88,-1.10),.030,.045),.03),q[...,1]-1.905),[(-.12,.12),(1.78,1.96),(-1.44,-.92)],.0115,m,LEDER,900,'jaw')
    # back crest and armour
    path=np.array([(0,2.075,-.95),(0,1.92,-.72),(0,1.68,-.58),(0,1.44,-.42),(0,1.36,-.20),(0,1.34,.05),(0,1.24,.34),(0,1.16,.62),(0,1.04,.95),(0,.88,1.28),(0,.76,1.64),(0,.70,2.0),(0,.68,2.35)]); kn=['head','hals2','hals1','hals0','chest','spine','hips','sw0','sw1','sw1','sw2','sw3','sw4']; Q=spline(path,40)
    for i in range(38): k=kn[int(np.argmin(np.linalg.norm(path-Q[i],axis=1)))]; tg=Q[min(i+1,39)]-Q[i]; l=.13+.16*np.sin(np.pi*min(1,(i+4)/40)); F.zacke(Q[i]-[0,.035,0],np.array([0,1.,.75])+tg/np.linalg.norm(tg)*.5,l,.085,.045,m,gl2 if i%2 else gl,k,GLUEH if i%2 else LEDER,.12,auf=(1,0,0) if i%1 else (0,-.6,1),blatt=False,flach=True)
    for s in(1,-1):
        S='R' if s>0 else 'L'
        for k,(o,r,l) in enumerate((((.07,2.045,-.93),(.55,.55,1),.52),((.095,2.00,-.94),(.9,.05,1),.34),((.09,1.95,-.95),(.9,-.4,.9),.22))): F.zacke(np.array(o)*[s,1,1],np.array(r)*[s,1,1],l,.065,.065,'#2a2648',gl2 if k==0 else '#c8b8ff','head',METALL,.35,auf=(0,-1,.4),blatt=False,n=10)
        F.kugel((s*.088,2.005,-1.125),(.014,.020,.036),gl2,'head'); [F.zacke((s*.045*(1-.4*i/4),1.925-.004*i,-1.16-.055*i),(s*.1,-1,-.1),.065-.006*(i%2),.020,.020,'#ffffff','#e8e0ff','head',LEDER,0,auf=(1,0,0),blatt=False,line=.3) for i in range(5)]
        for kn_,(x,y,z) in(('vf',(.27,.05,-.44)),('hf',(.28,.05,.34))): [F.zacke((s*(x+dx),y,z),(0,-.15,-1),.12,.045,.045,'#e8e0ff','#ffffff',kn_+S,LEDER,-.25,auf=(0,1,0),blatt=False) for dx in(-.055,0,.055)]
        # wing skin
        vk=spline(np.array([(.17,1.33,-.16),(.85,1.88,-.10),(1.60,1.94,-.05),(2.75,1.45,.35)]),60); hk=spline(np.array([(.16,1.10,.55),(.62,1.02,.98),(1.20,1.10,1.12),(1.85,1.16,1.02),(2.75,1.44,.36)]),60); fing=(0,.36,.62,.82,1.)
        def flg(u,v,s=s):
            i=np.clip(u,0,1)*59; a=np.stack([np.interp(i,np.arange(60),vk[:,c]) for c in range(3)],-1); b=np.stack([np.interp(i,np.arange(60),hk[:,c]) for c in range(3)],-1); q=np.zeros_like(u)
            for f0,f1 in zip(fing[:-1],fing[1:]): q+=np.where((u>=f0)&(u<f1),np.sin(np.pi*(u-f0)/(f1-f0)),0)
            t=v*(1-.20*q); P=a+(b-a)*t[...,None]; P[...,1]-=.10*np.sin(np.pi*v)*q; return P*np.array([s,1,1])*F.g
        F.bahn(flg,61,12,'#3a2a7a','#2a1e58',None,borte=(gl,.035,0),dicke=.010,verlauf=('#c04ae0',.35,1.),falt=3.,bw=lambda P,u,v:F.gewicht(P))
        for f0 in fing[1:-1]: v_=np.linspace(0,1,6); F.rohr(flg(np.full(6,f0),v_)+[0,.012*F.g,0],np.linspace(.026,.006,6)*F.g,d,LEDER,F.gewicht,6,16)
        F.rohr(np.array([J['flcR'],vk[50],vk[59]])*[s,1,1]*F.g,np.array([.034,.022,.006])*F.g,d,LEDER,F.gewicht,6,14); F.zacke(np.array([s*1.60,1.95,-.06]),(s*.1,1,-.5),.20,.05,.05,'#c8b8ff','#ffffff','flc'+S,LEDER,0,auf=(1,0,0),blatt=False)
        for i in range(7): F.kristall((s*.20,1.20-.05*i*0,-.36+i*.13),(s*.75,.8,.45),.20,.034,gl,gl2,'chest' if i<3 else 'spine' if i<5 else 'hips',GLUEH,5,i)
    for i in range(5): a=(i-2)*.45; F.zacke((0,.66,2.48),(np.sin(a),np.cos(a)*.3,.8),.42-.06*abs(i-2),.12,.03,m,gl2,'sw4',GLUEH,0,auf=(0,1,0),flach=True)
    F.kugel((0,1.0,-.545),(.07,.09,.05),gl2,'chest'); return F
# ---------------------------------------------------------------- Funkel, the star being (companion)
def funkel():
    F=Tier(.42,{'hips':(None,(0,.40,.05)),'spine':('hips',(0,.5,.02)),'head':('spine',(0,.72,0)),'ohrR':('head',(.17,1.0,.03)),'uarmR':('spine',(.13,.56,-.05))},{'head':(0,1.0,0),'ohrR':(.34,1.42,.10),'uarmR':(.20,.44,-.12)}); w,b,go='#fdfbff','#9ad4ff','#ffd66a'
    F.haut_(lambda q:smin(smin(ell(q,V(0,.78,0),(.265,.235,.235)),ell(q,V(0,.46,.03),(.150,.180,.140)),.06),smin(cone(q,V(.13,.56,-.05),V(.20,.43,-.12),.042,.036),cone(q,V(.075,.34,.0),V(.085,.24,-.05),.055,.046),.01),.03),[(-.32,.32),(.18,1.06),(-.28,.28)],.016,lambda p:misch(p[:,1],[(.2,b),(.42,w),(1.,w)]),STOFF,3600)
    for s in(1,-1): F.zacke((s*.13,.93,.02),(s*.55,1,.15),.62,.24,.09,w,b,'ohr'+('R' if s>0 else 'L'),STOFF,.25,auf=(0,0,-1),n=9); F.kugel((s*.105,.765,-.218),(.036,.056,.018),'#2a3a7a','head',LEDER); F.kugel((s*.105+.012,.785,-.234),(.013,.018,.008),'#ffffff','head',GLUEH,0.,70); F.kugel((s*.180,.695,-.165),(.036,.018,.018),'#ffb0c0','head',STOFF,0.,70)
    stern(F,np.array([0,.915,-.215])*F.g,.075*F.g,go,F.b('head'),GLUEH,4,dick=.02*F.g); K=F.kette('schweif','hips',np.array([(0,.42,.14),(0,.44,.34),(0,.56,.52),(0,.74,.62)])*F.g,steif=.7,luft=.3,schwer=-.1,rad=.03)
    for i in range(18): t=i/17; a=i*2.4; F.zacke((np.cos(a)*.03,.42+.16*t,.14+.34*t),(np.cos(a)*.35,.35+.5*t+np.sin(a)*.35,1),.30,.15,.05,w,b if i%3 else go,K[min(int(t*3),2)],STOFF,.2,auf=(np.cos(a),np.sin(a),0))
    return F
ALLE={'tropf_glut':lambda:tropf('glut'),'tropf_frost':lambda:tropf('frost'),'tropf_blitz':lambda:tropf('blitz'),'tropf_wind':lambda:tropf('wind'),'wurzling':lambda:wurzling('keule'),'wurfling':lambda:wurzling('wurf'),'dornwolf':dornwolf,'waechter':lambda:steinwesen(False),'magier':magier,'titan':lambda:steinwesen(True),'koloss':eiskoloss,'glutritter':glutritter,'nyxar':nyxar,'funkel':funkel}
