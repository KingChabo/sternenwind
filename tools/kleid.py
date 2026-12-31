"""Building blocks for figures with the new body (leib3) and clothes of real cloth: cutting the body hull, skirt, ruffle, gem, shoe. Used by gaeste.py"""
import sys,shutil,os,numpy as np
from scipy.spatial import cKDTree
from scipy.interpolate import LinearNDInterpolator
from figur import *
from netz import *
from leib2 import KN
from leib3 import Leib,A45,schneide,feiner,GES
NAM=[n for n,_ in KN]; ARMI=[i for i,n in enumerate(NAM) if n[:4] in('uarm','larm','hand','fing','daum')]
HOCH=.012                                                     # thickness of the soles: the whole figure stands that much higher
def einheit(v): return v/(np.linalg.norm(v,axis=-1,keepdims=True)+1e-9)
def grat(x): return 1-np.abs(np.sin(x))                        # sharp ridge of a fold 0..1
class Kleid(Leib):
    def __init__(s):
        super().__init__(False); P,T=s.P,s.T; W=np.stack([s.B[n] for n in NAM],1); N=vnormals(P,T)
        if (N*(P-[0,1,0])).sum(1).mean()<0: T=T[:,::-1]; N=-N
        P,T,N,W=s.hals(P,T,N,W)
        for _ in range(2): P,T,N,W=feiner(P,T,N,W,.0095)
        s.K=(P,T,N,W); s.baum=cKDTree(P); s.tuch={}
    def teil(s,*fs):
        """piece of the body where all f(P,W)>0, with a clean cut edge"""
        P,T,N,W=s.K; n=W.shape[1]; Z=np.concatenate([W,N],1)
        for f in fs: P,T,g,Z=schneide(P,T,f(P,Z[:,:n]),Z); T=T[g]
        u=np.unique(T); m=-np.ones(len(P),int); m[u]=np.arange(len(u)); return P[u],m[T],einheit(Z[u,n:]),np.maximum(Z[u,:n],0)
    def armt(s,P): q=np.stack([np.abs(P[:,0]),P[:,1],P[:,2]],1)-s.J['uarmR']; return q@A45,q@np.cross([0,0,1.],A45),q[:,2]     # along, across (up +), z
    def lege(s,P,T,N,W,farbe,mat=STOFF,line=1.,**k): bi,bw=s.vier(W); s.add(P,T,N,farbe,mat,bi,bw,line=line,**k)
    def rohr(s,Q,r,farbe,mat,bone,**k): super().rohr(Q,r,farbe,mat,(lambda P:bone) if isinstance(bone,tuple) else bone,**k)
    def kw(s,P):                                               # weights from the nearest body point
        _,i=s.baum.query(P); return s.vier(s.K[3][i])
    def rand(s,P,T,N,W,farbe,t=.004):
        """close the cut edge inward"""
        E=np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]); K={tuple(e) for e in E}; R=np.array([e for e in E if (e[1],e[0]) not in K]); v=np.unique(R); m=-np.ones(len(P),int); m[v]=np.arange(len(v)); a,b=m[R[:,0]],m[R[:,1]]; k=len(v); s.lege(np.vstack([P[v],P[v]-N[v]*t]),np.vstack([np.stack([b,a,a+k],1),np.stack([b,a+k,b+k],1)]),np.vstack([N[v]]*2),np.vstack([W[v]]*2),farbe,line=0.)
    def loft(s,R,farbe,mat,bw,line=1.,deckel=True,**k):
        """join rings (n,m,3) into a closed body"""
        n,m,_=R.shape; P=R.reshape(-1,3); T=grid(n,m,True)
        a,b,c=P[T[:,0]]-P.mean(0),P[T[:,1]]-P.mean(0),P[T[:,2]]-P.mean(0)
        if (a*np.cross(b,c)).sum()<0: T=T[:,::-1]
        if deckel:
            P=np.vstack([P,R[0].mean(0),R[-1].mean(0)]); i=np.arange(m); j=(i+1)%m
            for e,o,nach in((0,n*m,R[0].mean(0)-R[1].mean(0)),(1,n*m+1,R[-1].mean(0)-R[-2].mean(0))): t=np.stack([i+e*(n-1)*m,j+e*(n-1)*m,np.full(m,o)],1); T=np.vstack([T,t if (np.cross(P[t[:,1]]-P[t[:,0]],P[t[:,2]]-P[t[:,0]]).sum(0)*nach).sum()>0 else t[:,::-1]])
        f=np.asarray(farbe(P) if callable(farbe) else hx(farbe)); N=vnormals(P,T); N=N if (np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]])*N[T[:,0]]).sum()>0 else -N; bi,w=bw(P) if callable(bw) else bw; s.add(P,T,N,f,mat,bi,w,line=line,**k)
