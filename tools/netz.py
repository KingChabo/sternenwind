"""Distance fields -> meshes, and helpers"""
import numpy as np
V=lambda *a:np.array(a,np.float32)
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b+(a-b)*h-k*h*(1-h)
def smax(a,b,k): return -smin(-a,-b,k)
def ell(p,c,r):
    r=V(*r); q=(p-c)/r; k0=np.sqrt((q*q).sum(-1)); q2=q/r; return k0*(k0-1)/(np.sqrt((q2*q2).sum(-1))+1e-9)
def cone(p,a,b,ra,rb,flat=None):
    pa=p-a; ba=b-a
    if flat is not None: s=V(flat[0],1,flat[1]); pa=pa/s; ba=ba/s
    h=np.clip((pa@ba)/(ba@ba),0,1); d=pa-h[...,None]*ba; return np.sqrt((d*d).sum(-1))-(ra+(rb-ra)*h)
def box(p,c,b,r): q=np.abs(p-c)-(V(*b)-r); return np.sqrt((np.maximum(q,0)**2).sum(-1))+np.minimum(q.max(-1),0)-r
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def h3(i): return np.modf(np.abs(np.sin(i@np.array([127.1,311.7,74.7]))*43758.5453))[0]
def noise(p):
    p=np.asarray(p,np.float64); i=np.floor(p);f=p-i;f=f*f*(3-2*f);r=0
    for a in(0,1):
        for b in(0,1):
            for c in(0,1): r=r+h3(i+np.array([a,b,c]))*(f[...,0] if a else 1-f[...,0])*(f[...,1] if b else 1-f[...,1])*(f[...,2] if c else 1-f[...,2])
    return r
def axis(lo,hi,h,zones=(),g=.10):
    """sample positions, step h, finer inside zones (from,to,step) with a gentle transition"""
    P=[lo]
    while P[-1]<hi: x=P[-1]; P.append(x+min([h]+[f+g*max(a-x,x-b,0) for a,b,f in zones]))
    return np.array(P)
