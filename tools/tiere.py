"""The four animal heroes with three coats each -> assets/gen/fig_<name>.bin: tools/py.sh tiere.py [name ...]
Fenja the storm fox, Borok the ember bear and Nival the snow leopard walk on four paws (bones as in gegner.vb), Kiro the red panda stands upright (bones as the heroes) and holds a knife."""
import sys,time,numpy as np
from figur import *
from gegner import Tier,misch,vb,VE
from helden import stern
from netz import *
F3=lambda *c:np.array([hx(x) for x in c])
def ueberg(m,a,b): return a*(1-m[:,None])+b*m[:,None]
class Pelz(Tier):
    feld=None; ohne=None
    def gewicht(F,P):
        if not F.ohne: return Tier.gewicht(F,P)
        s_=F.seg; F.seg=[(n,a+[0,1e4,0],b_+[0,1e4,0]) if n==F.ohne else (n,a,b_) for n,a,b_ in s_]; r=Tier.gewicht(F,P); F.seg=s_; return r
    def drauf(F,P,n):
        """slide points (head units) along -n onto the surface of the fur"""
        P=np.atleast_2d(np.asarray(P,float)); n=np.asarray(n,float); a=np.full(len(P),.16); f=lambda q:F.feld(np.stack([np.abs(q[:,0]),q[:,1],q[:,2]],1).astype(np.float32))
        for _ in range(60): d=f(P+n*a[:,None]); a=np.where(a>-.20,a-np.clip(d*.8,-.02,.03),a)
        return P+n*np.clip(a,-.2,.16)[:,None]
    def form_(F,dh=0.,hs=1.,naht=.55,kj=None):
        """proportions: legs shorter by dh, head larger by hs (all together, with bones and ornaments)"""
        g=F.g; h0=F.J['head']/g; s=(naht-dh)/naht
        def w(P):
            q=np.array(P,float)/g; u=ss(-.40,-.62,q[:,2])*ss(.86,1.02,q[:,1]); c=h0+[0,-.05,.06]; q=c+(q-c)*(1+(hs-1)*u)[:,None]; y=q[:,1]; q[:,1]=np.where(y<naht,y*s,y-dh); return q*g
        F.parts=[(w(p[0]),)+tuple(p[1:]) for p in F.parts]; F.bones=[(a,b,w(np.array([c]))[0]) for a,b,c in F.bones]; F.J={k:w(np.array([v]))[0] for k,v in F.J.items()}; F.kinn=w(np.array([F.kinn]))[0]
    def wedel(F,name,par,Q,R,farbe,n=44,m=18,steif=.75,luft=.35,schwer=.10,buschig=.16,zipfel=9,lf=1.,seed=0,glied=6):
        """thick tail: round tube with tips of fur, hangs on a springy chain. farbe(t,w)->colour"""
        Q=np.array(Q,float)*F.g; C=spline(Q,n); t=np.linspace(0,1,n); K=F.kette(name,par,np.stack([np.interp(np.linspace(0,1,glied),t,C[:,i]) for i in range(3)],1),steif=steif,luft=luft,schwer=schwer,rad=.03)
        tg=np.gradient(C,axis=0); tg/=np.linalg.norm(tg,axis=1,keepdims=True); a=np.cross(tg,[1.,.02,.03]); a/=np.linalg.norm(a,axis=1,keepdims=True)+1e-9; b=np.cross(tg,a); w=np.linspace(0,2*np.pi,m,endpoint=False); r=np.interp(t,np.linspace(0,1,len(R)),R)*F.g; r[-1]=.002
        sp_=1+buschig*np.abs(np.sin(w*m/6+0*t[:,None]))**2*np.sin(np.pi*t)[:,None]*.6; N=a[:,None]*np.cos(w)[None,:,None]+b[:,None]*np.sin(w)[None,:,None]; P=(C[:,None]+N*(r[:,None]*sp_)[...,None]).reshape(-1,3); T=grid(n,m,True); N=N.reshape(-1,3)
        if (facenormals(P,T)*N[T[:,0]]).sum()<0: T=T[:,::-1]
        N=vnormals(P,T); tt=np.repeat(t,m); bi,bw=F.kettgew(P,K,F.b(par)); F.add(P,T,N,farbe(tt,np.tile(w,n)),STOFF,bi,bw,line=1.); u=np.random.default_rng(seed)
        for i in range(zipfel*3):        # tips in the fur, denser towards the end
            q=(.22+.76*(i/(zipfel*3-1))); j=int(q*(n-1)); an=i*2.399; ri=np.cos(an)*a[j]+np.sin(an)*b[j]; k=min(int(q*(glied-1)),glied-2); f=farbe(np.array([q,min(1,q+.12)]),np.array([an,an])); l=lf*(.10+.55*np.interp(q,np.linspace(0,1,len(R)),R))*u.uniform(.8,1.2)
            F.zacke(C[j]/F.g+ri*r[j]/F.g*.72,tg[j]*1.5+ri*.55,l,l*.40,l*.16,hexn(f[0]),hexn(f[1]),K[k],STOFF,-.10,auf=ri,n=6)
        return K
    def blick(F,x,y,z,r,iris,bone='head',schlitz=False,schraeg=.22,dreh=.55,lid='#241a26',vorn=-1):
        """large anime eye placed on the head: lid edge, iris with a bright base, pupil, two highlights"""
        for s in(1,-1):
            n=np.array([s*np.sin(dreh),.10,vorn*np.cos(dreh)]); n/=np.linalg.norm(n); up=np.array([0,1.,0]); up=up-n*(up@n); up/=np.linalg.norm(up); re=np.cross(up,n); o=np.array([s*x,y,z])
            c,q=np.cos(s*schraeg),np.sin(s*schraeg); re,up=re*c+up*q*(1 if 1 else 0),up*c-re*q
            kante=lambda a_:r*(.60-s*.34*a_/r)        # upper lid: high outside, low inside
            def sch(rx,ry,h,f1,f2,dx=0,dy=0,mat=LEDER,k=22,spitz=0.):
                w=np.linspace(0,2*np.pi,k,endpoint=False); X=np.cos(w)*rx*(1+spitz*np.sin(w)); Y=np.sin(w)*ry; P=[o+n*h+re*dx+up*dy]; C=[(hx(f1)+hx(f2))/2]
                for a_,b_ in zip(X,Y): b_=min(b_+dy,kante(a_+dx)-max(0,1.30*r-rx)*.10)-dy; P.append(o+re*(a_+dx)+up*(b_+dy)); C.append(hx(f1)*(.5+.5*b_/ry)+hx(f2)*(.5-.5*b_/ry))
                P=np.array(P); Q_=F.drauf(P,n); Q_[0]+=n*.0; P=(Q_+n*(h+.0035))*F.g; T=np.array([(0,1+i,1+(i+1)%k) for i in range(k)]); T=T if (facenormals(P,T)@n).sum()>0 else T[:,::-1]; bi,bw=((F.b(bone),0,0,0),(1,0,0,0)); F.add(P,T,np.tile(n,(len(P),1)),np.array(C),mat,bi,bw,line=0.)
            sch(r*1.24,r*1.10,.0,lid,lid,mat=STOFF); sch(r*1.12,r*.98,.0016,'#ffffff','#f4eef6',mat=STOFF,dy=-.02*r); sch(r*.92,r*.98,.0030,iris[0],iris[1],dy=-.02*r,mat=STOFF); sch(r*(.20 if schlitz else .40),r*(.72 if schlitz else .50),.0044,'#1a1020','#1a1020',dy=.03*r,mat=STOFF)
            sch(r*.46,r*.24,.0050,iris[2],iris[2],dy=-.58*r,mat=STOFF); sch(r*.26,r*.30,.0060,'#ffffff','#ffffff',dx=s*.26*r,dy=.14*r,mat=GLUEH,k=12); sch(r*.12,r*.13,.0060,'#ffffff','#ffffff',dx=-s*.30*r,dy=-.34*r,mat=GLUEH,k=10)
            # arc of lashes
            X_=np.linspace(-1.42*r,1.42*r,16); L=(F.drauf([o+re*a_+up*min(kante(a_)+.05*r,1.12*r*np.sqrt(max(0,1-(a_/(1.42*r))**2))+.10*r) for a_ in X_],n)+n*.006)*F.g; F.rohr(L,np.array([.0015,.0062,.0085,.0062,.0015])*F.g*r/.033,lid,STOFF,F.b(bone),6,20,line=0.)
    def ohr(F,o,ri,l,b,aussen,innen,spitze=None,auf=(0,0,-1),d=.045,bone='head'):
        for s in(1,-1):
            q=lambda v:np.array([v[0]*s,v[1],v[2]]); F.zacke(q(o),q(ri),l,b,d,aussen,spitze or aussen,bone,STOFF,.08,auf=q(auf),n=10); O=q(o)+np.array(q(ri))/np.linalg.norm(ri)*l*.10+np.array(q(auf))/np.linalg.norm(auf)*d*.42; F.zacke(O,q(ri),l*.76,b*.62,d*.35,innen,innen,bone,STOFF,.10,auf=q(auf),n=10,line=0.)
    def nase(F,z,y,r=.020,f='#2a1c24'): z=F.drauf([[0,y,z]],[0,0,-1])[0,2]+r*.25; F.kugel((0,y,z),(r*1.25,r*.85,r*.8),f,'head',LEDER,ziel=160)
    def krallen(F,x,y,z,bone,f='#f4ecdf',l=.045):
        for s in(1,-1):
            for k in(-1,0,1): F.zacke((s*(x+k*.024),y+.012,z+.026+.010*abs(k)),(s*k*.10,-.62,-1),l,.013,.013,f,'#ffffff',bone+('R' if s>0 else 'L'),LEDER,-.25,auf=(0,1,0),blatt=False,n=5,line=.4)
    def halstuch(F,y,z,r,f1,f2,gold='#f2cd72',bone='neck',neig=.35):
        w=np.linspace(0,2*np.pi,28); Q=np.stack([np.sin(w)*r,y+np.cos(w)*r*neig,z-np.cos(w)*r*.92],1)*F.g; F.rohr(Q,.030*F.g,f1,STOFF,F.b(bone),10,56); v=np.array([0,y+r*neig,z-r*.92])
        for s in(-1,0,1): F.zacke(v+np.array([s*.03,-.01,-.02]),(s*.42,-1,-.12),.21 if s else .25,.12,.018,f1,f2,bone,STOFF,.10,auf=(0,0,-1),n=8)
        stern(F,(v+np.array([0,.005,-.036]))*F.g,.045*F.g,gold,F.b(bone),METALL,4,dick=.016*F.g)