def ueber(P,baum,Q,N,eps):
    """push points out until they lie at least eps above the surface (Q,N)"""
    _,i=baum.query(P,k=6); d=((P[:,None]-Q[i])*N[i]).sum(-1).min(1); n=einheit(N[i].mean(1)); return P+n*np.maximum(0,eps-d)[:,None]
def schnittlinie(P,T,f,m=60):
    """cut of a surface with f=0 as a smooth line sorted by angle (the function returns points)"""
    o=[]
    for a,b in((0,1),(1,2),(2,0)): i,j=T[:,a],T[:,b]; k=(f[i]>0)!=(f[j]>0); t=(f[i]/(f[i]-f[j]+1e-12))[k][:,None]; o.append(P[i[k]]*(1-t)+P[j[k]]*t)
    return np.vstack(o)
def knopf(s,o,n,r,farbe='#eef0f8',mat=STOFF,line=.45,bw=None):
    n=einheit(n); a=einheit(np.cross(n,[.1,1,.2])); b=np.cross(n,a); w=np.linspace(0,2*np.pi,14,endpoint=False); R=np.stack([o+n*h+(a*np.cos(w)[:,None]+b*np.sin(w)[:,None])*r*k for h,k in((-.001,1.),(.0010,1.),(.0018,.82),(.0012,.62),(.0012,.2))]); s.loft(R,farbe,mat,bw or s.kw,line=line)
Kleid.knopf=knopf
def huellen(L):
    """capsules for the cloth: [bone, a, b, radius] measured on the body"""
    P,_,_,W=L.K; J=L.J; o=[]
    def kap(kn,a,b,q=88,zu=0.,x=None):
        a,b=np.array(a,float),np.array(b,float); w=W[:,NAM.index(kn)]>.55; d=b-a; l=np.linalg.norm(d); d/=l; t=(P-a)@d; m=w&(t>0)&(t<l); r=np.percentile(np.linalg.norm((P[m]-a)-t[m][:,None]*d,axis=1),q) if x is None else x; o.append([kn,*map(float,a),*map(float,b),float(r+zu)])
    for sd in'RL':
        h,k,f=J['uleg'+sd],J['lleg'+sd],J['foot'+sd]; m=h*.5+k*.5; vor=np.array([0,0,-.012]); kap('uleg'+sd,h*.92+k*.08+vor,m+vor); kap('uleg'+sd,m+vor*.5,k); kap('lleg'+sd,k,k*.45+f*.55+[0,0,.014])
    kap('hips',[-.055,.915,.004],[.055,.915,.004],x=.082); kap('spine',[0,1.02,-.028],[0,1.11,-.035],x=.080); kap('chest',[-.035,1.17,-.034],[.035,1.17,-.034],x=.078); kap('chest',[-.03,1.25,-.012],[.03,1.25,-.012],x=.086); return o

def wa(P): return np.arctan2(P[...,0],-(P[...,2]+.015))              # angle around the torso, 0 = front, + = right
def glaetter(T,n):
    E=np.sort(np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]),1); E=np.unique(E,axis=0); gr=np.maximum(np.bincount(E.ravel(),minlength=n),1).astype(float)
    def g(X,k):
        for _ in range(k): S=np.zeros_like(X); np.add.at(S,E[:,0],X[E[:,1]]); np.add.at(S,E[:,1],X[E[:,0]]); X=X*.45+S/gr[:,None]*.55
        return X
    return g
