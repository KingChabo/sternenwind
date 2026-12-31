"""24 weapons -> assets/gen/waffen.bin. Grip at the origin, blade towards +Y, flat side towards Z. Same vertex data as the figures (figur.gdshader)."""
import numpy as np, json, os
from netz import *
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','gen'); hx=lambda h:np.array([int(h.lstrip('#')[i:i+2],16)/255 for i in(0,2,4)]); W={}
STOFF,HAUT,GES,HAAR,METALL,LEDER,GLUEH=range(7)
class M:
    def __init__(s): s.p=[]
    def add(s,P,T,N,C,mat,line=1.): n=len(P); C=np.broadcast_to(np.asarray(C,float),(n,3)); s.p.append((P,N,hull(P,T),np.concatenate([C,np.full((n,1),line)],1),np.zeros((n,2)),np.stack([np.full(n,float(mat)),np.zeros(n)],1),T))
    def flach(s,P,T,C,mat,line=1.):
        P=np.asarray(P,float); T=np.asarray(T); H=hull(P,T); Q=P[T].reshape(-1,3); fn=facenormals(P,T); fn=fn/(np.linalg.norm(fn,axis=1,keepdims=True)+1e-12); n=len(Q); C=np.asarray(C,float); C=np.broadcast_to(C,(n,3)) if C.ndim==1 else C[T].reshape(-1,3); s.p.append((Q,np.repeat(fn,3,0),H[T].reshape(-1,3),np.concatenate([C,np.full((n,1),line)],1),np.zeros((n,2)),np.stack([np.full(n,float(mat)),np.zeros(n)],1),np.arange(n).reshape(-1,3)))
    def klinge(s,L,R,d,f1,f2=None,mat=METALL,grat=.0,line=1.):
        """L, R: left and right edge as rows of (x,y) with equal length; centre ridge with thickness d(t)"""
        L,R=[spline(np.array(x,float),26) if len(x)>2 else np.linspace(x[0],x[1],26) for x in(L,R)]; n=26; t=np.linspace(0,1,n); D=np.interp(t,np.linspace(0,1,len(d)),d) if np.ndim(d) else np.full(n,d); c=(L+R)/2+(R-L)*grat; z=lambda q,h:np.stack([q[:,0],q[:,1],h],1); P=np.concatenate([z(L,0*D),z(c,-D),z(R,0*D),z(c,D)]); T=[]
        for a in range(4):
            b=(a+1)%4
            for i in range(n-1): p=a*n+i; q=b*n+i; T+=[(p,q,q+1),(p,q+1,p+1)]
        T=np.array(T); g=(facenormals(P,T)*(P[T].mean(1)-np.stack([np.interp(P[T].mean(1)[:,1],c[:,1],c[:,0]) if (np.diff(c[:,1])>0).all() else P[T].mean(1)[:,0]*0+c[:,0].mean(),P[T].mean(1)[:,1],0*T[:,0]],1))).sum(1)<0; T[g]=T[g][:,::-1]; f1=hx(f1); f2=hx(f2) if f2 else f1; k=np.tile(t,4)[:,None]; s.flach(P,T,f1*(1-k)+f2*k,mat,line)
    def stab(s,Q,r,f,mat,n=10,m=None,line=1.):
        C=spline(np.array(Q,float),m or len(Q)*5); tg=np.gradient(C,axis=0); tg/=np.linalg.norm(tg,axis=1,keepdims=True)+1e-9; a=np.cross(tg,[.05,.02,1.]); a/=np.linalg.norm(a,axis=1,keepdims=True)+1e-9; b=np.cross(tg,a); w=np.linspace(0,2*np.pi,n,endpoint=False); R=np.interp(np.linspace(0,1,len(C)),np.linspace(0,1,len(np.atleast_1d(r))),np.atleast_1d(r)); N=(a[:,None]*np.cos(w)[None,:,None]+b[:,None]*np.sin(w)[None,:,None]); P=(C[:,None]+N*R[:,None,None]).reshape(-1,3); T=grid(len(C),n,True); N=N.reshape(-1,3)
        if (facenormals(P,T)*N[T[:,0]]).sum()<0: T=T[:,::-1]
        s.add(P,T,N,hx(f),mat,line)
    def stein(s,o,r,f,mat=GLUEH,n=6):
        r=np.broadcast_to(np.asarray(r,float),(3,)); w=np.arange(n)/n*2*np.pi; P=np.concatenate([[[0,1,0]],np.stack([np.cos(w),0*w,np.sin(w)],1),[[0,-1,0]]])*r+o; T=[]
        for i in range(n): j=(i+1)%n; T+=[(0,1+j,1+i),(n+1,1+i,1+j)]
        T=np.array(T); g=(facenormals(P,T)*(P[T].mean(1)-o)).sum(1)<0; T[g]=T[g][:,::-1]; s.flach(P,T,hx(f),mat,.5)
    def griff(s,l,r,f,gold,u=0.): s.stab([(0,-l+u,0),(0,-l*.5+u,0),(0,u,0)],[r*.92,r*1.08,r*.95],f,LEDER,9,12); [s.stab([(0,y-.003,0),(0,y+.003,0)],r*1.22,gold,METALL,9,3,.4) for y in np.linspace(-l*.85,-l*.15,4)+u]; s.stein((0,-l-.018+u,0),(r*1.25,.022,r*1.25),gold,METALL)
    def fertig(s,n): W[n]=[np.concatenate([p[i] for p in s.p]) for i in range(6)]+[np.concatenate([p[6]+o for p,o in zip(s.p,np.cumsum([0]+[len(q[0]) for q in s.p[:-1]]))])[:,::-1]]