def hexn(c): c=np.clip(np.asarray(c)*255,0,255).astype(int); return '#%02x%02x%02x'%tuple(c)
def koerper4(q,B,b=1.,bein=1.,schn=1.,kopf=1.,hals_=1.,pfote=1.,schulter=1.,tief=0.):
    """four-legged body as a distance field: rounder head and stronger paws than the enemies"""
    J={n:np.array(v[1],np.float32) for n,v in B.items()}; hk=J['head']; t=smin(ell(q,V(0,.80-tief,-.18),(.170*b,.215*b,.28)),ell(q,V(0,.83-tief*.6,.16),(.132*b,.150*b,.30)),.09); t=smin(t,ell(q,V(0,.82,.42),(.142*b,.170*b,.19)),.09); t=smin(t,ell(q,V(.075*b,.88,-.25),(.075*b*schulter,.13*schulter,.12)),.07); t=smin(t,cone(q,V(0,.90,-.30),hk+V(0,-.03,.06),.130*b*hals_,.088*kopf*hals_),.09)
    h=smin(ell(q,hk+V(0,.030,-.035),(.128*kopf,.112*kopf,.122*kopf)),ell(q,hk+V(.055*kopf,-.012,-.065),(.062*kopf,.055*kopf,.070*kopf)),.04); h=smin(h,cone(q,hk+V(0,-.005,-.11*kopf),hk+V(0,-.030*kopf,-.11*kopf-.13*schn),.058*kopf,.036*kopf),.045); h=smin(h,ell(q,hk+V(0,-.052*kopf,-.12*kopf-.05*schn),(.038*kopf,.024*kopf,.070*schn)),.02); t=smin(t,h,.05)
    v=smin(cone(q,J['vuR'],J['vlR'],.080*bein,.054*bein),cone(q,J['vlR'],J['vfR'],.052*bein,.042*bein),.035); pf=J['vfR']+V(0,-.066,-.040); v=smin(v,ell(q,pf,(.058*bein*pfote,.044*pfote,.076*bein*pfote)),.03)
    for k in(-1,0,1): v=smin(v,ell(q,pf+V(k*.027*bein*pfote,-.006,-.055*bein*pfote+.010*abs(k)),(.0175*bein*pfote,.026*pfote,.030*bein*pfote)),.006)
    h2=smin(cone(q,J['huR']+V(0,.01,0),J['hlR'],.105*bein,.058*bein),cone(q,J['hlR'],J['hfR'],.054*bein,.036*bein),.035); a=V(J['hfR'][0],.06,.47); h2=smin(h2,cone(q,J['hfR'],a,.038*bein,.040*bein),.02); pf=V(J['hfR'][0],.042,.415); h2=smin(h2,ell(q,pf,(.056*bein*pfote,.044*pfote,.082*bein*pfote)),.03)
    for k in(-1,0,1): h2=smin(h2,ell(q,pf+V(k*.026*bein*pfote,-.005,-.060*bein*pfote+.010*abs(k)),(.0170*bein*pfote,.025*pfote,.030*bein*pfote)),.006)
    return np.maximum(smin(smin(t,v,.05),h2,.05),-q[...,1])