def huelle(L,e,k=26,taille=.115):
    """body surface moved outward by e(P,W,t,arm) and smoothed: cloth that falls calmly instead of tracing every curve"""
    P0,T,N0,W=L.K; g=glaetter(T,len(P0)); aw=W[:,ARMI].sum(1); t=L.armt(P0)[0]; arm=ss(.35,.75,aw)*ss(-.02,.05,t); P=g(P0+N0*np.asarray(e(P0,W,t,arm))[:,None],k); y=P0[:,1]
    ta=np.exp(-((y-1.072)/.046)**2)*(1-arm); P=P*np.stack([1-taille*ta,1+0*ta,1-.05*ta],1); P=P+N0*np.maximum(0,.0022-((P-P0)*N0).sum(1)*(ta<.05)-1e3*(ta>=.05))[:,None]; P=glatte_front(P,aw); N=vnormals(P,T); N=N if (N*N0).sum()>0 else -N; v=((np.hypot(np.abs(P[:,0])-.084,P[:,1]-1.200)<.055)&(P[:,2]<0)&(aw<.45))[:,None]; N=np.where(v,einheit(g(N,12)),N); return P,T,N,W
def glatte_front(P,aw):
    """cloth spans the chest: replace the depth there with a smooth surface"""
    P=P.copy()
    for sd in(1,-1):
        v=(aw<.45)&(P[:,2]<-.02); c=(.084*sd,1.216); X,Y=(P[:,0]-c[0])/.05,(P[:,1]-c[1])/.05; d=np.hypot(X,Y)*.05; A=lambda m:np.stack([X[m]**0,X[m],Y[m],X[m]**2,X[m]*Y[m],Y[m]**2],1); r=v&(d>.018)&(d<.046); k=np.linalg.lstsq(A(r),P[r][:,2],rcond=None)[0]; m=v&(d<.036); w=1-ss(.018,.036,d[m]); P[m,2]=P[m,2]*(1-w)+(A(m)@k)*w
    return P
def stueck(K,*fs):
    P,T,N,W=K; n=W.shape[1]; Z=np.concatenate([W,N],1)
    for f in fs: P,T,g,Z=schneide(P,T,f(P,Z[:,:n]),Z); T=T[g]
    u=np.unique(T); m=-np.ones(len(P),int); m[u]=np.arange(len(u)); return P[u],m[T],einheit(Z[u,n:]),np.maximum(Z[u,:n],0)
def lege(L,K,fs,farbe,mat=STOFF,line=1.,falt=False,**k):
    q=stueck(K,*fs); P,T,N,W=q
    if falt: k.update(uv=np.stack([wa(P)*2.2,(1.45-P[:,1])*1.6],1),uv2=.21)
    L.lege(P,T,N,W,farbe if not isinstance(farbe,str) else hx(farbe),mat,line,**k)
    if mat==STOFF: L.rand(P,T,N,W,(hx(farbe) if isinstance(farbe,str) else farbe.mean(0))*.82)
    return q
def kante(L,K,fs,f,key,r,farbe,mat=METALL,hoch=.0008,glatt=2.2,m=None,line=.35,n=6,ringsum=False):
    """trim along the cut line f=0 in the piece fs"""
    P,T,N,W=stueck(K,*fs) if fs else K; S=schnittlinie(P,T,f(P,W)); 
    if len(S)<4: return None
    o=np.argsort(key(S)); S=S[o]; d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(S,axis=0),axis=1))]; k=np.r_[True,np.diff(d)>1e-5]; S,d=S[k],d[k]; q=np.linspace(0,d[-1],max(16,int(d[-1]/.006))); C=np.stack([np.interp(q,d,S[:,i]) for i in range(3)],1); w=np.exp(-(np.arange(-6,7)/glatt)**2); w/=w.sum()
    E=np.vstack([C[-7:-1],C,C[1:7]]) if ringsum else np.vstack([2*C[0]-C[6:0:-1],C,2*C[-1]-C[-2:-8:-1]]); C=np.stack([np.convolve(E[:,i],w,'valid') for i in range(3)],1); b=cKDTree(P); _,i=b.query(C); C=C+N[i]*hoch; L.rohr(C,r,farbe,mat,L.kw,n=n,m=m or len(C)*2,line=line); return C