def schwert(name,st,kl2,gold,griff,glanz,l=.78,b=.028,form=0,par=None):
    m=M(); m.griff(.13,.0125,griff,gold)
    if form==0: m.klinge([(-b,.03),(-b*.92,l*.5),(-b*.85,l*.85),(0,l)],[(b,.03),(b*.92,l*.5),(b*.85,l*.85),(0,l)],[.007,.006,.001],st,kl2); m.klinge([(-.09,.045),(-.045,.02),(0,.012)],[(-.075,.012),(-.04,-.004),(0,-.012)],.012,gold); m.klinge([(.075,.012),(.04,-.004),(0,-.012)],[(.09,.045),(.045,.02),(0,.012)],.012,gold)
    if form==1:      # feather blade
        m.klinge([(-b*.8,.03),(-b*1.1,l*.4),(-b*.4,l*.8),(b*1.6,l*1.04)],[(b*.9,.03),(b*1.1,l*.4),(b*1.8,l*.8),(b*1.7,l*1.04)],[.007,.006,.001],st,kl2)
        for k,(y,s_) in enumerate(((.05,1.),(.09,.8),(.13,.6))): m.klinge([(-.012,y-.03),(-.055*s_,y+.01),(-.115*s_,y+.075*s_)],[(0,y+.01),(-.035*s_,y+.045),(-.115*s_,y+.076*s_)],[.008,.006,.001],kl2 if k%2 else gold)
        m.klinge([(.0,.0),(.05,.02),(.095,.065)],[(.0,.03),(.045,.045),(.096,.066)],[.010,.007,.001],gold)
    if form==2:      # moon sickle
        a=np.linspace(-.5,1.55,8); m.klinge([(np.sin(w)*.0+.16-np.cos(w)*.205,.36+np.sin(w)*.40) for w in a],[(.16-np.cos(w)*(.205-.055*np.sin((w+.5)/2.05*np.pi)**.8),.36+np.sin(w)*.40) for w in a],[.004,.008,.007,.001],st,kl2); m.stab([(0,0,0),(-.012,.06,0),(-.018,.16,0)],[.014,.012,.009],gold,METALL,8,8); m.stab([(np.cos(w)*.052-.012,.09+np.sin(w)*.052,0) for w in np.linspace(0,6.2,16)],.006,gold,METALL,7,30)
    if form==3:      # Starwind: two blades around a glowing core
        for sx in(1,-1): m.klinge([(sx*.010,.05),(sx*.012,l*.5),(sx*.008,l*.86),(sx*.002,l*1.02)][::1],[(sx*.034,.09),(sx*.040,l*.5),(sx*.030,l*.84),(sx*.003,l*1.03)],[.007,.006,.001],st,kl2); m.klinge([(sx*.010,.0),(sx*.06,.045),(sx*.13,.135)],[(sx*.012,.035),(sx*.055,.085),(sx*.131,.137)],[.012,.008,.001],gold); m.klinge([(sx*.010,-.01),(sx*.05,.005),(sx*.10,.045)],[(sx*.012,.012),(sx*.05,.030),(sx*.101,.047)],[.010,.006,.001],'#ffffff')
        m.klinge([(-.006,.06),(-.007,l*.5),(-.001,l*.93)],[(.006,.06),(.007,l*.5),(.001,l*.93)],[.004,.004,.001],glanz,None,GLUEH)
    m.stein((0,.012 if form!=2 else .09,0),(.014,.020,.016) if form!=2 else (.024,.032,.014),glanz); m.fertig(name)
