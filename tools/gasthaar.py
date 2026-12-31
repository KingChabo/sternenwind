"""Hair of the two heroines: Luna (moon blonde, side parting, long braid with golden clasps), Emi (coral red, two hair buns, parted fringe, pinwheel)"""
import numpy as np
from figur import hx,spline,ss,HAAR,METALL,STOFF,LEDER
from netz import grid,facenormals
class Werk:
    """strands on the head (f: spot seen from the front, X: head units) and along the body (path at distance ab)"""
    def __init__(s,L,vol): s.L,s.vol,s.K,s.k=L,vol,L.kinn,L.kk; s.P=L.P; s.my=s.K[1]+.125*s.k; s.r=np.random.default_rng(3)
    def X(s,x,y,z): return np.array([x,y,z])*s.k+s.K
    def f(s,x,y,off):
        el=np.degrees(np.arcsin(np.clip((y-.133)/(.0905+off*s.vol),-1,1))); a=np.linspace(0,90,181); q=(s.L.S(a,el,off*s.vol)[:,0]-s.K[0])/s.k; i=int(np.argmax(q)); return (float(np.interp(min(abs(x),q[i]),q[:i+1],a[:i+1]))*(1 if x>=0 else -1),el,off)
    def hz(s,x,y,sg,ab): m=(np.abs(s.P[:,0]-x)<.022)&(np.abs(s.P[:,1]-y)<.016); return sg*((s.P[m,2]*sg).max()+ab) if m.any() else s.K[2]+sg*(.05+ab)
    def um(s,az,y,r,tief=1.): a=np.radians(az); return s.K+np.array([np.sin(a)*r,y,.022-np.cos(a)*r*tief])           # all around the neck, y below the chin
    def weg(s,Q,n,sg,ab,glatt):
        C=spline(np.array([s.L.S(q[0],q[1],q[2]*s.vol) if isinstance(q,tuple) else q for q in Q]),90); w=np.exp(-(np.arange(-14,15)/glatt)**2); w/=w.sum()
        def gl(C): E=np.vstack([2*C[0]-C[14:0:-1],C,2*C[-1]-C[-2:-16:-1]]); return np.stack([np.convolve(E[:,q],w,'valid') for q in range(3)],1)
        for _ in range(3 if sg else 1):
            C=gl(C)
            if sg:
                for c in C:
                    if c[1]<s.K[1]-.022: z=s.hz(c[0],c[1],sg,ab); c[2]=max(c[2],z) if sg>0 else min(c[2],z)
        C=gl(C) if sg else C; t=np.linspace(0,1,n)**.9; q=np.linspace(0,1,90); return np.stack([np.interp(t,q,C[:,a]) for a in range(3)],1)
    def st(s,Q,b,F,seed,ke=None,sg=0,ab=.012,n=28,glatt=4.,**o):
        C=s.weg(Q,n,sg,ab,glatt); lang=any(not isinstance(q,tuple) for q in Q) and C[:,1].min()<s.K[1]; mi=np.stack([0*C[:,0],np.minimum(C[:,1],s.my),0*C[:,0]+s.K[2]+.004],1); o={'d':b*.24,'voll':.5,'start':.4,'spitz':.9,**o}; s.L.straehne(C,b,farbe=F,seed=seed,n=n,knochen=ke,mitte=mi if lang else None,**o)
    def ketten(s,L,hinten,vorn,x=.080,xv=.082):
        K=s.K; h={}
        for n,q in(('haarR',x),('haarM',0.),('haarL',-x)): h[n]=L.kette(n,'head',[np.array([q,K[1]+y,max(s.hz(q,K[1]+y,1,.022),K[2]+.085)]) for y in hinten],.62,.45,.30,.004)
        for n,q in(('locR',xv),('locL',-xv)): h[n]=L.kette(n,'head',[np.array([q,K[1]+y,(K[2]-.030 if y>-.03 else s.hz(q,K[1]+y,-1,.014))]) for y in vorn],.65,.45,.30,.004)
        return h