KAST=[(-.42,.42),(-.02,1.42),(-1.06,.72)]
def maul(q,B,schn=1.,kopf=1.,**k):
    """space of the lower jaw: below the lip line and in front of the corner of the mouth (negative = jaw)"""
    hk=B['head'][1]; zc=hk[2]-.100*kopf; return np.maximum(np.maximum(q[...,1]-(hk[1]-.040*kopf-.06*(zc-q[...,2])),q[...,2]-zc),.80-q[...,1])
def fell4(F,B,farbe,ziel=30000,h=.0140,rachen='#8a2f42',zahn=.030,**k):
    """fur with a real mouth: the lower jaw is a separate piece on the bone jaw, with throat, tongue and fangs inside"""
    k2={a:k[a] for a in('schn','kopf') if a in k}; f=lambda q:koerper4(q,B,**k); F.feld=f; hk=np.array(B['head'][1]); ko=k.get('kopf',1.); sc=k.get('schn',1.); zc=hk[2]-.100*ko; vorn_=hk[2]-.11*ko-.13*sc; ym=lambda z:hk[1]-.040*ko-.06*(zc-z)
    def fa(p):
        C=farbe(p); q=np.stack([np.abs(p[:,0]),p[:,1],p[:,2]],1).astype(np.float32); return ueberg(1.*((f(q)<-.0075)&(np.abs(maul(q,B,**k2))<.012)),C,hx(rachen))
    F.ohne='jaw'; F.haut_(lambda q:np.maximum(f(q),-maul(q,B,**k2)),KAST,h,fa,STOFF,ziel); F.ohne=None
    F.haut_(lambda q:np.maximum(f(q),maul(q,B,**k2)),[(-.12,.12),(hk[1]-.16,hk[1]+.02),(hk[2]-.42,hk[2]-.05)],.0058,fa,STOFF,3600,'jaw')
    z0=zc-.012; L=(z0-vorn_); F.haut_(lambda q:ell(q,V(0,ym(z0-L*.5)+.002,z0-L*.48),(.022*ko,.009,L*.50)),[(-.06,.06),(hk[1]-.12,hk[1]+.03),(hk[2]-.40,hk[2]-.04)],.0050,'#f08a9a',STOFF,500,'jaw',0.)
    for s in(1,-1):
        for (z,l,o,b,x) in((vorn_+.006,zahn,-1,'head',.021),(vorn_+.022,zahn*.8,1,'jaw',.024),(vorn_+.034,zahn*.5,-1,'head',.028),(vorn_+.050,zahn*.45,-1,'head',.032)): F.zacke((s*x*ko,ym(z)-o*.004,z),(0,o,-.05),l,.0125,.0125,'#fff8ec','#ffffff',b,LEDER,.12,auf=(0,0,1),blatt=False,n=5,line=.3)
def kragen4(F,L,seed=0):
    """fur collar: rows of tips around neck and chest. L=[(centre,radius,length,count,backward direction,c1,c2,bone)]"""
    u=np.random.default_rng(seed)
    for (o,r,l,n,hin,c1,c2,b) in L:
        for i in range(n):
            a=2*np.pi*(i+.5*(len(c1)%2))/n; d=np.array([np.sin(a),np.cos(a),0]); e=np.array(o)+d*np.array([r,r,0])+np.array([0,0,.10*np.cos(a)*r*3]); F.zacke(e,d*.55+np.array([0,-.30,hin]),l*u.uniform(.85,1.15),l*.42,l*.12,c1,c2,b,STOFF,-.12,auf=d,n=7)
# ---------------------------------------------------------------- Fenja, the storm fox
FUCHS={'fenja':dict(ob='#fff6ea',mi='#ffe3c4',un='#ffffff',bein='#3f7f86',ohr='#2f6f78',sp='#54d8bd',spz='#c9fff0',ma='#4fe0c4',tu=('#2f8f8a','#1f6370'),ir=('#0f6f78','#38d0b4','#c8ffd8')),
 'fenja_rot':dict(ob='#e0702c',mi='#ee8a3e',un='#fff3e2',bein='#4a2a2c',ohr='#4a2a2c',sp='#fff3e2',spz='#ffffff',ma='#ffd070',tu=('#3a5a9a','#24386e'),ir=('#8a4a10','#f0a830','#fff0a0')),
 'fenja_nacht':dict(ob='#33346a',mi='#45489a',un='#8f96dc',bein='#1e1d40',ohr='#1e1d40',sp='#b48cff',spz='#ffe6ff',ma='#d8b4ff',tu=('#c8a24a','#8e6a2a'),ir=('#5a2aa0','#c078ff','#ffd8ff'),stern=1)}