def gross(name,st,kl2,gold,griff,glanz,form=0):
    m=M(); m.griff(.30,.0155,griff,gold); l=1.12
    if form==0: m.klinge([(-.070,.06),(-.066,.55),(-.066,.95),(-.010,l)],[(.070,.06),(.066,.55),(.066,.95),(.030,l)],[.016,.013,.002],st,kl2); m.klinge([(-.13,.03),(-.06,.075),(0,.085)],[(-.12,-.01),(-.06,.0),(0,-.005)],.022,gold); m.klinge([(.12,-.01),(.06,.0),(0,-.005)],[(.13,.03),(.06,.075),(0,.085)],.022,gold)
    if form==1:      # Ember Fang: jagged
        m.klinge([(-.05,.05),(-.085,.35),(-.06,.75),(.02,l*1.02)],[(.06,.05),(.075,.35),(.105,.75),(.03,l*1.03)],[.017,.014,.002],st,kl2)
        for i in range(5): y=.16+i*.17; m.klinge([(-.055,y-.05),(-.10,y-.01),(-.145,y+.07)],[(-.055,y+.05),(-.09,y+.045),(-.146,y+.072)],[.014,.010,.001],kl2)
        m.klinge([(-.010,.10),(.0,.5),(.026,.96)],[(.018,.10),(.026,.5),(.031,.96)],[.0195,.0165,.004],glanz,None,GLUEH); m.klinge([(-.11,-.02),(-.05,.03),(0,.04)],[(-.12,.10),(-.05,.075),(0,.07)],.020,gold); m.klinge([(.12,.10),(.05,.075),(0,.07)],[(.11,-.02),(.05,.03),(0,.04)],.020,gold)
    if form==2:      # Mountain Heart: block of stone with crystals
        m.klinge([(-.085,.08),(-.10,.45),(-.085,.88),(-.03,l)],[(.085,.08),(.10,.45),(.085,.88),(.05,l*.98)],[.030,.026,.008],st,kl2,LEDER); [m.stein((x,y,0),(.022,.075,.040),glanz) for x,y in((-.035,.30),(.032,.48),(-.020,.68),(.022,.86))]; m.klinge([(-.12,.02),(-.06,.05),(0,.055)],[(-.115,.09),(-.06,.10),(0,.10)],.034,gold); m.klinge([(.115,.09),(.06,.10),(0,.10)],[(.12,.02),(.06,.05),(0,.055)],.034,gold)
    if form==3:      # Sun Judge
        m.klinge([(-.055,.20),(-.078,.55),(-.055,.92),(0,l*1.08)],[(.055,.20),(.078,.55),(.055,.92),(0,l*1.08)],[.015,.013,.001],st,kl2); m.klinge([(-.016,.22),(-.018,.6),(-.001,1.02)],[(.016,.22),(.018,.6),(.001,1.02)],[.0185,.0155,.003],glanz,None,GLUEH); m.stab([(np.cos(w)*.095,.105+np.sin(w)*.095,0) for w in np.linspace(0,6.25,20)],.011,gold,METALL,8,40)
        for i in range(12): w=i*np.pi/6; q=.165 if i%3 else .215; e=np.array([np.cos(w),np.sin(w)]); s_=np.array([-e[1],e[0]])*.015; c=np.array([0,.105]); m.klinge([tuple(c+e*.10-s_),tuple(c+e*q)],[tuple(c+e*.10+s_),tuple(c+e*(q+.001))],[.008,.001],gold)
    m.stein((0,.035 if form!=3 else .105,0),(.026,.032,.030) if form!=3 else (.045,.045,.026),glanz); m.fertig(name)
