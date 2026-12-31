"""Looks of the heroes and villagers"""
import numpy as np
from figur import *
from netz import *
def rock(F,y0,y1,r0,r1,a0,a1,falten=0,amp=.0,zipfel=0.,mz=0.,vorn=1.):
    """ring function for skirts/coat tails: angle a (degrees, 0 front, 90 right), radii (x,z) top/bottom"""
    g=F.g
    def f(u,v):
        a=np.radians(a0+(a1-a0)*u); rx=r0[0]+(r1[0]-r0[0])*v**.85; rz=r0[1]+(r1[1]-r0[1])*v**.85; w=amp*v**.7*np.cos(falten*(a1-a0)/360*2*np.pi*u) if falten else 0.; ab=np.abs(2*u-1); y=y0+(y1-y0)*v-zipfel*v*(1-ab)**1.; return np.stack([np.sin(a)*(rx+w),y,-np.cos(a)*(rz+w)*np.where(np.cos(a)>0,vorn,1.)+mz],-1)*g
    return f
def ketten_an(F,name,ring,us,n=4,par='hips',**k):
    r=[]
    for i,u in enumerate(us): V_=np.linspace(0,1,n); P=ring(np.full(n,u),V_); r.append((u,F.kette(f'{name}{i}_',par,P,**k)))
    return r
def pony(F,L,f,seed=0,d=None):
    """L: (az base, az tip, y tip above the chin, width)"""
    for i,(a,b,y,w) in enumerate(L):
        tip=F.S(b,(np.degrees(np.arcsin(np.clip((y-.136)/.0935,-.98,.98)))),.015); m1=F.S(a*.55+b*.10,64,.022); m2=F.S(a*.70+b*.22,40,.033); m3=F.S(a*.42+b*.55,17,.030); F.straehne([F.S(a*.5,82,.002),m1,m2,m3,tip],w,d=(d or .30)*w,farbe=f,seed=seed+i,voll=.50,n=15)
def lk(F,pts,b,f,**k):
    """part of the hair through points (angle, height in degrees, distance) on the head"""
    Q=np.array([F.S(*p) if len(p)==3 else np.array(p[:3])*F.kk+F.kinn for p in pts]); F.straehne(Q,b,farbe=f,**k)
def feder(F,o,ri,l,b,farbe,rand,bone,biege=.2,auf=(0,0,1)):
    """feather as an ornament"""
    o,ri=np.array(o,float),np.array(ri,float); ri/=np.linalg.norm(ri); sd=np.cross(ri,auf); sd/=np.linalg.norm(sd); n=np.cross(sd,ri)
    f=lambda u,v:o+ri*(l*v)[...,None]+sd*((u-.5)*b*np.sin(np.pi*np.clip(v*.93+.06,0,1))**.7)[...,None]+n*(biege*l*v**2-abs(b)*.25*(2*u-1)**2)[...,None]
    F.bahn(f,7,12,farbe,farbe,bw=lambda P,u,v:(np.tile([bone,0,0,0],(len(P),1)),np.tile([1.,0,0,0],(len(P),1))),borte=(rand,.0,.10),dicke=.003)
def stern(F,o,r,farbe,bone,mat=METALL,n=4,dick=.007,inn=.34,dreh=0.):
    """four-pointed star, facing -Z"""
    o=np.array(o,float); a=np.arange(2*n)*np.pi/n+dreh; q=np.stack([np.sin(a),np.cos(a),0*a],1)*np.where(np.arange(2*n)%2,inn,1.)[:,None]*r; P=np.concatenate([[[0,0,-dick]],q,[[0,0,dick*.4]]])+o; T=[]
    for i in range(2*n): j=(i+1)%(2*n); T+=[(0,1+i,1+j),(2*n+1,1+j,1+i)]
    T=np.array(T); P=P[T].reshape(-1,3); T=np.arange(len(P)).reshape(-1,3); fn=facenormals(P,T); 
    if (fn*(P[T].mean(1)-o)).sum()<0: T=T[:,::-1]; fn=-fn
    N=np.repeat(fn/np.linalg.norm(fn,axis=1,keepdims=True),3,0); F.add(P,T,N,hx(farbe),mat,(bone,0,0,0),(1,0,0,0),line=.5)