def mirror(P): return np.concatenate([-P[:0:-1],P])
def sample(fn,ax,B=8):
    """field on a tensor grid; blocks far away from every surface only get the value of their centre"""
    n=[len(a) for a in ax]; m=[-(-k//B) for k in n]; cen=[];rad=[]
    for a,k in zip(ax,m): i=np.arange(k)*B; j=np.minimum(i+B,len(a)-1); cen.append((a[i]+a[j])/2); rad.append((a[j]-a[i])/2)
    g=np.stack(np.meshgrid(*cen,indexing='ij'),-1).reshape(-1,3); r=np.sqrt(sum(x**2 for x in np.meshgrid(*rad,indexing='ij'))).ravel(); far=fn(g.astype(np.float32)); near=np.zeros(len(g),bool)
    for v in far.values(): near|=np.abs(v)<r*1.7+.008
    I=np.argwhere(np.repeat(np.repeat(np.repeat(near.reshape(m),B,0),B,1),B,2)[:n[0],:n[1],:n[2]]); D={}
    for k,v in far.items(): D[k]=np.repeat(np.repeat(np.repeat(v.reshape(m).astype(np.float32),B,0),B,1),B,2)[:n[0],:n[1],:n[2]].copy()
    def block(i):               # numpy releases the lock: four blocks at once
        J=I[i:i+60000]; return J,fn(np.stack([ax[c][J[:,c]] for c in range(3)],-1).astype(np.float32))
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(4) as ex:
        for J,r in ex.map(block,range(0,len(I),60000)):
            for k,v in r.items(): D[k][tuple(J.T)]=v
    return D
def nets(D,ax):
    n=np.array(D.shape);S=D<0;c=[(i,j,k) for i in(0,1) for j in(0,1) for k in(0,1)];sl=lambda A,o:A[o[0]:n[0]-1+o[0],o[1]:n[1]-1+o[1],o[2]:n[2]-1+o[2]]
    cnt=sum(sl(S,o).astype(np.int8) for o in c);act=(cnt>0)&(cnt<8);I=np.argwhere(act);idx=-np.ones(act.shape,np.int64);idx[act]=np.arange(len(I));acc=np.zeros((len(I),3));w=np.zeros(len(I))
    for a in range(8):
        for b in range(a+1,8):
            if sum(abs(c[a][m]-c[b][m]) for m in range(3))!=1: continue
            da=D[tuple((I+c[a]).T)];db=D[tuple((I+c[b]).T)];m=(da<0)!=(db<0);t=np.where(m,da/np.where(m,da-db,1),0);acc+=np.where(m[:,None],np.array(c[a])+t[:,None]*(np.array(c[b])-np.array(c[a])),0);w+=m
    f=acc/np.maximum(w,1)[:,None];P=np.stack([ax[i][I[:,i]]*(1-f[:,i])+ax[i][I[:,i]+1]*f[:,i] for i in range(3)],-1);T=[]
    for q in range(3):
        u,v=(q+1)%3,(q+2)%3;e=np.zeros(3,int);e[q]=1;A=S[:-1,:-1,:-1];B=S[tuple(slice(e[i],n[i]-1+e[i]) for i in range(3))];K=np.argwhere(A!=B);K=K[(K[:,u]>0)&(K[:,v]>0)];eu=np.eye(3,dtype=int)[u];ev=np.eye(3,dtype=int)[v]
        Q=np.stack([idx[tuple((K-a).T)] for a in(eu+ev,ev,0*ev,eu)],-1);fl=A[tuple(K.T)];Q=np.where(fl[:,None],Q,Q[:,::-1]);T+=[Q[:,[0,1,2]],Q[:,[0,2,3]]]
    return P,np.concatenate(T)
def compact(P,T,*X):
    u=np.unique(T);m=-np.ones(len(P),int);m[u]=np.arange(len(u));return (P[u],m[T])+tuple(x[u] for x in X)
def facenormals(P,T): return np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]])
def lowest(n,V_,val): r=np.full(n,np.inf); np.minimum.at(r,V_,val); return r
def decimate(P,T,imp,target,A=None,loose=None):
    """quadric edge collapse, many independent edges per round. imp = how much an error of one metre counts at a vertex; A = attribute averaged along (normals); loose = vertices whose topology may change (hair)"""
    P=P.astype(np.float64).copy();T=T.copy();n=len(P);imp=imp.astype(np.float64).copy();A=None if A is None else A.astype(np.float64).copy()
    fn=facenormals(P,T);ar=np.linalg.norm(fn,axis=1)/2;u=fn/(2*ar[:,None]+1e-30);Qa=np.zeros((n,3,3));Qb=np.zeros((n,3));Qc=np.zeros(n);wa=np.zeros(n)
    def add(v,nn,d,w):
        np.add.at(Qa,v,(w[:,None,None]*nn[:,:,None]*nn[:,None,:]));np.add.at(Qb,v,w[:,None]*nn*d[:,None]);np.add.at(Qc,v,w*d*d)
    d=-(u*P[T[:,0]]).sum(1)
    for i in range(3): add(T[:,i],u,d,ar);np.add.at(wa,T[:,i],ar)
    if A is not None: A*=wa[:,None]
    def edges(T):
        e=np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]);e.sort(1);k,i,c=np.unique(e[:,0]*n+e[:,1],return_inverse=True,return_counts=True);return k,np.stack([k//n,k%n],1),c,i
    k,E,c,inv=edges(T);b=np.flatnonzero(c[inv]==1);f=b%len(T);e=E[inv[b]]                                                    # open borders keep their line
    if len(b): t=P[e[:,1]]-P[e[:,0]];bn=np.cross(t,u[f]);L=np.linalg.norm(t,axis=1);bn/=np.linalg.norm(bn,axis=1,keepdims=True)+1e-30;[add(e[:,i],bn,-(bn*P[e[:,0]]).sum(1),L*L*1.) for i in(0,1)]
    loose=np.zeros(n,bool) if loose is None else loose;ban=np.zeros(0,np.int64);stall=0;lax=False
    while len(T)>target and stall<40:
        k,E,c,_=edges(T);a,b=E.T;border=np.zeros(n,bool);border[E[c==1].ravel()]=True
        M=Qa[a]+Qa[b];B=Qb[a]+Qb[b];mid=(P[a]+P[b])/2;ln=np.linalg.norm(P[a]-P[b],axis=1);tr=np.trace(M,axis1=1,axis2=2)*2e-3+1e-14
        p=np.linalg.solve(M+tr[:,None,None]*np.eye(3),(tr[:,None]*mid-B)[...,None])[...,0];bad=np.linalg.norm(p-mid,axis=1)>ln*.9;p[bad]=mid[bad]
        cost=(np.einsum('ei,eij,ej->e',p,M,p)+2*(B*p).sum(1)+Qc[a]+Qc[b]).clip(0)+(wa[a]+wa[b])*ln*ln*4e-4;cost*=np.maximum(imp[a],imp[b])**2
        cost[((c>2)|((c==2)&border[a]&border[b]))&~loose[a]]=np.inf;cost[np.isin(k,ban)]=np.inf;ok=np.isfinite(cost)
        if not ok.any() or stall>15:
            if lax: break
            lax=True;stall=0;ban=ban[:0];continue
        need=(len(T)-target)//2+1;at=min(max(need*2,int(ok.sum()*(.12+.1*stall))),ok.sum()-1);lim=np.partition(cost[ok],at)[at]
        rk=np.empty(len(k));o=np.argsort(cost);rk[o]=np.arange(len(k));v1=lowest(n,E.ravel(),np.repeat(rk,2));v2=v1.copy();np.minimum.at(v2,a,v1[b]);np.minimum.at(v2,b,v1[a]);s=np.flatnonzero((rk==v2[a])&(rk==v2[b])&(cost<=lim))
        s=s[np.argsort(cost[s])][:need]
        own=np.full(n,-1);own[a[s]]=np.arange(len(s));own[b[s]]=np.arange(len(s));t=np.flatnonzero((own[T]>=0).any(1));tt=T[t];w=own[tt].max(1);inside=(own[tt]>=0).sum(1)
        q=P[tt].copy();h=own[tt]>=0;q[h]=p[s][own[tt][h]];o1=facenormals(P,tt);n1=np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]);l0=np.linalg.norm(o1,axis=1);l1=np.linalg.norm(n1,axis=1);sq=sum(((q[:,i]-q[:,(i+1)%3])**2).sum(1) for i in range(3))
        z0=sum(((P[tt[:,i]]-P[tt[:,(i+1)%3]])**2).sum(1) for i in range(3));fl=(inside==1)&(((o1*n1).sum(1)<(-.3 if lax else .25)*l0*l1)|((l1/sq<(.01 if lax else .06))&(l1/sq<.8*l0/z0)));rej=np.zeros(len(s),bool);rej[w[fl]]=True
        nb=np.concatenate([np.stack([own[E[:,0]],E[:,1]],1)[own[E[:,0]]>=0],np.stack([own[E[:,1]],E[:,0]],1)[own[E[:,1]]>=0]]);nb=nb[own[nb[:,1]]!=nb[:,0]]   # link condition: no pinching
        uq,ct=np.unique(nb[:,0]*n+nb[:,1],return_counts=True);cm=np.bincount((uq[ct>1]//n).astype(int),minlength=len(s));rej|=(cm!=c[s])&~loose[a[s]]
        ban=np.concatenate([ban[-200000:],k[s[rej]]]);g=s[~rej];stall=stall+1 if len(g)==0 else 0
        if len(g)==0: continue
        A_,B_=a[g],b[g];P[A_]=p[g];Qa[A_]+=Qa[B_];Qb[A_]+=Qb[B_];Qc[A_]+=Qc[B_];wa[A_]+=wa[B_];imp[A_]=np.maximum(imp[A_],imp[B_])
        if A is not None: A[A_]+=A[B_]
        r=np.arange(n);r[B_]=A_;T=r[T];T=T[(T[:,0]!=T[:,1])&(T[:,1]!=T[:,2])&(T[:,2]!=T[:,0])]
        if loose.any(): st=np.sort(T,1);_,i,ct=np.unique((st[:,0]*n+st[:,1])*n+st[:,2],return_index=True,return_counts=True);T=T[np.sort(i[ct==1])] if (ct>1).any() else T
    if A is not None: A/=np.linalg.norm(A,axis=1,keepdims=True)+1e-30
    return P,T,A

def gradn(f,P,e=.0008):
    N=np.stack([f((P+np.eye(3)[i]*e).astype(np.float32))-f((P-np.eye(3)[i]*e).astype(np.float32)) for i in range(3)],-1); return N/(np.linalg.norm(N,axis=1,keepdims=True)+1e-9)
def vnormals(P,T):
    n=facenormals(P,T); N=np.zeros_like(P); [np.add.at(N,T[:,i],n) for i in range(3)]; return N/(np.linalg.norm(N,axis=1,keepdims=True)+1e-12)
def weld(P,eps=1e-5):
    k=np.round(P/eps).astype(np.int64); _,i,inv=np.unique(k,axis=0,return_index=True,return_inverse=True); return i,inv.ravel()
def hull(P,T):
    """smooth normals across duplicate points, for the outline"""
    _,inv=weld(P); n=facenormals(P,T); l=np.linalg.norm(n,axis=1,keepdims=True)+1e-20; N=np.zeros((inv.max()+1,3))
    for i in range(3):
        a=P[T[:,(i+1)%3]]-P[T[:,i]]; b=P[T[:,(i+2)%3]]-P[T[:,i]]; w=np.arccos(np.clip((a*b).sum(1)/(np.linalg.norm(a,axis=1)*np.linalg.norm(b,axis=1)+1e-20),-1,1)); np.add.at(N,inv[T[:,i]],n/l*w[:,None])
    N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-12; return N[inv]
def grid(a,b,wrap=False):
    """triangles of a grid a x b (rows x columns)"""
    i,j=np.meshgrid(np.arange(a-1),np.arange(b if wrap else b-1),indexing='ij'); i=i.ravel(); j=j.ravel(); k=(j+1)%b; q=i*b
    return np.concatenate([np.stack([q+j,q+k,q+b+j],1),np.stack([q+k,q+b+k,q+b+j],1)])
def spline(P,n):
    """Catmull-Rom through P, n points evenly spaced in the parameter"""
    P=np.asarray(P,float); Q=np.concatenate([[2*P[0]-P[1]],P,[2*P[-1]-P[-2]]]); t=np.linspace(0,len(P)-1-1e-9,n); i=t.astype(int); f=(t-i)[:,None]; a,b,c,d=Q[i],Q[i+1],Q[i+2],Q[i+3]
    return .5*((2*b)+(-a+c)*f+(2*a-5*b+4*c-d)*f*f+(-a+3*b-3*c+d)*f**3)
def pchip(x,y,q):
    x=np.asarray(x,float); y=np.asarray(y,float); h=np.diff(x); d=np.diff(y)/h; m=np.zeros_like(y); m[0]=d[0]; m[-1]=d[-1]
    s=d[:-1]*d[1:]>0; w1=2*h[1:]+h[:-1]; w2=h[1:]+2*h[:-1]; m[1:-1][s]=((w1+w2)[s])/(w1[s]/d[:-1][s]+w2[s]/d[1:][s])
    i=np.clip(np.searchsorted(x,q,side='right')-1,0,len(x)-2); t=(q-x[i])/h[i]; return (1+2*t)*(1-t)**2*y[i]+t*(1-t)**2*h[i]*m[i]+t*t*(3-2*t)*y[i+1]+t*t*(t-1)*h[i]*m[i+1]
def surfaces(fn,ax,h,nur=None):
    """one closed surface per region, hidden triangles removed -> [(P,T,region)]"""
    D=sample(fn,ax); out=[]
    for k in D:
        if nur is not None and k not in nur: continue
        P,T=nets(D[k],ax)
        if len(P)==0: continue
        a=fn(P.astype(np.float32)); o=[a[m] for m in a if m!=k]
        if o: hid=np.min(o,0)<-.0017; T=T[~hid[T].all(1)]
        if len(T): P,T=compact(P,T); out.append((P,T,np.full(len(P),k)))
    return out

def png(pfad,a):
    """write a picture without PIL: grey (h,w) or (h,w,3|4), uint8"""
    import zlib,struct; h,w=a.shape[:2]; c=1 if a.ndim==2 else a.shape[2]; ch=lambda t,d:struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d)); open(pfad,'wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',w,h,8,{1:0,3:2,4:6}[c],0,0,0))+ch(b'IDAT',zlib.compress(np.concatenate([np.zeros((h,1),np.uint8),a.reshape(h,-1)],1).tobytes(),4))+ch(b'IEND',b''))