def bogen(name,holz,gold,glanz,form=0):
    m=M(); g=(1.,1.08,1.16,1.24)[form]; L=lambda s:[(0,s*.05,0),(.030,s*.20*g,0),(.015,s*.38*g,0),(-.075,s*.56*g,0),(-.060+.05*form*.5,s*.68*g,0)]
    for s in(1,-1):
        m.stab(L(s),[.017,.014,.012,.009,.004],holz,METALL if form>1 else LEDER,8,26); m.stab([(0,s*.055,0),(.012,s*.09,0)],.021,gold,METALL,8,6)
        if form>0: [m.klinge([(.02,s*(y)),(.075+.02*form,s*(y+.05)),(.09+.03*form,s*(y+.13))],[(.018,s*(y+.06)),(.05+.02*form,s*(y+.09)),(.0905+.03*form,s*(y+.131))],[.007,.005,.001],gold if k%2==0 else glanz,None,METALL if k%2==0 else (GLUEH if form==3 else METALL)) for k,y in enumerate((.10,.20,.31)[:form])]
        m.stab([(-.062+.05*form*.5,s*.665*g,0),(-.09,0,0)],.0018,'#f4f4ff',STOFF,5,3,.3); m.stein((-.062+.05*form*.5,s*.70*g,0),(.011,.024,.011),glanz)
    m.stab([(0,-.06,0),(-.004,0,0),(0,.06,0)],[.017,.0155,.017],'#4a3630',LEDER,9,10); m.stein((.020,0,0),(.014,.026,.016),glanz); m.fertig(name)