def fuchs(c):
    B=vb(.90,.03); F=Pelz(.98,B,VE); K=dict(b=.98,bein=.92,schn=1.16,kopf=1.0,hals_=1.02,pfote=1.10)
    def fa(p):
        x,y,z=np.abs(p[:,0]),p[:,1],p[:,2]; o,m,u,b=F3(c['ob'],c['mi'],c['un'],c['bein']); C=ueberg(ss(.70,.92,y),m,o); bauch=ss(.76,.70,y)*(z>-.42)*(x<.12); C=ueberg(np.clip(bauch,0,1),C,u)
        C=ueberg((ss(.36,.33,y+.03*np.sin(z*55)))*1.,C,b); kopf=z<-.52; C=ueberg(kopf*ss(1.128,1.118,y-.30*np.maximum(-.70-z,0)+.0*x)*ss(.0,.02,x+.10-(.0)),C,u); C=ueberg(kopf*(z>-.80)*ss(.052,.060,x)*ss(1.150,1.140,y)*1.,C,u)
        if c.get('stern'): d=np.sin(p[:,0]*91+3)*np.sin(p[:,1]*83)*np.sin(p[:,2]*77+1); C=ueberg(ss(.80,.86,d)*(y>.6),C,hx('#fff6d8'))
        return np.clip(C,0,1)
    fell4(F,B,fa,**K); hy=1.17
    F.ohr((.066,hy+.075,-.575),(.36,1,.10),.27,.150,c['ohr'],'#ffd9d4' if not c.get('stern') else '#7a70c8',c['sp']); F.blick(.066,hy+.030,-.752,.034,c['ir'],schlitz=False,schraeg=.26,dreh=.52); F.nase(-.848,hy-.012,.016); F.krallen(.135,.030,-.375,'vf',l=.030)
    kragen4(F,[((0,.99,-.40),.115,.21,18,.95,c['ob'],c['mi'],'neck'),((0,.93,-.33),.140,.23,18,1.0,c['mi'],c['ob'],'chest')],1)
    for i in range(16): w=(i%8-3.5)*.26; k=i//8; F.zacke((np.sin(w)*.10,.90-.09*k,-.43-.02*k+.08*abs(np.sin(w))),(np.sin(w)*.5,-1,-.55),.20,.085,.03,c['un'],c['un'],'chest',STOFF,.10,auf=(np.sin(w),0,-1))
    for s in(1,-1):
        for k in range(3): F.zacke((s*.100,hy-.012-.024*k,-.63+.01*k),(s*.75,-.05-.16*k,.85),.13-.02*k,.055,.02,c['un'],c['ob'],'head',STOFF,-.10,auf=(s,0,0))
        F.zacke((s*.020,hy+.120,-.70),(s*.10,1,1.1),.10,.028,.014,c['ma'],c['spz'],'head',GLUEH,0,auf=(0,1,-1),line=0)       # storm marks on forehead and shoulders
        for k in range(3): F.zacke((s*(.128+.004*k),.92-.055*k,-.30+.075*k),(s*.10,.30,1),.17-.03*k,.030,.012,c['ma'],c['spz'],'chest',GLUEH,.25,auf=(s,0,0),line=0)
        for k in range(2): F.zacke((s*.118,.80-.05*k,.36+.05*k),(s*.10,.25,1),.13,.026,.012,c['ma'],c['spz'],'hips',GLUEH,.25,auf=(s,0,0),line=0)
    F.halstuch(.985,-.385,.150,c['tu'][0],c['tu'][1])
    o,m,sp_,spz=F3(c['ob'],c['mi'],c['sp'],c['spz'])
    def fs(t,w): z=ss(.60,.64,t+.035*np.sin(w*3)); C=ueberg(z,ueberg(ss(0,.4,t),m,o),sp_); return ueberg(ss(.88,.93,t+.03*np.sin(w*4)),C,spz)
    for i,(x,y,h_) in enumerate(((0,1.0,0),(1,.86,-.10),(-1,.86,-.10))): F.wedel('schw%s'%'ABC'[i],'hips',[(0,.885,.56),(x*.10,.95+.04*(x==0),.72),(x*.26,1.08+.14*(x==0),.90),(x*.40,1.18+.24*(x==0),1.08),(x*.46,1.20+.36*(x==0),1.28)],[.035,.080,.122,.134,.110,.060,.004],fs,seed=i,steif=.85,schwer=.05)
    F.form_(.20,1.36); return F
# ---------------------------------------------------------------- Borok, the ember bear
BAER={'borok':dict(ob='#4a2c2a',mi='#6a3a30',un='#8a5040',sn='#c89070',ma='#c8300a',mb='#ff9a24',pl='#5a4a50',pd='#2e242a',go='#e8a63c',ir=('#8a2a08','#ff8a20','#ffe890')),
 'borok_eis':dict(ob='#f4f7ff',mi='#dfe8fa',un='#ffffff',sn='#ffffff',ma='#c83a14',mb='#ffa040',pl='#7f9cc8',pd='#4c6494',go='#e6eefc',ir=('#1c4f86','#48a4dc','#d2f6ff')),
 'borok_bambus':dict(ob='#fbf7f2',mi='#fbf7f2',un='#ffffff',sn='#ffffff',ma='#2f9a3a',mb='#a8e858',pl='#4f7a46',pd='#2c4a2e',go='#d8b45a',ir=('#4a2c18','#8a5a2a','#e6b468'),panda=1)}
