"""Trees, bushes, rocks, flowers -> assets/gen/flora.bin: position, normal, colour, UV, UV2 (material, wind), index per part
Material: 0 bark 1 leaves (card from blatt.png, cell in COLOR.a) 2 rock 3 flower/stalk 4 crystal"""
import numpy as np, json, os
from netz import *
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','gen'); hx=lambda h:np.array([int(h.lstrip('#')[i:i+2],16)/255 for i in(0,2,4)]); TEILE={}
class M:
    def __init__(s): s.a=[[] for _ in range(6)]; s.n=0
    def add(s,P,T,N,C,U,m,w): n=len(P); C=np.broadcast_to(np.asarray(C,float),(n,4)); W=np.broadcast_to(np.asarray(w,float),(n,)); [s.a[i].append(x) for i,x in enumerate((P,N,C,U if U is not None else np.zeros((n,2)),np.stack([np.full(n,float(m)),W],1),np.asarray(T)+s.n))]; s.n+=n
    def fertig(s,name): P,N,C,U,V,T=[np.concatenate(x) for x in s.a]; TEILE[name]=(P,N,C,U,V,T[:,::-1])
def ast(m,Q,r0,r1,c,n=7,k=8,wurzel=0.):
    C=spline(np.array(Q,float),k); t=np.linspace(0,1,k); tg=np.gradient(C,axis=0); tg/=np.linalg.norm(tg,axis=1,keepdims=True); a=np.cross(tg,[.13,.2,.97]); a/=np.linalg.norm(a,axis=1,keepdims=True); b=np.cross(tg,a); w=np.linspace(0,2*np.pi,n,endpoint=False); r=r0+(r1-r0)*t**.8; R=r[:,None]*(1+wurzel*np.exp(-t*9)[:,None]*(1+.45*np.cos(w*3+1)[None])); N=a[:,None]*np.cos(w)[None,:,None]+b[:,None]*np.sin(w)[None,:,None]; P=(C[:,None]+N*R[...,None]).reshape(-1,3); T=grid(k,n,True); N=N.reshape(-1,3)
    if (facenormals(P,T)*N[T[:,0]]).sum()<0: T=T[:,::-1]
    m.add(P,T,N,[*c,0],np.stack([np.tile(np.arange(n)/n,k),np.repeat(t,n)*3],1),0,P[:,1]*.02)
def laub(m,ball,n,gr,feld,rng,mitte,hoch,flach=0.):
    """cards on clumps; normals point away from the clump, so light and shadow form large shapes"""
    tot=sum(b[3]**2 for b in ball)
    for x,y,z,r,sy in ball:
        k=max(3,int(n*r*r/tot)); i=np.arange(k)+.5; ph=np.arccos(1-1.86*i/k); th=np.pi*(1+5**.5)*i+rng.random()*6; d=np.stack([np.cos(th)*np.sin(ph),np.cos(ph),np.sin(th)*np.sin(ph)],1); d+=rng.normal(0,.10,d.shape); d/=np.linalg.norm(d,axis=1,keepdims=True); o=np.array([x,y,z])+d*r*[1,sy,1]*rng.uniform(.72,1.,(k,1))
        nz=d+rng.normal(0,.42,d.shape); nz/=np.linalg.norm(nz,axis=1,keepdims=True); a=np.cross(nz,[0,1,.01]); a/=np.linalg.norm(a,axis=1,keepdims=True); b=np.cross(nz,a); w=rng.uniform(0,6.28,(k,1)) if not flach else 0*rng.random((k,1)); a,b=a*np.cos(w)+b*np.sin(w),b*np.cos(w)-a*np.sin(w); g=gr*rng.uniform(.75,1.2,(k,1))*min(1.,.55+r*.3); P=np.stack([o-a*g-b*g,o+a*g-b*g,o+a*g+b*g,o-a*g+b*g],1).reshape(-1,3); U=np.tile([[0,0],[1,0],[1,1],[0,1]],(k,1)).astype(float); U=(U*.96+.02)*[.25,1]+[feld*.25,0]
        G=o-np.array(mitte); G/=np.linalg.norm(G,axis=1,keepdims=True)+1e-6; N=d*.62+G*.38+[0,.12,0]; N/=np.linalg.norm(N,axis=1,keepdims=True); T=(np.arange(k)[:,None,None]*4+np.array([[0,1,2],[0,2,3]])).reshape(-1,3); tief=np.clip((d[:,1]*.5+.5)*.65+(o[:,1]-mitte[1]+hoch)/(2*hoch)*.35,0,1); C=np.concatenate([np.repeat(tief,4)[:,None]*[1,1,1],np.full((k*4,1),feld/4+.1)],1); m.add(P,T,np.repeat(N,4,0),C,U,1,np.repeat(.25+o[:,1]*.05,4)+np.tile([.0,.1,.2,.1],k))