class Rock:
    """skirt as real cloth: 16 chains of 6 points, computed in tuch.gd. ort(a,y,o) point of the surface, gew(a,y) its weights"""
    def __init__(s,L,Y,X,Z,C,y0,y1,yk=.965):
        s.L,s.y0,s.y1=L,y0,y1; Y=np.array(Y)[::-1]; s.t=[np.array(v,float)[::-1] for v in(X,Z,C)]; s.Y=Y; nk,nj=16,6; s.nk,s.nj=nk,nj; s.yj=np.linspace(yk,y1,nj); ket=[]
        for i in range(nk): a=2*np.pi*i/nk; ket.append(L.kette(f'rock{i}_','hips',s.ort(np.full(nj,a),s.yj),steif=.10,luft=.42,schwer=.85,rad=.010)); L.chains.pop()
        s.ket=np.array(ket); L.tuch['rock']=[[L.bones[q][0] for q in k] for k in ket]; L.tuch.setdefault('krawatte',[]); s.hip=NAM.index('hips')
    def ort(s,a,y,o=0.):
        y=np.asarray(y,float); rx,rz,cz=[pchip(s.Y,v,np.clip(y,s.Y[0],s.Y[-1])) for v in s.t]; return np.stack([np.sin(a)*(rx+o),y+0*np.asarray(a),cz-np.cos(a)*(rz+o)],-1)
    def gew(s,a,y):
        nj,nk=s.nj,s.nk; c=(s.yj[0]-y)/(s.yj[0]-s.yj[-1])*(nj-1)-.5; c=np.minimum(c,nj-2.); k=np.floor(c).astype(int); f=c-k; f=f*f*(3-2*f); x=(a/(2*np.pi)*nk)%nk; i=np.floor(x).astype(int)%nk; j=(i+1)%nk; g=x-np.floor(x); g=g*g*(3-2*g)
        w=lambda i_,k_:np.where(k_<0,s.hip,s.ket[i_,np.clip(k_,0,nj-2)]); return np.stack([w(i,k),w(i,k+1),w(j,k),w(j,k+1)],1),np.stack([(1-g)*(1-f),(1-g)*f,g*(1-f),g*f],1)
    def bw(s,P,u=None,v=None): return s.gew(np.arctan2(P[:,0]/np.maximum(1e-3,pchip(s.Y,s.t[0],np.clip(P[:,1],s.Y[0],s.Y[-1]))),-(P[:,2]-pchip(s.Y,s.t[2],np.clip(P[:,1],s.Y[0],s.Y[-1])))/np.maximum(1e-3,pchip(s.Y,s.t[1],np.clip(P[:,1],s.Y[0],s.Y[-1])))),P[:,1])
    def falten(s,n,hub,farben,o=0.,y0=None,y1=None,nv=20,p=1.15):
        """knife pleats all around; farben (bright, light, deep)"""
        L=s.L; y0,y1=y0 or s.y0,y1 or s.y1; ph=np.array([0,.10,.24,.45,.68,.86,.955]); vv=np.linspace(0,1,nv)**.9; y=y0+(y1-y0)*vv; amp=.0030+hub*vv**p; c1,c2,cd=[hx(c) for c in farben]; P=[];T=[];N=[];F=[];Ai=[];k=0; b=2*np.pi/n
        def flaeche(a,off,col):
            nonlocal k
            a2=np.broadcast_to(a[:,None],(len(a),nv)); Yy=np.broadcast_to(y,(len(a),nv)); p=s.ort(a2,Yy,off+o); t=grid(len(a),nv); m=einheit(np.cross(np.gradient(p,axis=0),np.gradient(p,axis=1))); aus=np.stack([np.sin(a2),0*a2,-np.cos(a2)],-1); m=m if (m*aus).sum()>0 else -m; p,m=p.reshape(-1,3),m.reshape(-1,3); fn=np.cross(p[t[:,1]]-p[t[:,0]],p[t[:,2]]-p[t[:,0]]); t=t if (fn*m[t[:,0]]).sum()>0 else t[:,::-1]
            P.append(p);T.append(t+k);N.append(m);F.append(np.broadcast_to(col,(len(a),nv,3)).reshape(-1,3));Ai.append(a2.ravel());k+=len(p)
        for i in range(n):
            a=(i+ph)*b; off=amp[None]*np.array([0,.16,.34,.58,.80,.95,1.])[:,None]; s1=ss(.0,.22,ph)[:,None,None]; hell=(np.exp(-((ph-.62)/.20)**2)*.55)[:,None,None]*ss(.1,.5,vv)[None,:,None]; flaeche(a,off,(cd*(1-s1)+c1*s1)*(1-hell)+c2*hell); flaeche(np.array([(i+.955)*b,(i+1.)*b]),np.stack([amp,0*amp]),cd)
        P,T,N,F,Ai=np.vstack(P),np.vstack(T),np.vstack(N),np.vstack(F),np.concatenate(Ai); bi,bw=s.gew(Ai,P[:,1]); L.add(P,T,N,F,STOFF,bi,bw,line=1.); L.add(P-N*.0022,T[:,::-1],-N,cd,STOFF,bi,bw,line=0.)
    def lage(s,a0,a1,oben,unten,o,farbe,innen,nu=61,nv=16,welle=lambda a,v:0.,**k):
        """layer of cloth over the skirt from angle a0 to a1; oben(a), unten(a) heights"""
        def ring(U,V): l=a0(V) if callable(a0) else a0; r=a1(V) if callable(a1) else a1; a=l+(r-l)*U; yo,yu=oben(a),unten(a); y=yo+(yu-yo)*V; return s.ort(a,y,o+welle(a,V))
        s.L.bahn(ring,nu,nv,farbe,innen,bw=s.bw,um=not callable(a0) and not callable(a1) and abs(a1-a0)>6.28,**k); return ring
    def saum(s,a0,a1,unten,o,**k):
        """path along the lower edge of a layer with the direction down and outward"""
        a=np.linspace(a0,a1,120); C=s.ort(a,unten(a),o); D=einheit(C-s.ort(a,unten(a)+.03,o)); return C,D