def baer(c):
    B=vb(1.28,-.06); F=Pelz(1.22,B,{k:np.array(v)*[1.28 if k in('vfR','hfR') else 1,1,1] for k,v in VE.items()}); F.weich=.035
    def fa(p):
        x,y,z=np.abs(p[:,0]),p[:,1],p[:,2]; o,m,u,sn=F3(c['ob'],c['mi'],c['un'],c['sn']); C=ueberg(ss(.62,.95,y),m,o); C=ueberg(ss(.66,.60,y)*(z>-.35)*(z<.5)*(x<.13),C,u); C=ueberg(1.*((x/.075)**2+((y-1.045)/.052)**2+((z+.84)/.12)**2<1),C,sn)
        if c.get('panda'): s_=hx('#25232c'); C=ueberg(1.*((y<.60+.03*np.sin(z*30))&(x>.05)|(z<-.02)&(z>-.46)&(y<1.02)&(y>.3)),C,s_); C=ueberg(1.*((z<-.60)&(((x-.078)/.045)**2+((y-1.095+.5*(x-.078))/.050)**2<1)),C,s_)
        return np.clip(C,0,1)
    fell4(F,B,fa,b=1.52,bein=1.62,schn=.90,kopf=1.22,hals_=1.36,pfote=1.10,schulter=1.55,tief=.02); hy=1.08; dk='#25232c' if c.get('panda') else c['ob']
    for s in(1,-1): F.haut_(lambda q,s=s:np.maximum(ell(q,V(s*.112,hy+.135,-.560),(.056,.058,.030)),-ell(q,V(s*.112,hy+.140,-.592),(.034,.036,.022))),[(-.2,.2),(hy+.05,hy+.22),(-.63,-.50)],.0075,dk,STOFF,700,'head',1.,sym=False); F.kugel((s*.112,hy+.138,-.572),(.032,.034,.014),c['sn'],'head',STOFF,0.,150)
    F.blick(.076,hy+.030,-.752,.030,c['ir'],schraeg=.20,dreh=.46); F.nase(-.856,hy-.012,.026); F.krallen(.192,.034,-.395,'vf',l=.065,f='#e8dcc8')
    kragen4(F,[((0,.95,-.42),.165,.20,18,.9,c['ob'],c['mi'],'neck'),((0,.90,-.32),.225,.22,22,1.0,c['mi'],c['ob'],'chest')],2)
    # ember mane over neck and back, stone plates on the shoulders, glowing cracks
    u_=np.random.default_rng(8)
    for i in range(60):
        z=-.46+.0165*i; x=u_.uniform(-.10,.10); o_=F.drauf([[x,.90,z]],[0,1.,0])[0]-[0,.015,0]; l=u_.uniform(.14,.30)*(1-.35*i/60); F.zacke(o_,(x*3.0,.80,.95),l,.085*u_.uniform(.8,1.2),.030,c['ma'],c['mb'],'neck' if z<-.36 else 'chest' if z<-.08 else 'spine' if z<.25 else 'hips',GLUEH,u_.uniform(-.35,-.12),auf=(0,1,-.6),line=.5,blatt=i%3>0)
    for s in(1,-1):
        for k,(y,z,r) in enumerate(((.93,-.24,.150),(.80,-.30,.120))):
            P=[]; u=np.random.default_rng(k)
            for i in range(7): a=i/7*2*np.pi; P+=[(s*(.245+.02*k),y+np.cos(a)*r*.82,z+np.sin(a)*r),(s*(.292+.03*k),y+np.cos(a)*r*.52,z+np.sin(a)*r*.62)]
            F.huelle(np.array(P)*F.g,c['pd'],METALL,'chest' if k==0 else 'vuR' if s>0 else 'vuL',c['pl'])
        stern(F,np.array([s*.268,.93,-.24])*F.g,.070*F.g,c['go'],F.b('chest'),METALL,4,dick=.02*F.g,**({'n':(s,.15,0)} if 0 else {})) if 0 else F.kristall((s*.286,.93,-.24),(s,.2,0),.055,.045,c['ma'],c['mb'],'chest',GLUEH,6,1)
        for k in range(4): F.zacke(F.drauf([[s*.12,.82-.03*k,.02+.10*k]],[s,0,0])[0],(s*.05,.8,.4),.13,.022,.012,c['ma'],c['mb'],'spine' if k<2 else 'hips',GLUEH,.35 if k%2 else -.35,auf=(s,0,0),line=0)
        for k in range(3): F.rohr(np.array([[s*(.192+np.cos(a)*.076),.17+.034*k,-.245+np.sin(a)*.074] for a in np.linspace(0,2*np.pi,14)])*F.g,.013*F.g,c['go'] if k==1 else c['pd'],METALL if k==1 else LEDER,F.b('vl'+('R' if s>0 else 'L')),6,26,line=.6)
    o,m=F3(c['ob'],c['mi']); F.wedel('schw','hips',[(0,.93,.60),(0,.96,.66),(0,.97,.72),(0,.96,.77)],[.05,.075,.07,.004],lambda t,w:ueberg(t,o,m),n=14,zipfel=3,glied=3); F.form_(.17,1.16); return F
# ---------------------------------------------------------------- Nival, the snow leopard
KATZE={'nival':dict(ob='#eef2fb',mi='#dfe6f6',un='#ffffff',fl='#76829f',ki='#c2cde4',ei='#7cc8f8',eb='#f0fcff',go='#cfdcf6',ir=('#1c4f96','#4fb4ee','#dcfaff'),band=('#3a5aa8','#28407e')),
 'nival_panther':dict(ob='#23263c',mi='#2e3352',un='#3c4268',fl='#161828',ki='#363c62',ei='#4fd0ff',eb='#e0fbff',go='#e6c060',ir=('#0a7a8a','#46f0e0','#e0fff0'),band=('#7a2c58','#561c40')),
 'nival_tiger':dict(ob='#f08a34',mi='#f6a04c',un='#fff6ea',fl='#3a2028',ki='#f6a04c',ei='#8adcff',eb='#ffffff',go='#f2cd72',ir=('#7a5a08','#f4c830','#fff6a8'),band=('#8e2430','#661824'),tiger=1)}