def baum(name,art,seed):
    rng=np.random.default_rng(seed); R=[hx('#7b5a44'),hx('#8d6a72'),hx('#8a6b4c'),hx('#6b5346')][art]
    if art==3:
        def bau(m,n,gr,l=0):
            '''Tanne: viele kurze Lagen haengender Zweige, dunkler Kern, Spitze; COLOR.g = Schneelast'''
            ast(m,[[0,-.6,0],[.06,3,.02],[0,9.7,0]],.27,.03,R,[8,5,3][l],[7,4,3][l],.9); r2=np.random.default_rng(seed); nl=[18,12,8][l]; ns_=[4,2,1][l]; H0,H1=2.35,9.35
            rad=lambda y:2.75*np.clip(1-(y-H0)/(10.1-H0),0,1)**.95+.24
            # core: a dark cone so you cannot see through
            w=np.linspace(0,2*np.pi,[10,7,5][l],endpoint=False); ky=np.array([H0-.10,H0+.10,5.4,9.5]); kr=np.array([.10,.40,.36,.08])*np.array([1,rad(H0+.5),rad(5.4),.4]); P=np.stack([np.stack([np.cos(w)*q,np.full(len(w),y),np.sin(w)*q],1) for y,q in zip(ky,kr)]).reshape(-1,3); T=grid(4,len(w),True); N=P*[1,0,1]+[0,.02,0]; N/=np.linalg.norm(N,axis=1,keepdims=True)
            if (facenormals(P,T)*N[T[:,0]]).sum()<0: T=T[:,::-1]
            m.add(P,T,N,[.085,.225,.215,0],np.zeros((len(P),2)),0,P[:,1]*.02)
            for i in range(nl):
                f=(i/(nl-1))**.80; y=H0+(H1-H0)*f; r=rad(y)*(1+.10*np.sin(i*2.4+seed)); k=max([5,4,3][l],int(round([13,9,6][l]*(.34+.66*r/2.85)))); w0=i*2.399+r2.random()*.5
                for j in range(k):
                    a=w0+(j+r2.uniform(-.22,.22))/k*6.283; d=np.array([np.cos(a),0,np.sin(a)]); q=np.array([-d[2],0,d[0]]); steil=j%2; L=r*r2.uniform(.86,1.14)*(1-.16*steil); br=L*[.36,.44,.58][l]+.10; fall=(.66+.10*f)*r2.uniform(.85,1.15)*(1+.62*steil)*(.56+.44*ss(0,.22,f)); t=np.linspace(0,1,ns_+1); hoch=(.10*np.sin(np.pi*np.minimum(1,t*1.6))-fall*t**1.15+.16*np.maximum(0,t-.72)**1.2*2.2)*L      # flat at first, then drooping, tip up again
                    C=np.array([0,y,0])+d*(L*t)[:,None]+np.array([0,1.,0])*hoch[:,None]; b=br*(1.-.18*t); dach=.46      # folded across like a roof
                    P=np.stack([C-q*b[:,None]-[0,1,0]*(b*dach)[:,None],C,C+q*b[:,None]-[0,1,0]*(b*dach)[:,None]],1).reshape(-1,3); U=np.stack([np.tile([.02,.5,.98],ns_+1)*.25+.75,np.repeat(.98-.96*t,3)],1); T=grid(ns_+1,3)
                    n_=np.stack([d*.62+[0,.52,0]+q*e*.42 for e in(-1,0,1)]); N=np.tile(n_/np.linalg.norm(n_,axis=1,keepdims=True),(ns_+1,1)); ton=r2.uniform(-.10,.10); hell=np.repeat(.16+.80*t**.8,3)*(.72+.28*f)+ton; last=(.35+.75*np.repeat(np.sin(np.pi*np.clip(t*.9+.12,0,1)),3))*np.tile([.72,1.,.72],ns_+1)*r2.uniform(.62,1.12)
                    m.add(P,T,N,np.stack([np.clip(hell,0,1),np.clip(last,0,1),np.full(len(P),f),np.full(len(P),.85)],1),U,1,np.repeat(.08+y*.028+.20*t**2,3))
            for j in range([5,3,2][l]):      # top: steep short shoots
                a=j*2.4; d=np.array([np.cos(a),0,np.sin(a)]); q=np.array([-d[2],0,d[0]]); o=np.array([0,9.05,0]); e=d*.05+np.array([0,1.35,0]); P=np.array([o-q*.27,o+q*.27,o+e+q*.10,o+e-q*.10]); m.add(P,np.array([[0,1,2],[0,2,3]]),np.tile((d*.7+[0,.5,0])/np.linalg.norm(d*.7+[0,.5,0]),(4,1)),[[.45,.5,1,.85],[.45,.5,1,.85],[1,.9,1,.85],[1,.9,1,.85]],np.array([[.755,.98],[.995,.98],[.995,.02],[.755,.02]]),1,.36)
        ns=((150,1),(80,1),(40,1))
    else:
        H=[5.2,4.0,6.0][art]*rng.uniform(.92,1.08); br=[2.7,3.0,2.1][art]; kn=np.array([rng.normal(0,.25),H*.52,rng.normal(0,.25)]); aeste=[]; ball=[(kn[0]*1.2,H+.7,kn[2]*1.2,br*.72,.80)]
        for i in range([6,7,6][art]): w=i/[6,7,6][art]*6.283+rng.normal(0,.25); l=br*rng.uniform(.62,.95); e=np.array([np.cos(w)*l,H*(.72 if art!=1 else .80)+rng.uniform(-.35,.95),np.sin(w)*l]); aeste.append(kn+(e-kn)*.80); ball.append((*(e+[0,.45,0]),br*rng.uniform(.46,.62),.72 if art!=1 else .60))
        def bau(m,n,gr,l=0):
            r2=np.random.default_rng(seed+1); ast(m,[[0,-.6,0],[kn[0]*.3,H*.25,kn[2]*.4],kn,[kn[0]*1.2,H*.98,kn[2]*1.2]],[.30,.26,.24][art],.09,R,[8,6,4][l],[8,5,3][l],.9)
            for e in aeste[:[9,9,0][l]]: ast(m,[kn*[1,.92,1],(kn+e)/2+[0,.05,0],e],.12,.035,R,[5,3][l],[4,3][l])
            laub(m,ball,n,gr,art,r2,(0,H*.86,0),br*.9)
        ns=((230,.74),(84,1.10),(30,1.75))
    for l,(n,g) in enumerate(ns): m=M(); bau(m,n,g,l); m.fertig(f'{name}_{l}')