def ruesche(L,C,D,breite,wellen,farbe,innen,bw,hub=.0085,dicke=.0018,line=.7,pro=9,nv=5,auf=0.,mat=STOFF,nach=None):
    """wavy strip along C, standing out in direction D"""
    C=np.asarray(C,float); D=einheit(np.broadcast_to(np.asarray(D,float),C.shape)); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(C,axis=0),axis=1))]; d/=d[-1]; I=lambda X,u:np.stack([np.interp(u,d,X[:,i]) for i in range(3)],-1)
    tg=einheit(np.gradient(C,axis=0)); Q=einheit(np.cross(tg,D)); b=np.broadcast_to(np.asarray(breite,float),(len(C),))
    def ring(U,V):
        w=2*np.pi*wellen*U; h=hub*V**.8*(np.sin(w)+.25*np.sin(2.3*w+1.)); return I(C,U)+I(D,U)*(np.interp(U,d,b)*V*(1+.08*np.cos(w)))[...,None]+I(Q,U)*(h+auf*V)[...,None]+I(tg,U)*(.35*hub*V*np.cos(w))[...,None]
    L.bahn(ring,int(wellen*pro)+1,nv,farbe,innen,bw=bw,dicke=dicke,line=line,mat=mat,falt=wellen*.5,nach=nach)