def katze(c):
    B=vb(1.10,-.09); F=Pelz(1.08,B,{**VE,'jaw':(0,.96,-.86),'head':(0,1.03,-.90)})
    def rosetten(p,sk=11.5):          # rosettes: distance to scattered centres on the surface
        q=np.stack([np.where(np.abs(p[:,0])>.07,p[:,1],p[:,0]+.9)*sk,p[:,2]*sk],1); i0=np.floor(q); d=np.full(len(p),9.)
        for a in(-1,0,1):
            for b in(-1,0,1): i=i0+[a,b]; h=np.modf(np.abs(np.sin(i@np.array([12.98,78.23]))*43758.5))[0]; h2=np.modf(np.abs(np.sin(i@np.array([39.3,11.1])+1)*24634.6))[0]; e=q-i-np.stack([.2+.6*h,.2+.6*h2],1); w=np.arctan2(e[:,1],e[:,0]); d=np.minimum(d,np.linalg.norm(e*[1.0,.80],axis=1)*(1+.10*np.sin(w*3+h*6)))
        return d
    def fa(p):
        x,y,z=np.abs(p[:,0]),p[:,1],p[:,2]; o,m,u,f,k=F3(c['ob'],c['mi'],c['un'],c['fl'],c['ki']); C=ueberg(ss(.62,.90,y),m,o); ba=np.clip(ss(.72,.66,y)*(x<.115)+(z<-.70)*ss(1.028,1.016,y),0,1); C=ueberg(ba,C,u); frei=(1-ba)*(z>-.60)
        if c.get('tiger'):
            s_=np.sin((z*1.0+.10*np.sin(y*16)+.05*x)*46); br=.40+.45*ss(.9,.35,y); C=ueberg(frei*ss(br,br+.06,s_)*ss(.0,.05,y-.12),C,f); C=ueberg((z<-.60)*(z>-.78)*(y>1.08)*ss(.35,.42,np.sin(x*95+1.5)),C,f)
        else:
            d=rosetten(p); innen=ss(.20,.17,d); ring=ss(.335,.305,d)-innen; bn=ss(.45,.40,y); C=ueberg(frei*innen*(1-bn)*.9,C,k); C=ueberg(frei*np.clip(ring+bn*innen,0,1),C,f); d2=rosetten(p+[0,.33,0],24.); C=ueberg((z<=-.60)*(z>-.80)*(y>1.06)*ss(.26,.22,d2),C,f)
        return np.clip(C,0,1)
    fell4(F,B,fa,ziel=52000,h=.0115,b=1.14,bein=1.20,schn=.66,kopf=1.08,hals_=1.16,pfote=1.22,schulter=1.25); hy=1.05
    for s in(1,-1): F.haut_(lambda q,s=s:np.maximum(ell(q,V(s*.090,hy+.122,-.575),(.046,.050,.024)),-ell(q,V(s*.090,hy+.124,-.600),(.028,.032,.018))),[(-.16,.16),(hy+.05,hy+.20),(-.64,-.53)],.0065,c['ob'],STOFF,600,'head',1.,sym=False); F.kugel((s*.090,hy+.124,-.583),(.027,.030,.010),'#ffc8d0' if 'panther' not in str(c['go']) and c['ob']!='#23263c' else '#4a4f78','head',STOFF,0.,140)
    F.blick(.068,hy+.032,-.752,.033,c['ir'],schlitz=True,schraeg=.30,dreh=.48); F.nase(-.812,hy-.010,.017,'#d87a8c' if c['ob']!='#23263c' else '#14141f'); F.krallen(.153,.034,-.395,'vf',l=.048,f='#eaf6ff')
    for s in(1,-1):
        for k in range(3): F.zacke((s*.045,hy-.030-.008*k,-.780),(s*1,.10-.18*k,.12),.17,.0045,.004,'#ffffff','#ffffff','head',LEDER,.10,auf=(0,0,-1),line=0,n=8)       # whiskers
        for k in range(3): F.zacke((s*.108,hy-.005-.026*k,-.64),(s*.7,-.05-.14*k,.85),.12,.055,.02,c['un'],c['ob'],'head',STOFF,-.1,auf=(s,0,0))
        for k in range(3): F.kristall((s*.120,.955-.03*k,-.30+.085*k),(s*.75,.75,.45),.20-.03*k,.028,c['ei'],c['eb'],'chest',GLUEH,5,k)
        F.kristall((s*.030,hy+.128,-.665),(s*.30,1,.7),.060,.011,c['ei'],c['eb'],'head',GLUEH,5,3); F.rohr(np.array([[s*(.153+np.cos(a)*.056),.175,-.222+np.sin(a)*.054] for a in np.linspace(0,2*np.pi,14)])*F.g,.012*F.g,c['go'],METALL,F.b('vl'+('R' if s>0 else 'L')),6,26,line=.6)
    F.kristall((0,hy+.140,-.665),(0,1,.6),.085,.014,c['ei'],c['eb'],'head',GLUEH,5,1)
    for i in range(5): z=-.30+i*.085; F.kristall((0,.995-.012*abs(i-2),z),(0,.9,.65),.15-.022*i,.024,c['ei'],c['eb'],'chest' if i<3 else 'spine',GLUEH,5,i)
    kragen4(F,[((0,.925,-.40),.125,.13,18,.85,c['un'],c['ob'],'neck')],3); F.halstuch(.930,-.420,.146,c['band'][0],c['band'][1],c['go'])
    o,u,f=F3(c['ob'],c['un'],c['fl'])
    def fs(t,w): r=ss(.25,.45,np.sin(t*44)); return ueberg(np.clip(r*(t>.12)+(t>.93),0,1),ueberg(ss(.5,-.5,np.cos(w)),o,o),f)
    F.wedel('schw','hips',[(0,.885,.58),(0,.80,.78),(0,.62,1.00),(0,.56,1.24),(.0,.66,1.48),(0,.86,1.62)],[.045,.062,.070,.072,.074,.066,.004],fs,n=64,buschig=.05,zipfel=5,steif=.8,schwer=.06,lf=.35); F.form_(.17,1.28); return F