def schale(L,farbe,vorn=(58,54,34,6,-14,-22),off0=.0225,mitte=24):
    """shell of hair over the top and back of the head with soft grooves"""
    az=np.linspace(-180,180,145); lim=np.interp(np.abs(az),[0,40,62,80,110,180],vorn); t=np.linspace(0,1,30)[:,None]; el=90*(1-t)+lim*t; A=np.repeat(az[None],30,0); g=1-np.abs(np.sin(np.radians(A-mitte)*9)); off=off0+.0030*np.sin(np.pi*t)-.0024*g**3*ss(.12,.5,t)-.014*ss(.86,1.,t); P=L.S(A,el,off).reshape(-1,3); T=grid(30,145); c=np.array([0,.125,.004])*L.kk+L.kinn; N=P-c; N/=np.linalg.norm(N,axis=1,keepdims=True)
    if (facenormals(P,T)*(P[T].mean(1)-c)).sum()<0: T=T[:,::-1]
    L.add(P,T,N,hx(farbe),HAAR,(4,0,0,0),(1,0,0,0),uv=np.stack([A.ravel()/20,np.degrees(np.arcsin(np.clip(N[:,1],-1,1)))/90],1),uv2=.31,line=.8)
def luna(L):
    H=('#f2e0ae','#e2c078'); D=('#e4cb8e','#cda255'); T_=('#ab8747','#86652f'); HL=('#fbf0cd','#efd590'); O=('#edd8a0','#dcb76b'); GO='#dcb458'
    from kleid import kugel; import gaeste
    w=Werk(L,.72); f,X,st,K,k,r=w.f,w.X,w.st,w.K,w.k,w.r; L.hl=1.; L.kappe(D[1],vorn=36,seite=-4,hinten=-66,off=.006,dunkel=1.); kopf=((4,0,0,0),(1,0,0,0))
    # braid: centre line above the coat, right beside the cape
    ys=np.array([.046,-.040,-.125,-.210,-.290,-.370,-.440]); x=np.array([.0,.012,.026,.036,.042,.046,.048]); z=np.array([w.hz(a,K[1]+y,1,.026) for a,y in zip(x,ys)]); z=np.maximum.accumulate(np.r_[K[2]+.088,np.maximum(z[1:],K[2]+.104)]); M=np.stack([x,K[1]+ys,z],1); ids=L.kette('zopf','head',M,.36,.55,1.35,.016); C=lambda s:np.stack([np.interp(s,np.linspace(0,1,120),q) for q in spline(M,120).T],-1); aus=np.array([.10,.0,1.]); aus/=np.linalg.norm(aus); qx=np.array([1.,0,-.10])
    L.straehne(C(np.linspace(0,.97,12)),.040,.026,farbe=T_,knochen=ids,n=30,mitte=C(np.linspace(0,.97,30))-aus*.05,voll=.92,start=.9)
    n=26
    for i in range(n):
        s=i/n*.90; q=1 if i%2 else -1; b=.0290*(1-.34*s); F=(H,O,D,H,HL)[i%5]; g=lambda ds,x_,o:C(min(s+ds,1.))+qx*(q*b*x_)+aus*o; Q=np.array([g(-.012,.60,.000),g(.012,1.04,.008),g(.045,.80,.0175),g(.080,.10,.0205),g(.112,-.55,.012),g(.128,-.80,.002)]); L.straehne(Q,.0360*(1-.28*s),.0150,farbe=F,knochen=ids,n=15,seed=i,mitte=C(np.linspace(max(s-.012,0),min(s+.128,1.),15))-aus*.045,voll=.55,start=.35,spitz=.7,ruhig=.5)
    e=C(.93)
    for i in range(9): a=i*2*np.pi/9; d=qx*np.cos(a)+aus*np.sin(a); l=r.uniform(.070,.105); L.straehne(np.array([e+d*.006,e+d*.017-[0,.022,0],e+d*.021-[0,.050,0],e+d*.010-[0,l,0]]),.020,.009,farbe=(H,D,HL)[i%3],knochen=ids,n=12,seed=60+i,mitte=e-[0,.05,0]-d*.02,voll=.45,spitz=.8)
    for s,rr in((.925,.0185),(.085,.0270)): c=C(s); v=np.linspace(0,2*np.pi,25); [L.rohr(c+(qx*np.cos(v)[:,None]*rr*1.05+aus*(np.sin(v)[:,None]*rr*.85+.004))+[0,o,0],.0036,GO,METALL,lambda P:L.kettgew(P,ids),n=7,m=48,line=.4) for o in(.005,-.005)]
    gaeste.sichel(L,C(.925)+aus*.024,[.1,0,1.],.0135,GO,lambda P:L.kettgew(P,ids),dick=.26,dreh=np.pi/2); kugel(L,C(.030)+aus*.020,[.1,.25,1.],.0140,(GO,'#fbe7a8'),kopf,flach=.45,rahmen=GO,rr=.2); gaeste.sichel(L,C(.030)+aus*.027,[.1,.25,1.],.0225,GO,kopf,dick=.22,dreh=np.pi/2)
    # combed back: from the hairline to the nape
    for j,(o,F,b,dv) in enumerate(((.012,T_,.060,0),(.018,D,.050,7),(.023,H,.044,3))):
        for sd in(1,-1):
            for i,(a0,e0,a1,e1) in enumerate(((70,-4,124,-34),(62,8,120,-22),(56,22,118,-8),(50,36,122,8),(42,50,130,22),(28,66,142,34),(12,80,156,42))):
                a0+=dv; st([(sd*a0,e0,o*.55),(sd*(a0*.72+a1*.28),e0*.80+e1*.20+4,o+.006),(sd*(a0*.35+a1*.65),e0*.42+e1*.58,o+.008),(sd*a1,e1-6,o+.006),(sd*(a1*.45+99),e1*.4-30,o+.008),(sd*174,-46,o+.010),C(.03)+qx*sd*.008-aus*.004,C(.08)+qx*sd*.004],b*r.uniform(.88,1.08),F if (i+j)%4 else HL,j*30+i+sd*7,n=30,glatt=3.2,voll=.74,start=.30,spitz=.8,d=.010)
    # fringe: parted on the left, swept long to the right; short behind the ear on the left
    p=(-24,82,.022)
    for i,((x,y),(mx,my),(ox,oy),b,F,o) in enumerate((((.0830,.040),(.082,.112),(.036,.190),.032,D,.002),((.0800,.066),(.076,.128),(.028,.194),.032,O,.005),((.0660,.084),(.062,.142),(.016,.198),.030,H,.003),((.0480,.096),(.046,.150),(.004,.200),.028,D,.006),((.0300,.108),(.026,.158),(-.008,.201),.026,O,.004),((.0120,.122),(.008,.166),(-.018,.201),.022,H,.007),((.0560,.080),(.056,.138),(.012,.199),.012,HL,.010),((.0220,.106),(.022,.156),(-.004,.202),.010,HL,.010))):
        st([p,f(ox,oy+.008,.034+o),f(ox*.45+mx*.55,my*.55+oy*.45,.036+o),f(mx,my,.034+o),f(x*.55+mx*.45,y*.6+my*.4,.027+o),f(x,y,.017+o)],b,F,300+i,n=30,glatt=3.4,voll=.42,start=.44,spitz=.80,d=.009)
    for i,((x,y),(mx,my),b,F,o) in enumerate((((-.0830,.070),(-.074,.140),.030,D,.002),((-.0720,.096),(-.062,.156),.026,O,.005),((-.0600,.112),(-.052,.168),.016,HL,.008))): st([p,f(-.036,.198,.032+o),f(mx,my,.032+o),(-78-i*3,2+i*9,.026+o),(-94-i*4,-14+i*9,.022+o),(-112,-28+i*9,.012)],b,F,320+i,n=28,glatt=3.2,voll=.55,start=.44,spitz=.8,d=.009)
    # temples: a long strand below the chin on the right, only a fine curl on the left
    ke=L.kette('locR','head',[np.array([.086,K[1]+y,K[2]+zz]) for y,zz in((.030,-.040),(-.020,-.046),(-.065,-.048),(-.105,-.046))],.62,.45,.32,.004)
    for i,(dx,y1,b,F,q) in enumerate(((.0,-.092,.026,H,.006),(.008,-.066,.020,D,-.004),(-.006,-.050,.013,HL,.008))): st([(36,82,.020),f(.066,.180,.030),f(.0865+dx*.4,.132,.030),X(.0900+dx,.084,-.036),X(.0885+dx+q,.034,-.044),np.array([.086+dx,K[1]-.012,K[2]-.046]),np.array([.082+dx+q,K[1]+y1*.6,K[2]-.050]),np.array([.074+dx,K[1]+y1,K[2]-.050])],b,F,200+i,ke,0,n=32,glatt=3.,voll=.58,start=.45,spitz=.8,d=b*.30)
    st([(-56,46,.026),(-70,14,.028),X(-.0880,.088,-.030),X(-.0880,.050,-.036),X(-.0830,.020,-.042),X(-.0880,.002,-.044)],.013,HL,230,n=24,voll=.5,start=.3,d=.005)
    schale(L,H[0],mitte=-24,off0=.0150,vorn=(54,46,28,4,-20,-34))
    # golden crescent as a hair clip on the left
    c=np.array([0,.125,.004])*k+K; o=L.S(-70,34,.034); nn=o-c; gaeste.sichel(L,o,nn,.0240,GO,kopf,dick=.22,auf=.75,dreh=.9); o=L.S(-62,37,.038); kugel(L,o,nn,.0060,('#8fa4e8','#f6efd8'),kopf,flach=.8,rahmen=GO,rr=.25)