fix=lambda b:(lambda P,u,v:(np.tile([b,0,0,0],(len(P),1)),np.tile([1.,0,0,0],(len(P),1))))
def gurt(F,fn,yf,r,farbe,az=(-180,180),start=.17,c=(0.,0.),n=48,mat=METALL,**k):
    """cord around torso or leg on the surface fn; yf(angle in degrees)->height"""
    a=np.radians(np.linspace(*az,n)); d=np.stack([np.sin(a),0*a,-np.cos(a)],1); y=np.array([yf(np.degrees(w)) for w in a]); A=np.stack([c[0]+np.sin(a)*start,y,c[1]-np.cos(a)*start],1)*F.g; F.naht(fn,A,-d,r*F.g,farbe,mat,**k)
def armring(F,at,r,dick,farbe,mat=METALL,k=1.):
    for S in 'RL':
        a,b=F.J['uarm'+S],F.J['hand'+S]; d=(b-a)/np.linalg.norm(b-a); e1=np.array([0,0,1.]); e2=np.cross(d,e1); w=np.linspace(0,2*np.pi,25); F.rohr(a+(b-a)*at+(np.cos(w)[:,None]*e1*k+np.sin(w)[:,None]*e2)*r*F.g,dick*F.g,farbe,mat,F.gewicht,n=6,m=40)
def aermel(F,at0,at1,r0,r1,aussen,innen,borte,verlauf,nk=5,name='aermel',haengt=.035,**k):
    """wide sleeve from the elbow, the hem swings on chains"""
    for S in 'RL':
        a0,b0=F.J['uarm'+S],F.J['hand'+S]; L_=np.linalg.norm(b0-a0); d=(b0-a0)/L_; e1=np.array([0,0,1.]); e2=np.cross(e1,d)*(1 if S=='R' else -1)
        def ae(u,v): w=2*np.pi*u; t=at0+(at1-at0)*v; r=r0+(r1-r0)*v**1.6+.0045*np.cos(w*6)*v; q=.5+.5*np.sin(w); return a0+d*((t+haengt*v**2*q*2.2)*L_)[...,None]+((np.cos(w)*r)[...,None]*e1-(np.sin(w)*(r+haengt*v**1.6*q))[...,None]*e2)
        K=ketten_an(F,name+S,ae,np.linspace(0,1,nk),3,'larm'+S,steif=1.1,schwer=.35,luft=.45); F.bahn(ae,40,12,aussen,innen,K,borte=borte,verlauf=verlauf,um=True,falt=7.,**k)
def ueber(r,k,ab):
    """second layer of cloth with the same folds as r, always ab metres further out"""
    def f(u,v): P=r(u,v*k(u)); q=P*[1,0,1]; return P+q/np.linalg.norm(q,axis=-1,keepdims=True)*(ab*(.35+.65*v))[...,None]
    return f