# ---------------------------------------------------------------- Kiro, the red panda with the knives
PANDA={'kiro':dict(ob='#c8562c',mi='#dc7038',un='#4a2622',ge='#fff4e4',ri='#f0b070',ho=('#4b3c8e','#33286a'),sa='#f2cd72',ir=('#5a2a9a','#a868f0','#f4d0ff')),
 'kiro_wasch':dict(ob='#7c8290',mi='#989eac',un='#3c3f4c',ge='#f4f4f6',ri='#3c3f4c',ho=('#8e2e3c','#661e2c'),sa='#e8c46a',ir=('#7a4a10','#e09a30','#fff0a0'),maske=1),
 'kiro_nebel':dict(ob='#e8e2f4',mi='#f6f2fc',un='#8d86b4',ge='#ffffff',ri='#b0a4dc',ho=('#2f7a7c','#1d5458'),sa='#dfe8f8',ir=('#1c6f86','#48c4dc','#d2ffff'))}
AQ=A45
def panda(c):
    sh=np.array([.115,.735,.010]); la,lb=.150,.135; J={'hips':(None,(0,.400,.01)),'spine':('hips',(0,.500,.01)),'chest':('spine',(0,.620,.01)),'neck':('chest',(0,.775,.0)),'head':('neck',(0,.830,-.005)),'uarmR':('chest',sh),'larmR':('uarmR',sh+AQ*la),'handR':('larmR',sh+AQ*(la+lb)),'ulegR':('hips',(.082,.390,.0)),'llegR':('ulegR',(.092,.215,-.012)),'footR':('llegR',(.095,.060,.020))}
    he=sh+AQ*(la+lb+.075); F=Pelz(1.0,J,{'handR':tuple(he),'footR':(.10,.03,-.09),'head':(0,1.05,-.02)}); F.weich=.022; W=lambda v:np.asarray(v,np.float32); a0,a1,a2,a3=[W(v) for v in(sh,sh+AQ*la,sh+AQ*(la+lb),he)]
    def f(q):
        t=smin(ell(q,V(0,.63,.012),(.140,.165,.120)),ell(q,V(0,.455,.012),(.152,.135,.135)),.07); t=smin(t,cone(q,V(0,.74,.01),V(0,.85,.0),.085,.075),.04); a=smin(cone(q,a0,a1,.058,.046),cone(q,a1,a2,.047,.040),.02); hd=ell(q,W(sh+AQ*(la+lb+.036)),(.043,.043,.038)); d=W(AQ); u=W(np.cross(AQ,[0,0,1]))
        for k in(-1.5,-.5,.5,1.5): z_=V(0,0,k*.0185); hd=smin(hd,cone(q,a2+d*.052-u*.030+z_,a2+d*.094-u*.010+z_,.0135,.0135),.005); hd=smin(hd,cone(q,a2+d*.094-u*.010+z_,a2+d*.076+u*.026+z_,.0130,.0110),.004)      # fingers wrapped around the grip
        hd=smin(hd,cone(q,a2+d*.018+V(0,0,-.030),a2+d*.044+V(0,0,-.052),.0135,.0105),.006); a=smin(a,hd,.015); l=smin(cone(q,V(.082,.39,.0),V(.092,.215,-.012),.088,.060),cone(q,V(.092,.215,-.012),V(.095,.06,.02),.060,.048),.025); pf=V(.097,.034,-.030); l=smin(l,ell(q,pf,(.055,.038,.090)),.025)
        for k in(-1,0,1): l=smin(l,ell(q,pf+V(k*.026,-.004,-.068+.010*abs(k)),(.017,.024,.028)),.006)
        return np.maximum(smin(smin(t,a,.03),l,.035),-q[...,1])
    def fa(p):
        x,y,z=np.abs(p[:,0]),p[:,1],p[:,2]; o,m,u=F3(c['ob'],c['mi'],c['un']); C=ueberg(ss(.45,.75,y),m,o); r=(p-sh*[1,1,1]); at=(np.stack([x,y,z],1)-sh)@AQ; C=ueberg(1.*((x>.17)&(at>la*1.25+.008*np.sin(z*200))),C,u); C=ueberg(ss(.30,.28,y+.01*np.sin(p[:,0]*60))*1.,C,u); C=ueberg(1.*((z<-.03)&(((x)/.092)**2+((y-.545)/.165)**2<1)),C,u); return np.clip(C,0,1)
    F.haut_(f,[(-.42,.42),(-.02,.92),(-.18,.20)],.0090,fa,STOFF,20000)
    # head: wide, short snout, light cheeks and brows
    def ko(q): h=smin(ell(q,V(0,.950,.0),(.172,.150,.150)),ell(q,V(.078,.905,-.055),(.088,.075,.085)),.05); h=smin(h,ell(q,V(0,.898,-.130),(.056,.045,.062)),.035); return h
    def fk(p):
        x,y,z=np.abs(p[:,0]),p[:,1],p[:,2]; o,m,u,g=F3(c['ob'],c['mi'],c['un'],c['ge']); C=ueberg(ss(.90,1.04,y),m,o); v=z<-.055
        C=ueberg(1.*(v&(y<.922)&(x<.075)|v&(((x-.108)/.052)**2+((y-.905)/.040)**2<1)),C,g); C=ueberg(1.*(v&(((x-.070)/.026)**2+((y-1.020)/.016)**2<1)),C,g)
        C=ueberg(1.*(v&(np.abs(x-.082-.35*(.93-y))<.016+.10*np.maximum(.93-y,0))&(y<.935)&(y>.82)),C,o if not c.get('maske') else u)
        if c.get('maske'): C=ueberg(1.*(v&(((x-.078)/.070)**2+((y-.955+.25*(x-.078))/.040)**2<1)),C,u)
        return np.clip(C,0,1)
    F.feld=ko; F.haut_(ko,[(-.20,.20),(.78,1.12),(-.22,.17)],.0080,fk,STOFF,14000,'head')
    F.ohr((.112,1.045,.0),(.62,1,.08),.150,.125,c['ge'],c['un'],c['ge'],d=.050); F.blick(.070,.958,-.134,.036,c['ir'],schraeg=.10,dreh=.42); F.nase(-.190,.908,.017); F.kragen=None
    F.rohr(np.array([[-.020,.876,-.176],[-.010,.871,-.182],[0,.876,-.186],[.010,.871,-.182],[.020,.876,-.176]]),.0022,'#5a2a30',LEDER,F.b('head'),5,14,line=0.)
    for s in(1,-1):
        for k in range(4): F.zacke((s*(.150-.006*k),.945-.030*k,-.030),(s*1,-.10-.28*k,.35),.105,.055,.02,c['ge'],c['ge'] if k%2 else c['mi'],'head',STOFF,-.1,auf=(0,0,-1))
        for k in range(3): F.zacke((s*(.02+.02*k),1.085,-.045),(s*(.2+.3*k),1,.45),.09,.045,.02,c['ob'],c['mi'],'head',STOFF,.1,auf=(0,0,-1))
    for b,(o,s) in {'handR':(he,1),'handL':(he*[-1,1,1],-1)}.items():
        for k in(-1,0,1): F.zacke(o+np.array([s*-.012,.0,k*.023])*[1,1,1],(s*AQ[0]*.6-s*.5,AQ[1]*.6-.5,-.05),.022,.009,.009,'#f0e6d8','#ffffff',b,LEDER,0,auf=(0,0,-1),blatt=False,n=5,line=.3)
    # cape with a hood at the neck, shoulder collar, belt with a pouch
    w=np.linspace(0,2*np.pi,30); h1,h2=c['ho']; F.rohr(np.stack([np.sin(w)*.116,.800-.028*np.cos(w)-.010,-.010-np.cos(w)*.105],1),np.interp(np.cos(w)*-1,[-1,1],[.030,.052]),h1,STOFF,F.b('chest'),10,60)
    for i in range(15): a=2*np.pi*i/15; d=np.array([np.sin(a),0,-np.cos(a)]); F.zacke(np.array([0,.785,.0])+d*[.105,0,.095],(d[0]*.95,-.85,d[2]*.80),.150+.02*(i%2),.090,.016,h1,h2,'chest',STOFF,-.32,auf=(d[0],1,d[2]),n=8)
    stern(F,np.array([0,.765,-.142]),.034,c['sa'],F.b('chest'),METALL,4,dick=.014); F.rohr(np.stack([np.sin(w)*.158,.470+.012*np.cos(w),.010-np.cos(w)*.142],1),.0150,'#5a3a2c',LEDER,F.b('hips'),8,60); F.kugel((.105,.455,-.105),(.040,.036,.026),'#7a5036','hips',LEDER,.6); F.kugel((0,.482,-.140),(.022,.022,.012),c['sa'],'hips',METALL,.6)
    K=F.kette('umh','chest',np.array([(0,.76,.125),(0,.62,.170),(0,.46,.200),(0,.30,.220)]),steif=.35,luft=.35,schwer=.6,rad=.03)
    for i in range(7): x=(i-3)*.040; P=np.array([(x*.8,.785,.105-abs(x)*.25),(x*1.35,.60,.172-abs(x)*.30),(x*1.75,.42,.205-abs(x)*.35),(x*1.95,.26+.03*abs(i-3)%2*.5+.02*(i%2),.225-abs(x)*.4)]); C=spline(P,14); n=14; q=np.linspace(0,1,n); br=.034+.020*q; br=br*np.where(q>.86,(1-q)/.14*.8+.2,1); PP=np.concatenate([np.stack([C[:,0]-br,C[:,1],C[:,2]],1),np.stack([C[:,0],C[:,1],C[:,2]+.012],1),np.stack([C[:,0]+br,C[:,1],C[:,2]],1),np.stack([C[:,0],C[:,1],C[:,2]-.004],1)]); T=[]; [T.extend([(a*n+j,((a+1)%4)*n+j,((a+1)%4)*n+j+1),(a*n+j,((a+1)%4)*n+j+1,a*n+j+1)]) for a in range(4) for j in range(n-1)]; T=np.array(T); T=T if (facenormals(PP,T)*(PP[T].mean(1)-np.tile(C,(4,1))[T[:,0]])).sum()>0 else T[:,::-1]; bi,bw=F.kettgew(PP,K,F.b('chest')); F.add(PP,T,vnormals(PP,T),hx(h1)*(1-np.tile(q,4)[:,None])+hx(h2)*np.tile(q,4)[:,None],STOFF,bi,bw)
    o,m,r_=F3(c['ob'],c['mi'],c['ri'])
    def fs(t,w): return ueberg(np.clip(ss(.15,.35,np.sin(t*38+.5))+(0*t),0,1),ueberg(t,o,m),r_)
    F.wedel('schw','hips',[(0,.400,.120),(0,.36,.26),(0,.40,.44),(0,.56,.60),(0,.78,.66)],[.040,.072,.088,.092,.080,.050,.004],fs,n=52,buschig=.08,zipfel=7,steif=.8,schwer=.06,seed=4,lf=.5); return F
ALLE={**{n:(lambda c=c:fuchs(c)) for n,c in FUCHS.items()},**{n:(lambda c=c:baer(c)) for n,c in BAER.items()},**{n:(lambda c=c:katze(c)) for n,c in KATZE.items()},**{n:(lambda c=c:panda(c)) for n,c in PANDA.items()}}
if __name__=='__main__':
    for n in sys.argv[1:] or ALLE:
        t=time.time(); F=ALLE[n](); a=n.split('_')[0]; F.schreib(n,dict(tier='steht' if a=='kiro' else 'vier',hoch={'fenja':1.05,'borok':1.40,'nival':1.12,'kiro':1.1}[a])); print('  %.1f s'%(time.time()-t),flush=True)