def busch(name,seed,feld=0):
    for l,(n,g) in enumerate(((46,.42),(16,.66))): rng=np.random.default_rng(seed); m=M(); laub(m,[(0,.42,0,.62,.8),(.5,.32,.15,.45,.8),(-.42,.30,-.2,.48,.8),(.05,.30,.5,.42,.8)],n,g,feld,rng,(0,.2,0),.8); m.fertig(f'{name}_{l}')
def fels(name,seed,gr=(1,1,1),nk=26,ziel=(520,130),farbe=(1,1,1),mat=2):
    """broken block: a sphere cut by planes, soft bevels"""
    r=np.random.default_rng(seed); D=r.normal(size=(nk,3)); D/=np.linalg.norm(D,axis=1,keepdims=True); d=r.uniform(.62,.98,nk); s=np.array(gr,float)
    def f(p): q=p/s; e=(q[...,None,:]*D).sum(-1)-d; k=.045; v=k*np.log(np.exp(e/k).sum(-1)); return (v*s.min()).astype(np.float32)
    ax=[np.linspace(-1.25*g,1.25*g,44) for g in s]; g=np.stack(np.meshgrid(*ax,indexing='ij'),-1).astype(np.float32); P,T=nets(f(g),ax)
    for l,z in enumerate(ziel): Q,t,_=decimate(P,T,np.ones(len(P)),z); Q,t=compact(Q,t); fn=facenormals(Q,t); N=vnormals(Q,t); N=N*np.sign((N*Q).sum()); t=t if (fn*Q[t[:,0]]).sum()>0 else t[:,::-1]; m=M(); m.add(Q+[0,s[1]*.25,0],t,N,[*farbe,1.],None,mat,0.); m.fertig(f'{name}_{l}')