def emi(L):
    H=('#f7947f','#ee7763'); D=('#ea7d69','#d95f4f'); T_=('#b9503f','#9c3f33'); HL=('#ffb39c','#f98f79'); GR='#4e8f63'
    from kleid import kugel; import gaeste
    w=Werk(L,.74); f,X,st,K,k,r=w.f,w.X,w.st,w.K,w.k,w.r; L.hl=.95; L.kappe(D[1],vorn=36,seite=-4,hinten=-66,off=.006,dunkel=1.); kopf=((4,0,0,0),(1,0,0,0)); c=np.array([0,.125,.004])*k+K
    KN_=(122,44)                                                  # place of the two hair buns: angle, height
    for j,(o,F,b) in enumerate(((.010,T_,.062),(.016,D,.050),(.021,H,.044))):      # everything combed up to the buns, centre parting at the back
        for sd in(1,-1):
            for i,(a0,e0) in enumerate(((8,80),(30,64),(42,48),(50,33),(57,18),(63,4),(72,-10),(98,-24),(124,-42),(150,-50),(174,-48),(178,-14),(178,20),(176,54))):
                seite=26<a0<84; a0=a0+(j*4 if a0<100 else -j*3 if a0<170 else 0); u=o; o=o+(.0030*(i%2)+.002*j if seite else 0)
                if seite and j==1: o=u; continue
                q=lambda t,h:(sd*(a0*(1-t)+KN_[0]*t),e0*(1-t)+KN_[1]*t,o+h); st([(sd*a0,e0,o*.55),q(.20,.004),q(.42,.007),q(.62,.008),q(.80,.002)] if seite else [(sd*a0,e0,o*.55),q(.25,.005),q(.5,.009),q(.8,.013),q(1.,.016)],b*r.uniform(.88,1.06)*(.8 if a0>170 or 26<a0<84 else 1.),F if (i+j)%4 else HL,j*40+i+sd*17,n=22,glatt=3.,voll=.80,start=.22,spitz=.6,d=.009); o=u
    for sd in(1,-1):
        o=L.S(sd*KN_[0],KN_[1],.030); n=o-c+np.array([0,.012,0]); n/=np.linalg.norm(n); up=np.array([0,1.,0])-n*n[1]; up/=np.linalg.norm(up); a=np.cross(up,n); R=.0430; o=o+n*.006; kugel(L,o,n,R*.90,(D[0],T_[0]),kopf,flach=.90,mat=HAAR,line=.9,m=22) if 0 else L.loft(np.array([o+n*np.cos(q)*R*.84+(a*np.cos(v)[:,None]+up*np.sin(v)[:,None])*R*.90*np.sin(q) for v in[np.linspace(0,2*np.pi,24,endpoint=False)] for q in np.linspace(.05,np.pi*.62,10)]),D[1],HAAR,kopf,line=.9)
        for i in range(3):                                         # three strands curl into a snail
            v=np.linspace(0,1,34); ph=i*2*np.pi/3; q=np.pi*(.60-.56*v); an=sd*(ph+v*2*np.pi*1.25); Q=o+n*(np.cos(q)*R*.90)[:,None]+(a*np.cos(an)[:,None]+up*np.sin(an)[:,None])*(np.sin(q)*R*1.0)[:,None]; L.straehne(Q,.0270,.0100,farbe=(H,HL,D)[i],n=40,seed=80+i,mitte=np.repeat((o-n*.012)[None],40,0),voll=.72,start=.40,spitz=.6,ruhig=.45)
        v=np.linspace(0,2*np.pi,33); L.rohr(o-n*R*.10+(a*np.cos(v)[:,None]+up*np.sin(v)[:,None])*R*.93,.0046,GR,STOFF,kopf,n=8,m=60,line=.6)      # green hair ribbon
        for i,(da,l,b) in enumerate(((-.5,.050,.013),(.35,.062,.015),(1.1,.040,.010))): d=a*np.sin(da)*-sd-up*np.cos(da)*.75; st_=o-n*R*.05+d*R*.75; L.straehne(np.array([st_,st_+n*.010+d*l*.45,st_+n*.016+d*l*.85+a*sd*.004,st_+n*.010+d*l*1.2-a*sd*.004]),b,b*.4,farbe=(H,D,HL)[i],n=14,seed=90+i,mitte=st_-n*.05,voll=.45,spitz=.8)
    # fringe parted in the middle, blown lightly outward
    for sd in(1,-1):
        for i,((x,y),(mx,my),(ox,oy),b,F,o) in enumerate((((.0840,.062),(.078,.126),(.036,.192),.030,D,.002),((.0740,.080),(.066,.140),(.026,.196),.030,H,.005),((.0560,.092),(.048,.150),(.016,.200),.028,H,.003),((.0360,.100),(.030,.156),(.009,.202),.025,D,.006),((.0650,.074),(.056,.144),(.020,.199),.012,HL,.010),((.0220,.116),(.016,.164),(.004,.203),.016,HL,.008))):
            y+=.006*(sd<0)*(i%2); st([(sd*8,84,.022),f(sd*ox,oy+.004,.033+o),f(sd*(ox*.4+mx*.6),oy*.45+my*.55,.036+o),f(sd*mx,my,.034+o),f(sd*(x*.6+mx*.4),y*.65+my*.35,.026+o),f(sd*x,y,.020+o),f(sd*(x+.010),y-.004,.026+o)],b,F,300+i+sd*9,n=30,glatt=3.,voll=.50,start=.44,spitz=.80,d=.009)
        ke=L.kette('loc'+('R' if sd>0 else 'L'),'head',[np.array([sd*.086,K[1]+y,K[2]+z]) for y,z in((.045,-.038),(.010,-.044),(-.022,-.046))],.62,.45,.30,.004)
        for i,(dx,y1,b,F) in enumerate(((.0,-.004,.022,H),(.007,.018,.016,D),(-.004,.030,.010,HL))): st([(sd*48,72,.020),f(sd*.074,.168,.028),f(sd*(.0870+dx*.4),.122,.026),X(sd*(.0890+dx),.080,-.036),X(sd*(.0860+dx),.036,-.044),X(sd*(.0800+dx),y1+.008,-.050),X(sd*(.0900+dx),y1-.004,-.054),X(sd*(.1010+dx),y1+.004,-.050)],b,F,200+i+sd*5,ke,0,n=30,glatt=2.6,voll=.55,start=.45,spitz=.8,d=b*.32)
    for i,(x,l,b) in enumerate(((-.022,.000,.013),(.014,-.010,.015),(-.004,.006,.011),(.034,.008,.011),(-.038,.012,.012))): st([(180-x*600,-30,.012),(180-x*600,-46,.014),X(x*1.1,.044+l*.5,.066),X(x*1.3,.022+l,.066),X(x*1.6+.004,.006+l,.074)],b,(D,H,HL)[i%3],240+i,None,1,.008,n=20,voll=.5,start=.5,spitz=.8,d=b*.35)      # fluff at the nape
    schale(L,H[0],mitte=0,off0=.0140,vorn=(54,46,28,4,-20,-34))
    st([(4,78,.018),(10,84,.052),(24,78,.080),(44,66,.082)],.013,HL,250,n=18,voll=.4,start=.6,d=.005); st([(-3,80,.018),(-12,86,.044),(-30,80,.062)],.010,H,251,n=16,voll=.4,start=.6,d=.004)      # two cheeky hairs on top
    o=L.S(-76,40,.040); gaeste.windrad(L,o,o-c+np.array([0,0,-.02]),.036,('#efb43e','#fbf3e2','#7fbf86','#fbf3e2'),kopf); q=o-c; q/=np.linalg.norm(q); L.rohr(np.array([o-q*.002,o-q*.024+[0,-.010,.012]]),.0022,'#c98f58',LEDER,kopf,n=6,m=6,line=.4)
