"""New base body as a playable figure: leib_w and leib_m (neutral mannequin with a plain base layer), without clothes yet"""
import sys,numpy as np
A45=np.array([.71736,-.69671,0.])
from figur import Fig,hx,HAUT,GESICHT,STOFF,ss,hull
from netz import vnormals,pchip,grid
from leib import grund,drei,ziel
from leib2 import koerper,KN,nachbarn,glatt
def schneide(P,T,f,W):
    """split triangles along f=0; W extra values per point"""
    f=np.where(np.abs(f)<1e-6,1e-6,f); s=f>0; P=[*P]; W=[*W]; f=[*f]; M={}; o=[]
    def m(a,b):
        k=(min(a,b),max(a,b))
        if k not in M: t=f[a]/(f[a]-f[b]); M[k]=len(P); P.append(P[a]*(1-t)+P[b]*t); W.append(W[a]*(1-t)+W[b]*t); f.append(0.)
        return M[k]
    seite=[]
    for t in T:
        z=s[t]; n=z.sum()
        if n in(0,3): o.append(t); seite.append(n==3); continue
        i=int(np.argmax(z if n==1 else ~z)); a,b,c=t[i],t[(i+1)%3],t[(i+2)%3]; ab,ac=m(a,b),m(a,c); o+=[[a,ab,ac],[ab,b,c],[ab,c,ac]]; seite+=[n==1,n!=1,n!=1]
    return np.array(P),np.array(o),np.array(seite),np.array(W)
def feiner(P,T,N,W,lang,al=.75):
    """split edges that are too long and lift the new point onto the curve (Phong tessellation): smooth outlines"""
    E=np.sort(np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]),1); E,inv=np.unique(E,axis=0,return_inverse=True); inv=inv.reshape(3,-1).T; a,b=E.T; m=np.linalg.norm(P[a]-P[b],axis=1)>lang; id_=-np.ones(len(E),int); id_[m]=len(P)+np.arange(m.sum()); a,b=a[m],b[m]
    M=(P[a]+P[b])/2; pr=lambda i:M-((M-P[i])*N[i]).sum(1)[:,None]*N[i]; Q=M*(1-al)+al*(pr(a)+pr(b))/2; n=N[a]+N[b]; n/=np.linalg.norm(n,axis=1,keepdims=True); k=id_[inv]; o=[]
    z=(k>=0).sum(1); o.append(T[z==0]); t,q=T[z==3],k[z==3]; o+=[np.stack([t[:,0],q[:,0],q[:,2]],1),np.stack([q[:,0],t[:,1],q[:,1]],1),np.stack([q[:,2],q[:,1],t[:,2]],1),q]
    for i in range(3):
        j,l=(i+1)%3,(i+2)%3; w=(z==1)&(k[:,i]>=0); t,q=T[w],k[w]; o+=[np.stack([t[:,i],q[:,i],t[:,l]],1),np.stack([q[:,i],t[:,j],t[:,l]],1)]
        w=(z==2)&(k[:,i]<0); t,q=T[w],k[w]; o+=[np.stack([q[:,l],q[:,j],t[:,l]],1),np.stack([t[:,i],t[:,j],q[:,j]],1),np.stack([t[:,i],q[:,j],q[:,l]],1)]
    return np.vstack([P,Q]),np.vstack(o),np.vstack([N,n]),np.vstack([W,(W[a]+W[b])/2])