def kugel(L,o,n,r,farben,bw,flach=.6,hoch=1.,m=18,k=9,mat=LEDER,line=.5,rahmen=None,rr=.16):
    """domed gem: farben top -> bottom, plus highlights and a setting"""
    n=einheit(np.asarray(n,float)); up=einheit(np.array([0,1.,0])-n*n[1]); a=np.cross(up,n); R=[]
    for t in np.linspace(.02,np.pi*.52,k): w=np.linspace(0,2*np.pi,m,endpoint=False); R.append(o+n*np.cos(t)*r*flach+(a*np.cos(w)[:,None]+up*np.sin(w)[:,None]*hoch)*r*np.sin(t))
    c1,c2=hx(farben[0]),hx(farben[1]); L.loft(np.array(R),lambda P:c1+(c2-c1)*ss(.45,-.75,((P-o)@up)/(r*hoch))[:,None],mat,bw,line=line)
    for dx,dy,q in((-.34,.42,.20),(.36,-.44,.10)): L.knopf(o+n*r*flach*.93*np.sqrt(max(.05,1-dx*dx-dy*dy))+(a*dx+up*dy*hoch)*r,einheit(n+a*dx*.6+up*dy*.6),r*q,'#ffffff',STOFF,0.,bw)
    if rahmen: w=np.linspace(0,2*np.pi,41); L.rohr(o+n*r*.05+(a*np.cos(w)[:,None]+up*np.sin(w)[:,None]*hoch)*r*(1+rr*.7),r*rr,rahmen,METALL,bw,n=8,m=60,line=line)
    return a,up
def stern(L,o,n,r,farbe,bw,zacken=4,innen=.30,dreh=0.,d=.18,mat=METALL,line=.35,streck=1.):
    """flat star with a ridge"""
    n=einheit(np.asarray(n,float)); up=einheit(np.array([0,1.,0])-n*n[1]) if abs(n[1])<.95 else np.array([0,0,-1.]); a=np.cross(up,n); w=np.arange(2*zacken)*np.pi/zacken+np.pi/2+dreh; q=np.where(np.arange(2*zacken)%2==0,r,r*innen); R=o+(a*np.cos(w)[:,None]+up*np.sin(w)[:,None]*streck)*q[:,None]; m=len(R)
    P=[];T=[];N=[]
    for sg in(1,-1):
        for i in range(m): A,B,C_=o+n*r*d*sg,R[i],R[(i+1)%m]; f=einheit(np.cross(B-A,C_-A)); g=f if f@n*sg>0 else -f; t=[0,1,2] if f@n*sg>0 else [0,2,1]; T.append(np.array(t)+len(P)); P+=[A,B,C_]; N+=[g]*3
    P,T,N=np.array(P),np.array(T),np.array(N); bi,w=bw(P) if callable(bw) else bw; L.add(P,T,N,hx(farbe),mat,bi,w,line=line)
def bemalt(L,ab,feld,uv=None,netz=None):
    """give all layers of cloth added since part ab one cell (x0,y0,x1,y1) of the painting stoff_<name>.png"""
    x0,y0,x1,y1=feld
    for i in range(ab,len(L.parts)):
        p=list(L.parts[i]); u=uv(p[0]) if uv else p[5]
        if not np.any(p[5]) and uv is None:
            if netz is None or len(p[0])!=netz[0]*netz[1]: continue
            U,V=np.meshgrid(np.linspace(0,1,netz[0]),np.linspace(0,1,netz[1])); u=np.stack([U.ravel(),V.ravel()],1)
        p[5]=np.stack([x0+(x1-x0)*np.clip(u[:,0],0,1),y0+(y1-y0)*np.clip(u[:,1],0,1)],1); p[6]=np.stack([p[6][:,0],np.ones(len(p[0]))],1); L.parts[i]=tuple(p)
def strumpf(L,farbe,bis=1.012):
    P,T,N,W=L.teil(lambda P,W:bis-P[:,1],lambda P,W:np.where(W[:,ARMI].sum(1)>.3,-1.,1.),lambda P,W:P[:,1]-.040-.42*np.maximum(0,-.022-P[:,2])); L.lege(P+N*.0016,T,N,W,hx(farbe)*(1-.05*np.exp(-((P[:,1]-.515)/.05)**2)*ss(.0,-.04,P[:,2]))[:,None],STOFF)