def kristall():
    for l in(0,1):
        r=np.random.default_rng(3); m=M()
        for i in range(7 if l==0 else 4):
            w=i*2.4; nb=5; h=r.uniform(.6,1.7) if i else 2.2; b=h*.16; ne=np.array([np.cos(w),0,np.sin(w)])*(.0 if i==0 else r.uniform(.35,.7)); up=np.array([0,1.,0])+ne; up/=np.linalg.norm(up); o=ne*.45; a=np.cross(up,[.3,.1,1]); a/=np.linalg.norm(a); c=np.cross(up,a); q=np.arange(nb)/nb*6.283; ri=lambda y,k:o+up*y+(a*np.cos(q)[:,None]+c*np.sin(q)[:,None])*b*k; A,B_,S=ri(-.2,.8),ri(h*.72,1.),o+up*h; V=[];
            for j in range(nb): k=(j+1)%nb; V+=[A[j],B_[j],B_[k],A[j],B_[k],A[k],B_[j],S,B_[k]]
            P=np.array(V); T=np.arange(len(P)).reshape(-1,3); fn=facenormals(P,T); g=(fn*(P[T].mean(1)-(o+up*h*.4))).sum(1)<0; T[g]=T[g][:,::-1]; fn[g]*=-1; m.add(P,T,np.repeat(fn/np.linalg.norm(fn,axis=1,keepdims=True),3,0),[1,1,1,1],None,4,0.)
        m.fertig(f'kristall_{l}')