from figur import spline
KOPF={0:.895,1:.93}
class Leib(Fig):
    def __init__(s,mann,haut='#ffe3d3',kopf=None):
        s.m=mann; s.g=1.; s.aoh=.45; s.haut=hx(haut); s.parts=[]; s.haar=[]; s.bones=[]; s.chains=[]; s.kopf=kopf or KOPF[int(mann)]
        s.P,s.T,s.B,J,s.roh=koerper(int(mann)); s.J=J; [s.bone(n,p,J[n]) for n,p in KN]; s.kinn=J['head']+np.array([0,-.012,-.014])
    def vier(s,W):
        o=np.argsort(-W,1)[:,:4]; w=np.take_along_axis(W,o,1); return o,w/w.sum(1,keepdims=True)
    def hals(s,P,T,N,W):
        """pull the edge at the neck up into the head so no gap remains"""
        E=np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]); K={tuple(e) for e in E}; R=np.array([e for e in E if (e[1],e[0]) not in K and P[e[0],1]>s.J['neck'][1]]); v=np.unique(R); mm={a:i for i,a in enumerate(v)}; n=len(P); c=P[v].mean(0); W=W.copy(); kopf=np.zeros(W.shape[1]); kopf[4]=1; Q=P.copy(); L=[P]; Ns=[N]; Ws=[W]; Ts=[T]; al=v; o=n
        for h,r in((.022,.99),(.050,.90)):
            q=P[v].copy(); q[:,1]=c[1]+h+(q[:,1]-c[1])*.3; q[:,[0,2]]=c[[0,2]]+(q[:,[0,2]]-c[[0,2]])*r+[0,-h*.12]; neu=np.arange(o,o+len(v)); a=np.array([al[mm[e[0]]] for e in R]); b=np.array([al[mm[e[1]]] for e in R]); a2=np.array([neu[mm[e[0]]] for e in R]); b2=np.array([neu[mm[e[1]]] for e in R]); Ts.append(np.vstack([np.stack([b,a,a2],1),np.stack([b,a2,b2],1)])); L.append(q); Ns.append(N[v]); Ws.append(W[v]*.4+kopf*.6 if h<.03 else W[v]*0+kopf); al=neu; o+=len(v)
        return np.vstack(L),np.vstack(Ts),np.vstack(Ns),np.vstack(Ws)
    def rosig(s,P,N):
        J=s.J; q=np.stack([np.abs(P[:,0]),P[:,1],P[:,2]],1); g=lambda c,r:np.exp(-(((q-np.array(c))/np.array(r))**2).sum(1)); w=np.zeros(len(P)); k=J['llegR']; e=J['larmR']; u=J['uarmR']; f=J['toeR']; h=J['fingBR']
        w=np.maximum(w,.85*g(k+[0,.006,-.045],[.034,.036,.045])); w=np.maximum(w,.8*g(e+[.012,.012,.030],[.035,.035,.035])); w=np.maximum(w,.5*g(u+[.018,.022,0],[.045,.034,.045])); w=np.maximum(w,.8*g(f+[0,-.008,-.045],[.05,.022,.035])); w=np.maximum(w,.75*g(h+A45*.030,[.035,.035,.045])); w=np.maximum(w,.6*g(J['footR']+[0,-.066,.045],[.035,.03,.03])); w=np.maximum(w,.45*g(J['fingAR'],[.022,.022,.045]))
        return s.haut*(1-(1-np.array([1.,.84,.80]))*w[:,None])
    def S(s,az,el,off=0.):
        a,e,o=np.broadcast_arrays(np.radians(np.asarray(az,float)),np.radians(np.asarray(el,float)),np.asarray(off,float)); y=.133+np.sin(e)*(.0905+o); ey=np.clip(y,.0,s.PY[-1]-1e-4)
        Zf,Zb,W=[pchip(s.PY,v,ey) for v in(s.ZF,s.ZB,s.WX)]; mid=Zf*.40+Zb*.60; q=pchip([0,.03,.08,.14,s.PY[-1]],[2.0,2.15,2.40,2.30,2.0],ey); sa,ca=np.sin(a),np.cos(a); sg=lambda x,p:np.sign(x)*np.abs(x)**p
        hx_=W*sg(sa,2/q); hz_=np.where(ca>0,mid+(Zf-mid)*sg(np.abs(ca),2/q),mid+(Zb-mid)*np.abs(ca)); ex=sa*np.cos(e)*.0800; ez=.004-ca*np.cos(e)*.0915; w=ss(.0,1.,(np.hypot(hx_,hz_-.003)-np.hypot(ex,ez-.003))/.004+.5); x=ex*(1-w)+hx_*w; z=ez*(1-w)+hz_*w; r=np.hypot(x,z-.003)+1e-6; ho=o*np.cos(e)**.5; return np.stack([x*(1+ho/r),y,.003+(z-.003)*(1+ho/r)],-1)*s.kk+s.kinn
    def leib(s,unten='#8f9bb4',saum='#66728f'):
        J=s.J; P,T=s.P,s.T; W=np.stack([s.B[n] for n,_ in KN],1); N=vnormals(P,T)
        if (N*(P-[0,1,0])).sum(1).mean()<0: T=T[:,::-1]; N=-N
        ARM=[i for i,(n,_) in enumerate(KN) if n[:4] in('uarm','larm','hand','fing','daum')]; P,T,N,W=s.hals(P,T,N,W); P,T,N,W=feiner(P,T,N,W,.0125); P,T,N,W=feiner(P,T,N,W,.0125)
        def feld(P,W):
            q=np.abs(P[:,0]); x,y,z=P.T; u=J['uarmR']; yo=J['neck'][1]-.022; v=ss(.03,-.03,z); tief=.045+.050*v; hals=(np.hypot(q/(.064+.008*s.m),(yo-y)/tief)-1)*.060; hals=np.where(y>yo,q-.064-.008*s.m,hals)
            arm=(u[0]-.020+.5*np.maximum(u[1]-.055-y,0)-q)*.95; bein=y-(J['llegR'][1]+.262+.22*(q-.08)); return np.minimum(np.minimum(hals,bein),arm)
        W2=np.concatenate([W,N],1); P,T,_,W2=schneide(P,T,feld(P,W2),W2); P,T,_,W2=schneide(P,T,feld(P,W2)-.0085,W2); f=feld(P,W2)[T].mean(1)
        for reg,(farbe,mat,vor) in {'haut':(s.haut,HAUT,0.),'saum':(hx(saum),STOFF,.0036),'stoff':(hx(unten),STOFF,.0030)}.items():
            t=T[(f<0) if reg=='haut' else ((f>=0)&(f<.0085)) if reg=='saum' else f>=.0085]; u=np.unique(t); m=-np.ones(len(P),int); m[u]=np.arange(len(u)); w=W2[u]; n=w[:,len(KN):]; n=n/np.linalg.norm(n,axis=1,keepdims=True); p=P[u]+n*vor; t=m[t]
            bi,bw=s.vier(np.maximum(w[:,:len(KN)],0)); s.add(p,t,n,s.rosig(p,n) if reg=='haut' else farbe,mat,bi,bw,line=1. if reg!='saum' else .4,H=n)
            if reg=='saum':     # close the edge of the cloth inward
                E=np.concatenate([t[:,[0,1]],t[:,[1,2]],t[:,[2,0]]]); K={tuple(e) for e in E}; R=np.array([e for e in E if (e[1],e[0]) not in K]); v=np.unique(R); mm=-np.ones(len(p),int); mm[v]=np.arange(len(v)); a,b=mm[R[:,0]],mm[R[:,1]]; k=len(v); s.add(np.vstack([p[v],p[v]-n[v]*.005]),np.vstack([np.stack([b,a,a+k],1),np.stack([b,a+k,b+k],1)]),np.vstack([n[v]]*2),farbe*.8,mat,np.vstack([bi[v]]*2),np.vstack([bw[v]]*2),line=0.)
    def kopf2(s):
        k=s.kopf; jw=1.07 if s.m else 1.; kb=1.25 if s.m else 1.
        y =[0,.004,.012,.024,.040,.056,.076,.100,.132,.162,.190,.210,.2200,.2235]
        zf=[-.064,-.0735,-.0790,-.0815,-.0826,-.0836,-.0850,-.0880,-.0905,-.0865,-.0700,-.0440,-.0230,0]
        zb=[-.046,-.030,-.002,.034,.062,.0765,.0870,.0945,.0980,.0935,.0750,.0490,.0260,0]
        w =[.0090*kb,.0170*kb,.0285*jw,.0425*jw,.0565*jw,.0665*jw,.0745,.0790,.0815,.0780,.0630,.0410,.0215,0]
        y=np.array(y); w=np.array(w)
        if not s.m: w=w*(1+.060*np.exp(-((y-.018)/.020)**2)+.012*np.exp(-((y-.050)/.018)**2))      # softer chin, fuller cheek
        y=y-(.0065*ss(.075,.0,y)*s.m if s.m else 0); w=w*(1+.05*s.m*np.exp(-((y-.03)/.022)**2)); y=y-y[0]; s.PY,s.ZF,s.ZB,s.WX=y,zf,zb,w; H=y[-1]
        q=np.concatenate([np.linspace(0,.045,24)[:-1],np.linspace(.045,.125,36)[:-1],H-(H-.125)*np.cos(np.linspace(0,np.pi/2,30))]); n=96; a=np.linspace(0,2*np.pi,n,endpoint=False); a=a-.18*np.sin(2*a)
        Zf,Zb,W=[pchip(y,v,q)[:,None] for v in(zf,zb,w)]; mid=Zf*.40+Zb*.60; ca,sa=np.cos(a),np.sin(a); e=pchip([0,.03,.08,.14,H],[2.0,2.15,2.40,2.30,2.0],q)[:,None]; sg=lambda x,p:np.sign(x)*np.abs(x)**p
        X=W*sg(sa,2/e); Z=np.where(ca>0,mid+(Zf-mid)*sg(np.abs(ca),2/e),mid+(Zb-mid)*np.abs(ca)); Y=np.repeat(q[:,None],n,1); P=np.stack([X,Y,Z],-1).reshape(-1,3); T=grid(len(q),n,True); N0=vnormals(P,T); T=T if (N0*(P-[0,.11,0])).sum(1).mean()>0 else T[:,::-1]; N0=vnormals(P,T)
        x,yy,z=P.T; ax=np.abs(x); G=lambda u,su:np.exp(-(u/su)**2); f=ss(-.015,-.05,z); D=np.zeros(len(P))
        D-=.0052*G(ax-.046,.024)*G(yy-.088,.017)*f                                      # eye socket
        D-=.0040*G(ax-.066,.013)*G(yy-.090,.016)*ss(.005,-.03,z)                        # dent at the temple: gives the typical outline from an angle
        D+=.0034*G(ax-.046,.020)*G(yy-.056,.017)*f                                      # cheek
        D+=.0014*G(ax-.030,.030)*G(yy-.116,.010)*f*(1.6 if s.m else 1.)                 # brow
        P=P+N0*D[:,None]; x,yy,z=P.T
        nu=(.0036+.0052*ss(.082,.054,yy)); nase=G(x,nu)*pchip([0,.0445,.0480,.0525,.060,.075,.092,.110,.24],[0,0,.0060,.0112,.0086,.0044,.0020,0,0],yy)*(1.08 if s.m else 1.)
        lip=G(x,.0125)*(.0020*G(yy-.0325,.0030)+.0022*G(yy-.0255,.0032)-.0012*G(yy-.0290,.0016)-.0016*G(yy-.0175,.0050))+G(x,.0045)*(-.0008*G(yy-.0400,.0040)); kinn=.0026*G(x,.0130*kb)*G(yy-.0090,.0070)
        P[:,2]-=(nase+lip+kinn)*ss(-.03,-.06,z)
        N0=vnormals(P,T); E_=(P-[0,.100,.020])/np.array([.082,.118,.104])**2; E_/=np.linalg.norm(E_,axis=1,keepdims=True); fr=ss(-.005,-.05,P[:,2])[:,None]*ss(.004,.016,P[:,1])[:,None]; N=N0*(1-.80*fr)+E_*.80*fr; N/=np.linalg.norm(N,axis=1,keepdims=True); front=P[:,2]<-.012
        m_=P[:n].mean(0)+[0,.0004,.004]; F_=np.array([[len(P),j,(j+1)%n] for j in range(n)]); P=np.vstack([P,m_])
        if np.cross(P[F_[0,1]]-m_,P[F_[0,2]]-m_)[1]>0: F_=F_[:,::-1]
        T=np.vstack([T,F_]); N=np.vstack([N,[0,-1,0]]); front=np.append(front,True); s.add(P*k+s.kinn,T,N,s.haut,np.where(front,GESICHT,HAUT),(4,0,0,0),(1,0,0,0),uv=P[:,:2].copy(),line=.8)
        # ears: a shell of rings (base in the head, outer rim, hollow)
        th=np.linspace(0,2*np.pi,28,endpoint=False); ry=np.where(np.cos(th)>0,.0275,.0265)*np.cos(th); rz=.0165*np.sin(th)*(1+.34*np.cos(th))*(1-.10*np.cos(2*th)); L=[(.84,-.014,0),(.88,.002,0),(.99,.0085,0),(1.0,.0115,0),(.93,.0128,0),(.84,.0112,.3),(.70,.0066,.8),(.45,.0048,1),(.02,.0048,1)]
        Q=np.concatenate([np.stack([np.full(28,o),ry*f-.0018*(1-f),rz*f-.0035*(1-f)],1) for f,o,_ in L]); fa=np.repeat([c for *_,c in L],28)[:,None]; T0=grid(len(L),28,True); c,s_=np.cos(.42),np.sin(.42); Q=np.stack([Q[:,0]*c+Q[:,2]*s_,Q[:,1],-Q[:,0]*s_+Q[:,2]*c],1); ne=.16; Q[:,2]+=Q[:,1]*ne; Q+=[.0752,.0735,.018]
        for xx in(1,-1):
            q=Q*[xx,1,1]; t=T0.copy(); fn=np.cross(q[t[:,1]]-q[t[:,0]],q[t[:,2]]-q[t[:,0]]); m=np.repeat(np.arange(len(L)-1),len(t)//(len(L)-1)) if len(t)%(len(L)-1)==0 else np.zeros(len(t)); out=fn[:,0]*xx; t=t if out[-28:].sum()>0 else t[:,::-1]; nn=vnormals(q,t); nn=nn if (nn[-60:-28,0]*xx).sum()>0 else -nn; s.add(q*k+s.kinn,t,nn,s.haut*(1-fa*[.02,.20,.22]),HAUT,(4,0,0,0),(1,0,0,0),line=.55)
        s.kk=k
def frisur(L):
    """plain hairstyle just to judge the head, lies close to it"""
    m=L.m; H,H2=(('#4d3d40','#7a625e'),('#3b2e32','#5a4744')) if m else (('#6a5160','#a5838a'),('#523e4c','#80626c')); r=np.random.default_rng(5); X=lambda x,y,z:(x,y,z,0)
    L.kappe(H2[0],vorn=40,seite=0,hinten=-60 if m else -66,off=.006,dunkel=1.)
    def pony(S,p,o=1.,d=.15):
        for i,(t,e,b) in enumerate(S): L.haarteil([(p+(t-p)*.10,82,.012),(p+(t*1.12-p)*.66,58,.013*o),(p+(t*1.16-p)*.95,32,.017*o),(t*1.12,6,.017*o),(t*.96,e,.010)],b,H,seed=i,d=b*d,voll=.42,start=.42,n=18)
        for i in range(len(S)-1): t=(S[i][0]+S[i+1][0])/2; L.haarteil([(p+(t-p)*.1,82,.003),(p+(t-p)*.7,54,.012),(t,26,.015),(t*1.03,0,.012),(t*.98,max(S[i][1],S[i+1][1])+6,.009)],.040,H2,seed=20+i,d=.006,voll=.42,start=.45,n=14)
    if m:
        pony([(-66,-36,.044),(-47,-14,.050),(-28,-24,.048),(-8,-12,.050),(14,-20,.050),(36,-10,.050),(56,-18,.046),(68,-38,.040)],-26)
        for j,(e0,e1,n,l) in enumerate(((22,-50,12,.010),(46,-22,13,.018),(68,8,12,.024),(84,40,9,.024))):
            for i in range(n):
                az=70+220*(i+.5*(j%2))/(n-.5); a2=az+r.uniform(-9,9); L.haarteil([(az,min(87,e0+16),.011),(az,e0,.013+.0015*j),((az+a2)/2,(e0+e1)/2,.015+.0015*j),(a2,e1+10,.013+l*.35),(a2+r.uniform(-6,6),e1,.010+l*r.uniform(.5,1.))],.054,(H if (i+j)%3 else H2),seed=60+j*20+i,d=.011,voll=.40,start=.5,n=14)
    else:
        pony([(-60,-22,.048),(-43,-15,.052),(-25,-18,.052),(-6,-14,.052),(14,-19,.054),(34,-14,.052),(56,-23,.048)],-10)
        for sd in(1,-1): L.haarteil([(sd*34,80,.012),(sd*70,52,.015),(sd*80,18,.018),X(sd*.0830,.060,-.034),X(sd*.0815,.020,-.040),X(sd*.0760,-.030,-.042)],.036,H,seed=40+sd,d=.009,voll=.50,n=20)
        for j,(n,ab,y) in enumerate(((13,.010,-.020),(12,.016,.004))):
            for i in range(n):
                az=78+204*(i+.5*(j%2))/(n-.5); a=np.radians(az); k=.084+ab; yy=y+r.uniform(-.008,.008); L.haarteil([(az,84,.012),(az,56,.012+ab*.3),(az,20,.015+ab*.4),X(np.sin(a)*k*1.02,.062,.012-np.cos(a)*k*1.02),X(np.sin(a)*k*.99,.026,.014-np.cos(a)*k*.98),X(np.sin(a)*(k-.020),yy,.016-np.cos(a)*(k-.018)*.96)],.054,(H if (i+j)%3 else H2),seed=80+j*20+i,d=.011,voll=.60,start=.42,n=18)
GES={0:dict(augen=[.0368,.0800,.0262,.1105],gr=1.27,fein=1.,rot=1.),1:dict(augen=[.0365,.0850,.0245,.1105],gr=1.12)}
ALLE={'leib_w':lambda:bau(False),'leib_m':lambda:bau(True),'leib_w0':lambda:bau(False,0),'leib_m0':lambda:bau(True,0)}
def bau(m,haar=1):
    L=Leib(m); L.leib(); L.kopf2()
    if haar: frisur(L)
    return L
if __name__=='__main__':
    for n in sys.argv[1:] or ALLE: ALLE[n]().schreib(n,dict(held=1,leib=1,**GES[int(n[5]=='m')]))