SG=lambda x,p:np.sign(x)*np.abs(x)**p
class Schuh:
    """shoe made of rings from heel to toe; hoehe(z) of the opening, sole and a small heel"""
    def __init__(s,L,ho,far,sohle,spitz=1.,absatz=.0,mat=LEDER):
        s.L=L; z=np.array([.0665,.064,.056,.040,.015,-.012,-.036,-.050,-.075,-.100,-.118,-.130,-.1365,-.1385]); cx=np.interp(z,[-.14,-.10,-.05,-.01,.03,.07],[.0830,.0865,.0880,.0875,.0855,.0850]); hw=np.array([.0100,.0170,.0255,.0310,.0325,.0345,.0365,.0375,.0380,.0358,.0305,.0232,.0155,.0085]); ho=np.array(ho); vo=ss(-.06,-.1385,z); hw=hw*(1-vo*.22*(spitz-1)); z=z-vo*.016*(spitz-1); off=np.array([0,0,.6,1,1,1,.75,0,0,0,0,0,0,0])
        q=np.linspace(0,len(z)-1,46); I=lambda v:pchip(np.arange(len(z)),v,q); s.z,s.cx,s.hw,s.ho,off=[I(v) for v in(z,cx,hw,ho,off)]; w=np.linspace(0,np.pi,23)
        for sd in(1,-1):
            bw=s.bw(sd); R=[]
            for a,c,h,t,f in zip(s.z,s.cx,s.hw,s.ho,off): x=SG(np.cos(w),.72); yy=SG(np.sin(w),.62); q=ss(.80,.62,np.abs(x)); top=t-f*.020*q; R.append(np.concatenate([np.stack([(c+h*x)*sd,top*yy,np.full(23,a)],1),np.stack([(c-h*np.linspace(1,-1,9)[1:-1])*sd,np.zeros(7),np.full(7,a)],1)]))
            L.loft(np.array(R),far,mat,bw); S=[]
            for a,c,h in zip(s.z,s.cx,s.hw): b=-HOCH+.0068*np.exp(-((a+.012)/(.016+absatz))**2); x=np.array([1,1,.9,0,-.9,-1,-1,-.9,0,.9]); yy=np.array([.003,b*.6,b,b,b,b*.6,.003,.006,.006,.006]); S.append(np.stack([(c+(h+.0024)*x)*sd,yy,np.full(10,a*1.025)],1))
            L.loft(np.array(S),sohle,LEDER,bw,line=.8)
    def bw(s,sd):
        fi,zi=[NAM.index(n+('R' if sd>0 else 'L')) for n in('foot','toe')]
        def f(P,u=None,v=None): g=ss(-.058,-.092,P[:,2]); o=np.zeros((len(P),4)); o[:,0]=1-g; o[:,1]=g; return np.tile([fi,zi,0,0],(len(P),1)),o
        return f
    def spann(s,z,w,o=.0012):                                     # spot on the upper leather, w 0..pi across the foot
        c,h,t=[np.interp(-np.asarray(z,float),-s.z,v) for v in(s.cx,s.hw,s.ho)]; return np.stack([c+(h+o)*SG(np.cos(w),.72),(t+o)*SG(np.sin(w),.62),np.asarray(z,float)+0*w],-1)
    def riemen(s,z0,z1,farbe,d=.0030):
        for sd in(1,-1):
            def ring(U,V): return s.spann(z0+(z1-z0)*V,.10+(np.pi-.2)*U)*[sd,1,1]
            s.L.bahn(ring,25,4,farbe,farbe,bw=s.bw(sd),dicke=d,mat=LEDER,line=.6)
def hebe(L,n,**g):
    """stand the figure on its soles and write it"""
    k=L.koll; L.parts=[(p[0]+[0,HOCH,0],)+tuple(p[1:]) for p in L.parts]; L.haar=[(P+[0,HOCH,0],T) for P,T in L.haar]; L.bones=[(a,b,c+[0,HOCH,0]) for a,b,c in L.bones]; L.kinn=L.kinn+[0,HOCH,0]; k=[[q[0],q[1],q[2]+HOCH,q[3],q[4],q[5]+HOCH,q[6],q[7]] for q in k]; L.schreib(n,dict(held=1,leib=1,koll=k,tuch=L.tuch,**g))