def speer(name,schaft,gold,st,kl2,glanz,form=0):
    m=M(); m.stab([(0,-.78,0),(0,0,0),(0,.82,0)],.0118,schaft,LEDER if form<2 else METALL,9,20); [m.stab([(0,y-.012,0),(0,y+.012,0)],.0165,gold,METALL,9,4) for y in(-.62,-.18,.20,.72)]; m.klinge([(-.011,-.765),(-.020,-.82),(0,-.92)][::-1],[(.011,-.765),(.020,-.82),(0,-.92)][::-1],[.001,.013],gold); y=.82
    if form==0: m.klinge([(-.014,y),(-.040,y+.08),(-.022,y+.20),(0,y+.30)],[(.014,y),(.040,y+.08),(.022,y+.20),(0,y+.30)],[.012,.008,.001],st,kl2)
    if form==1:
        m.klinge([(-.012,y),(-.026,y+.12),(-.014,y+.28),(0,y+.42)],[(.012,y),(.026,y+.12),(.014,y+.28),(0,y+.42)],[.010,.007,.001],st,kl2)
        for s in(1,-1): [m.klinge([(s*.010,y+a),(s*.09,y+a+.05),(s*.17*q,y+a+.13)],[(s*.010,y+a+.05),(s*.08,y+a+.10),(s*.171*q,y+a+.132)],[.006,.004,.001],glanz,'#ffffff',METALL) for a,q in((-.01,1.),(.05,.72))]
    if form==2:
        Z=[(.0,.0),(.055,.10),(.020,.13),(.075,.25),(.030,.27),(.045,.44)]; m.klinge([(-.020,y),(-.035,y+.14),(-.008,y+.30),(.044,y+.44)],[(.020,y),(.060,y+.13),(.062,y+.29),(.046,y+.442)],[.014,.010,.001],st,kl2)
        for s in(1,-1): m.klinge([(s*.012,y+.02),(s*.075,y+.02),(s*.10,y+.10),(s*.06,y+.18)],[(s*.012,y-.03),(s*.10,y-.02),(s*.135,y+.10),(s*.062,y+.183)],[.010,.008,.006,.001],gold)
    if form==3:
        m.klinge([(-.020,y),(-.055,y+.14),(-.030,y+.32),(0,y+.52)],[(.020,y),(.055,y+.14),(.030,y+.32),(0,y+.52)],[.014,.010,.001],st,kl2); m.klinge([(-.008,y+.05),(-.012,y+.2),(0,y+.42)],[(.008,y+.05),(.012,y+.2),(.001,y+.42)],[.0165,.0125,.002],glanz,None,GLUEH)
        for s in(1,-1): m.klinge([(s*.010,y-.02),(s*.07,y+.02),(s*.11,y+.12),(s*.07,y+.22)],[(s*.010,y+.05),(s*.045,y+.07),(s*.075,y+.13),(s*.069,y+.221)],[.012,.009,.006,.001],gold); m.klinge([(s*.010,y-.10),(s*.06,y-.09),(s*.115,y-.03)],[(s*.010,y-.05),(s*.05,y-.05),(s*.116,y-.028)],[.010,.007,.001],gold)
    m.stein((0,y-.01,0),(.020,.030,.022),glanz); m.fertig(name)
schwert('reiseklinge','#c9d2dc','#eef3f7','#a98a5a','#6a4634','#8fd0e0'); schwert('falkenfeder','#d5e6ea','#7fd2c8','#e0b660','#3f5a68','#8ff0d8',form=1); schwert('mondsichel','#c8d4f6','#f4f6ff','#cfd6ee','#46508a','#a8c4ff',form=2); schwert('sternenwind','#eafcfb','#8feee0','#f2cd72','#2f5f74','#8ffcec',l=.86,form=3)
gross('eisenbrecher','#8f98a6','#c6ced8','#8a7452','#54392c','#d0b088'); gross('glutzahn','#4a3c44','#c8502c','#c98a3e','#3a2422','#ff8a3a',1); gross('bergherz','#8c8274','#b4aa98','#b08a4e','#4f4034','#ffd36a',2); gross('sonnenrichter','#fff6e2','#ffe09a','#f0bc4e','#6e2f2a','#ffc24a',3)
bogen('jagdbogen','#8a5c3a','#a8885a','#c8e0a0'); bogen('eibenlied','#7a4a34','#d8a850','#9fe08a',1); bogen('frostschwinge','#a8c8f0','#e6eefc','#9fe4ff',2); bogen('himmelstraene','#5a4698','#f0cc78','#e0b0ff',3)
speer('wachspeer','#7a5236','#a08358','#c2cad4','#eef2f6','#a8d0e0'); speer('libellenstich','#3f6a5c','#d6b060','#cdeee2','#8adcc4','#a6ffdc',1); speer('donnerkeil','#46386e','#e8bc58','#b89af0','#f0e4ff','#d49cff',2); speer('drachenzunge','#6a2a2c','#eec060','#ffd9a0','#ff7a3c','#ff9a48',3)
def kralle(name,gold,st,kl2,glanz,form=0):
    """claw armour for front paws: clasp over the paw, three claws forward (+Y), Z is up"""
    m=M(); B=lambda y,r:[(np.sin(w)*.062*r,y,np.cos(w)*.050*r-.004) for w in np.linspace(-1.9,1.9,9)]; m.stab(B(-.020,1.),[.010,.013,.013,.013,.010],gold,METALL,8,22); m.stab(B(.012,1.03),[.008,.011,.011,.011,.008],st,METALL,8,22); L=(1.,1.12,1.2,1.32)[form]
    for k in(-1,0,1):
        e=1-.10*abs(k); m.stab([(k*.028,.0,.052-.010*abs(k)),(k*.031,.062*L*e,.070-.010*abs(k)),(k*.034,.128*L*e,.050-.008*abs(k)),(k*.036,.178*L*e,.002)],[.0125,.0120,.0085,.0008],st if form<3 else kl2,METALL,8,16)
        if form>0: m.stab([(k*.029,.015,.066-.010*abs(k)),(k*.032,.070*L*e,.083-.010*abs(k)),(k*.034,.120*L*e,.064-.008*abs(k))],[.004,.0045,.001],glanz,GLUEH,6,10,0.)
    if form>1:
        for s in(1,-1): m.klinge([(s*.060,-.02),(s*.085,.03),(s*.098,.10)],[(s*.062,.02),(s*.080,.055),(s*.099,.102)],[.008,.006,.001],gold)
    m.stein((0,-.004,.062),(.015,.018,.012),glanz); m.fertig(name)