def kaya():
    F=Fig(haut='#ffeadd'); WE,NA,TE,GO,DU,BR,HT='#fbf9f6','#34436f','#49c5bd','#e9bd6a','#2b3350','#7a5340','#bff0e4'
    off=lambda y:.030+.16*np.maximum(y-1.13,0)+.34*np.maximum(1.13-y,0); saum=lambda z:1.062-.020*ss(-.02,.05,z); oben=lambda z:.500+.045*ss(.03,-.05,z)
    J_=lambda B:smin(B['torso']-.0105,B['arm']-.0085,.022); S_=lambda B:smin(B['leg'],B['foot'],.02)-.0055
    def kl(F,p,B):
        q=B['q']; x,y,z=q[...,0],q[...,1],q[...,2]; at=B['at']; ax=B['ax']; vorn=z<0; T=B['torso']; b=B['body']; o={}
        o['haut']=sch(b,-np.maximum(zwischen(at,.50,.90),ax-.07),y-1.425)
        o['strumpf']=sch(smin(B['leg'],T,.035)-.0020,y-.95,-(y-.44)); o['hose']=sch(smin(B['leg'],T,.04)-.0065-.006*ss(.90,.80,y),zwischen(y,.812,.985))
        o['hemd']=sch(T-.0045,zwischen(y,.955,1.292)); vk=np.where(vorn,off(y)-x,-1.)
        o['jacke']=sch(J_(B),saum(z)-y,y-1.300-.05*ss(.045,.09,x),vk,at-.60); o['glove']=np.minimum(sch(B['hand']-.0012,.99-at),sch(B['arm']-.0030,zwischen(at,.70,1.02)))
        o['guert']=sch(T-.0125,np.abs(y-.985-.10*z)-.0135); st=S_(B); o['stiefel']=sch(st,y-oben(z)); o['stulp']=sch(B['leg']-.0100,zwischen(y-oben(z),-.036,.003))
        o['sohle']=sch(B['foot']-.0090,y-.016,-(y+.004)); o['absatz']=sch(cone(q,V(.076,.036,.040),V(.076,.0,.044),.021,.014),-(y+.004)); return o
    F.koerper(kl,{'haut':(F.haut,HAUT,.9),'strumpf':(DU,STOFF,1),'hose':(NA,STOFF,1),'hemd':(NA,STOFF,1),'jacke':(WE,STOFF,1),'glove':(DU,LEDER,1),'guert':(BR,LEDER,.8),'stiefel':(WE,LEDER,1),'stulp':(NA,STOFF,.8),'sohle':(BR,LEDER,1),'absatz':(BR,LEDER,1)},h=.0056,ziel=17000)
    F.kopfnetz()
    # cords along the edges
    jf=lambda p:J_(F.body(p)); gf=lambda p:F.body(p)['torso']-.0125; bf=lambda p:F.body(p)['leg']-.0100; sf=lambda p:S_(F.body(p)); w0=np.degrees(np.arctan2(off(1.066),.075))
    for sx in(1,-1): y=np.linspace(1.064,1.292,26); F.naht(jf,np.stack([sx*(off(y)+.001),y,0*y-.16],1),[0,0,1.],.0036,GO)
    gurt(F,jf,lambda a:saum(-np.cos(np.radians(a))*.07)+.002,.0036,GO,(w0,360-w0),.15)
    for dy in(-.0135,.0135): gurt(F,gf,lambda a,dy=dy:.985-.10*np.cos(np.radians(a))*.075+dy,.0026,GO)
    for sx in(1,-1):
        for dy,r in((-.036,.0024),(.002,.0032)): gurt(F,bf,lambda a,dy=dy:oben(-.008-np.cos(np.radians(a))*.045)+dy,r,GO,start=.064,c=(sx*.0722,-.006),n=30)
    # collar, brooch, buckle
    def kg(u,v): a=np.radians(24+312*u); r=.040+.019*v; return np.stack([np.sin(a)*r,1.286+.042*v+.010*v*np.cos(a),-np.cos(a)*r*1.02+.017+.004*v],-1)
    F.bahn(kg,36,7,WE,NA,bw=fix(3),borte=(GO,.16,.03,1),dicke=.004)
    stern(F,(0,1.262,-.066),.026,GO,2); F.form(lambda p:ell(p,V(0,1.262,-.074),(.0085,.0085,.007)),[(-.02,.02),(1.24,1.285),(-.09,-.055)],.0018,'#6ff7e6',GLUEH,2,ziel=260,line=.4)
    stern(F,(0,.978,-.078),.024,GO,0,n=4); F.form(lambda p:ell(p,V(0,.978,-.087),(.0095,.0095,.007)),[(-.02,.02),(.96,1.0),(-.10,-.068)],.0018,'#6ff7e6',GLUEH,0,ziel=260,line=.4)
    aermel(F,.535,.93,.0345,.080,WE,TE,(GO,.085,0,1),('#7fd9d3',.30,.98)); armring(F,.545,.0355,.0030,GO)
    # skirt: lower layer light with a gradient, upper layer with the same folds
    r=rock(F,.970,.795,(.092,.073),(.180,.162),-180,180,14,.0085); K=ketten_an(F,'rock',r,(0,.14,.27,.38,.5,.62,.73,.86,1),3,steif=1.5,schwer=.7,luft=.5); F.bahn(r,113,9,WE,NA,K,borte=(GO,.07,0,1),verlauf=('#6fd2cc',.25,.95),um=True,dicke=.003,falt=14.)
    F.bahn(ueber(r,lambda u:.50+.20*np.abs(np.cos(3.5*2*np.pi*u))**.8,.0075),113,10,NA,'#263256',K,borte=(GO,.09,0,1),um=True,dicke=.003,falt=14.,verlauf=('#4a63a6',.3,1.))
    for sd in(1,-1):
        def r(u,v,sd=sd):       # always lies outside the skirt, falls steeply below it
            a=np.radians(sd*(106+70*u)); y=.984-.50*v-.15*v*(1-np.abs(2*u-1)); q=np.clip((.984-y)/.185,0,1)**.85; w=np.clip((.80-y)/.4,0,1); f=.010*v**.7*np.cos(4*np.pi*u); return np.stack([np.sin(a)*(.104+.108*q+.020*w+f),y,-np.cos(a)*(.088+.108*q+.050*w+f)],-1)*F.g
        K=ketten_an(F,'schoss%d'%(sd>0),r,(.1,.55,.95),5,steif=.8,schwer=.8); F.bahn(r,30,30,WE,NA,K,borte=(GO,.026,.045,1),verlauf=('#3fb9b6',.25,1.),falt=5.)
    # scarf: laid collar, two narrow ends further out
    for q,(r0,y0,w) in enumerate(((.058,1.300,.0155),(.067,1.285,.0135))): a=np.linspace(0,2*np.pi,25); F.rohr(np.stack([np.sin(a)*r0,y0-.020*np.cos(a)+.005*np.sin(3*a),-np.cos(a)*r0*.94+.016],-1),w,TE if q==0 else '#38aaa8',STOFF,lambda P:(np.tile([2,3,0,0],(len(P),1)),np.tile([.75,.25,0,0],(len(P),1))),n=9,m=48)
    for k,(x,l) in enumerate(((.050,.44),(-.046,.36))):
        def sr(u,v,x=x,l=l): b=.026+.040*v; ab=np.abs(2*u-1); return np.stack([x+(u-.5)*b*1.5+x*1.2*v,1.292-l*v*(.90+.10*(1-ab))-.004*np.cos(9*u),.090+.17*v+.022*np.sin(v*5+u*2)*v+.005*np.cos(u*12)],-1)
        K=ketten_an(F,'schal%d_'%k,sr,(.5,),6,'chest',steif=.30,luft=.22,schwer=.25); ids=K[0][1]; F.bahn(sr,11,24,TE,'#2c8c98',borte=(GO,.04,.0,1),bw=lambda P,u,v,ids=ids:F.kettgew(P,ids,2),verlauf=('#c6f7ec',.45,1.),falt=2.)
    # ---- Hair: three large parts from the parting, each ends in two or three tips
    H=('#43bfba','#a4ecdd'); H2=('#38adae','#7fdccf'); F.kappe(H[0],vorn=40,seite=2,hinten=-66,off=.009,dunkel=.98)
    for i,(q,b) in enumerate([([(12,80,.010),(6,58,.034),(-1,32,.040),(-6,4,.033),(-2,-33,.016)],.046),([(11,80,.010),(-9,59,.038),(-21,33,.045),(-27,6,.036),(-18,-17,.018)],.066),([(9,80,.010),(-24,57,.038),(-40,30,.045),(-46,0,.036),(-35,-24,.018)],.066),([(7,80,.010),(-42,54,.036),(-60,24,.043),(-65,-10,.036),(-54,-40,.022)],.060),
        ([(16,80,.010),(27,58,.038),(32,33,.045),(32,7,.036),(21,-14,.018)],.068),([(18,80,.010),(45,56,.038),(55,27,.045),(57,-3,.036),(47,-27,.018)],.064),([(20,79,.010),(63,51,.036),(74,19,.042),(77,-14,.034),(66,-44,.022)],.056)]): F.haarteil(q,b,H,seed=i+1,d=b*.20,voll=.40,start=.42,n=18)
    for i,(q,b) in enumerate([([(14,80,.004),(16,54,.022),(17,28,.026),(15,2,.020),(11,-8,.012)],.050),([(8,80,.004),(-14,54,.022),(-13,26,.026),(-13,0,.020),(-9,-20,.012)],.046),([(8,80,.004),(-34,52,.022),(-32,22,.026),(-36,-6,.020),(-28,-26,.012)],.046),([(18,80,.004),(40,52,.022),(45,24,.026),(45,-6,.020),(37,-25,.012)],.046)]): F.haarteil(q,b,H2,seed=20+i,d=b*.15,voll=.40,start=.45,n=15)
    for sd in(1,-1):        # long strands in front of the ears
        X_=lambda x,y,z:(sd*x,y,z,0); F.haarteil([(sd*30,80,.010),(sd*74,50,.036),(sd*84,12,.034),X_(.091,.050,-.028),X_(.080,-.020,-.040),X_(.089,-.080,-.046),X_(.079,-.135,-.050)],.048,H,seed=40+sd,d=.012,voll=.45,n=24); F.haarteil([(sd*44,78,.008),(sd*92,46,.030),(sd*97,8,.026),X_(.092,.048,.000),X_(.084,-.012,-.008),X_(.096,-.058,-.012)],.044,H2,seed=44+sd,d=.010,voll=.40,n=20)
        F.haarteil([(sd*34,80,.008),(sd*66,50,.034),(sd*78,14,.034),X_(.088,.056,-.050),X_(.071,.010,-.066),X_(.077,-.024,-.072)],.024,H,seed=48+sd,d=.007,voll=.35,n=18)
    base=F.S(-150.,48.,.026)
    for i,az in enumerate(np.linspace(98,262,8)): F.haarteil([F.S(az,-62+34*abs(az-180)/85,.008),F.S(az+(210-az)*.12,-16,.022),F.S(az+(210-az)*.40,16,.028),F.S(az+(210-az)*.74,38,.028),base],.070,(H2[0],H[0]),d=.012,seed=70+i,voll=.88,start=.36,n=15)
    for i,(az,e0) in enumerate(((-96,40),(-122,64),(-60,72),(62,68),(98,46),(128,64),(162,76),(20,84))): z_=(-150-az) if az<0 else (210-az); F.haarteil([F.S(az,e0,.012),F.S(az+z_*.35,62,.030),F.S(az+z_*.75,58,.032),base],.072,(H[0],H[0]),d=.012,seed=90+i,voll=.85,start=.5,n=13)
    F.haarteil([(4,84,.012),(16,86,.040),(44,74,.052),(62,62,.036)],.013,H,seed=61,d=.004,voll=.3)
    c=np.array([base,base+[-.050,.046,.050],base+[-.108,.004,.092],base+[-.136,-.120,.118],base+[-.128,-.270,.122],base+[-.098,-.440,.112],base+[-.112,-.560,.104]]); ids=F.kette('zopf','head',c,steif=.32,luft=.28,schwer=.42,rad=.03); rn=np.random.default_rng(5)
    for i in range(16):
        w=i*2.4; r=.014+.048*np.sqrt(i/16); of=np.stack([np.array([np.cos(w)*r,np.sin(w)*r*.55,np.sin(w)*r])*k for k in(.30,1.0,1.35,1.35,1.15,.95,.7)]); l=1-.45*rn.random()*(i>3); Q=spline(c+of,44)[[int(k*(int(44*l)-1)) for k in np.linspace(0,1,8)]]; Q[-1]+=np.array([np.cos(w),.2,np.sin(w)])*(.030+.035*rn.random()); Q[-2]-=np.array([np.cos(w),0,np.sin(w)])*.010
        F.haarteil(Q,.064+.026*rn.random(),(H2 if i%3==0 else H),d=.015,knochen=ids,n=22,seed=120+i,voll=.36,mitte=spline(c,22),start=.35)
    # feather ornament at the base of the ponytail
    hb=base+[-.004,.004,.004]; F.form(lambda p:np.sqrt(((p-hb)**2).sum(-1))-.017,[(hb[i]-.025,hb[i]+.025) for i in range(3)],.004,GO,METALL,4,ziel=240)
    for i,(rx,ry,rz,l) in enumerate(((-1,.55,-.35,.105),(-1,.12,-.42,.120),(-.9,-.30,-.40,.100))): feder(F,hb+[-.010,0,-.004],(rx,ry,rz),l,.040,WE if i%2==0 else HT,GO,4,.10,(0,0,-1))
    for k,sx in enumerate((1,-1)):
        en=lambda u,v,sx=sx:hb+np.stack([-.030+sx*(.012+.045*v)-.05*v+(u-.5)*.032*(.5+v),.02*v-.29*v**1.3,.034+.085*v+.010*np.sin(v*6)],-1); K=ketten_an(F,'band%d'%k,en,(.5,),4,'head',steif=.35,schwer=.45); F.bahn(en,5,11,WE,NA,bw=lambda P,u,v,ids=K[0][1]:F.kettgew(P,ids,4),borte=(GO,.08,0,1),dicke=.003)
    for sd in(1,-1): e=np.array([sd*.088,.052,.010])*F.kk+F.kinn; F.form(lambda p:np.sqrt(((p-e)**2*[1,.25,1]).sum(-1))-.0045,[(e[i]-.014,e[i]+.014) for i in range(3)],.0022,'#6ff7e6',GLUEH,4,ziel=120,line=.4)
    return F
ALLE={'kaya':kaya}