def blume():
    for l in(0,1):
        r=np.random.default_rng(5); m=M()
        for i in range(6 if l==0 else 3):
            w=i*2.4; q=.10+.05*i; o=np.array([np.cos(w)*q,0,np.sin(w)*q]); h=r.uniform(.26,.46); k=o+[r.normal(0,.03),h,r.normal(0,.03)]; s=.006; P=np.array([o-[s,0,0],o+[s,0,0],k+[s,0,0],k-[s,0,0]]); m.add(P,np.array([[0,1,2],[0,2,3]]),np.tile([0,1.,0],(4,1)),[.36,.62,.28,0],None,3,np.array([0,0,.5,.5]))
            for z in range(2 if l==0 else 0): e=i*1.9+z*3.0; d=np.array([np.cos(e),0,np.sin(e)]); u=o+[0,h*(.25+.2*z),0]; P=np.array([u,u+d*.05+[0,.035,0]+np.array([-d[2],0,d[0]])*.014,u+d*.12+[0,.05,0],u+d*.05+[0,.035,0]-np.array([-d[2],0,d[0]])*.014]); m.add(P,np.array([[0,1,2],[0,2,3]]),np.tile([0,1.,0],(4,1)),[.42,.68,.30,0],None,3,.4)
            nk=np.array([np.cos(w)*.75,.62,np.sin(w)*.75]); nk/=np.linalg.norm(nk); ta=np.cross(nk,[0,1,0]); ta/=np.linalg.norm(ta); tb=np.cross(nk,ta); b=r.uniform(.060,.078)
            for a in range(5):
                e=a*1.2566+i; d=ta*np.cos(e)+tb*np.sin(e); n=ta*-np.sin(e)+tb*np.cos(e); q=nk*b; F=[(.10,0,.05),(.55,.40,.22),(.98,.36,.30),(1.16,.10,.26),(1.10,0,.22),(1.16,-.10,.26),(.98,-.36,.30),(.55,-.40,.22)]
                P=np.array([k+d*b*x+n*b*y+q*h2 for x,y,h2 in F]); m.add(P,np.array([[0,j,j+1] for j in range(1,7)]),np.tile([0,1.,0],(8,1)),[1,1,1,1],np.array([[y,x] for x,y,_ in F]),3,.5)
            P=np.array([k+nk*b*.20]+[k+(ta*np.cos(e)+tb*np.sin(e))*b*.27+nk*b*.13 for e in np.arange(6)*np.pi/3]); m.add(P,np.array([[0,j+1,(j+1)%6+1] for j in range(6)]),np.tile([0,1.,0],(7,1)),[.99,.80,.26,0],None,3,.5)
        m.fertig(f'blume_{l}')
def dorn(name,seed):
    rng=np.random.default_rng(seed); A=[]
    def zweig(o,d,l,r,t):
        k=o+d*l*.55+rng.normal(0,.07,3)*l; e=k+(d+rng.normal(0,.30,3)+[0,.10,0])*l*.5; A.append((o,k,e,r,t))
        if t<3:
            for _ in range(3 if t<2 else 2): q=d+rng.normal(0,.62,3)+[0,.12,0]; zweig(e if rng.random()<.6 else k,q/np.linalg.norm(q),l*.66,r*.52,t+1)
    zweig(np.array([0,-.4,0.]),np.array([.12,.98,.05]),2.6,.24,0)
    for l,(n,k,tt) in enumerate(((7,5,4),(4,3,3),(3,2,2))):
        m=M(); [ast(m,[o,q,e],r,r*.5 if t<3 else .008,hx('#4a3a44') if t<2 else hx('#5d4048'),max(3,n-t),k) for o,q,e,r,t in A if t<tt]; m.fertig(f'{name}_{l}')
def schreib():
    K={}; o=0; B=[]
    for n,(P,N,C,U,V,T) in TEILE.items(): K[n]=[len(P),len(T)]; B+=[P.astype('<f4').tobytes(),N.astype('<f4').tobytes(),C.astype('<f4').tobytes(),U.astype('<f4').tobytes(),V.astype('<f4').tobytes(),T.astype('<i4').tobytes()]
    h=json.dumps(K).encode(); open(OUT+'/flora.bin','wb').write(np.uint32(len(h)).tobytes()+h+b''.join(B)); print({k:v[1] for k,v in K.items()})
if __name__=='__main__':
    for i in(0,1): baum(f'linde{i}',0,11+i); baum(f'kirsche{i}',1,21+i); baum(f'ginkgo{i}',2,31+i); baum(f'tanne{i}',3,41+i)
    busch('busch0',5); busch('busch1',6); [fels(f'fels{i}',50+i,((1.6,1.1,1.3),(1.1,1.7,1.),(2.1,.9,1.5))[i]) for i in range(3)]; fels('stein0',61,(.5,.34,.42),18,(120,40)); fels('basalt0',71,(.8,2.4,.8),14,(260,80)); kristall(); blume(); dorn('dorn0',4); dorn('dorn1',9); schreib()