def dolch(name,st,kl2,gold,griff,glanz,form=0):
    m=M(); m.griff(.105,.0115,griff,gold); l=(.30,.34,.36,.40)[form]; m.klinge([(-.013,.018),(-.016,l*.5),(-.008,l*.85),(.012,l)],[(.017,.018),(.022,l*.45),(.026,l*.78),(.013,l*1.002)],[.0065,.0055,.001],st,kl2); m.klinge([(-.045,.024),(-.02,.012),(0,.010)],[(-.040,.006),(-.02,-.004),(0,-.008)],.010,gold); m.klinge([(.040,.006),(.02,-.004),(0,-.008)],[(.045,.024),(.02,.012),(0,.010)],.010,gold)
    if form>0: m.klinge([(-.003,.04),(-.004,l*.5),(.008,l*.84)],[(.006,.04),(.007,l*.5),(.011,l*.85)],[.0085,.0072,.002],glanz,None,GLUEH)
    if form>1: m.klinge([(-.014,.06),(-.040,.085),(-.034,.125)],[(-.014,.10),(-.028,.105),(-.033,.127)],[.006,.004,.001],gold); m.klinge([(-.015,.13),(-.036,.155),(-.030,.190)],[(-.015,.165),(-.024,.170),(-.029,.192)],[.006,.004,.001],gold)
    m.stein((0,.004,0),(.012,.016,.013),glanz); m.fertig(name)
kralle('reisekralle','#a98a5a','#c9d2dc','#eef3f7','#8fd0e0'); kralle('sturmkralle','#e0b660','#d5e6ea','#7fd2c8','#8ff0d8',1); kralle('glutkralle','#c98a3e','#5a4a52','#c8502c','#ff8a3a',2); kralle('sternkralle','#f2cd72','#eafcfb','#cfeaff','#b8f0ff',3)
dolch('schnitzmesser','#c9d2dc','#eef3f7','#a98a5a','#6a4634','#8fd0e0'); dolch('mondsplitter','#c8d4f6','#f4f6ff','#cfd6ee','#46508a','#a8c4ff',1); dolch('donnerzahn','#8a7ad0','#efe2ff','#e8bc58','#3a2a62','#d49cff',2); dolch('sternensplitter','#eafcfb','#bfe8ff','#f2cd72','#2f4f84','#a8e8ff',3)
K={n:[len(a[0]),len(a[6])] for n,a in W.items()}; h=json.dumps(K).encode(); f=open(OUT+'/waffen.bin','wb'); f.write(np.uint32(len(h)).tobytes()+h)
for a in W.values(): f.write(a[0].astype('<f4').tobytes()+a[1].astype('<f4').tobytes()+np.concatenate([a[2],np.ones((len(a[2]),1))],1).astype('<f4').tobytes()+a[3].astype('<f4').tobytes()+a[4].astype('<f4').tobytes()+a[5].astype('<f4').tobytes()+a[6].astype('<i4').tobytes())
print({k:v[1] for k,v in K.items()})
