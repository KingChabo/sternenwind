"""Buildings, ruins, treasures, puzzle parts -> assets/gen/bauten.bin (read by scripts/bauten.gd, patterns in the shader bau.gdshader)
Material (UV2.x): 0 plaster 1 wood 2 tiles 3 masonry 4 metal 5 cloth 6 glowing 7 smooth 8 rock 9 window 10 grass. UV in metres per face. UV2.y: 1 = moves in the wind"""
import numpy as np, json, os
from scipy.spatial import ConvexHull
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','gen'); hx=lambda h:np.array([int(h.lstrip('#')[i:i+2],16)/255 for i in(0,2,4)]); A={}
PUTZ,HOLZ,ZIEGEL,MAUER,METALL,STOFF,GLUEH,GLATT,FELS,FENSTER,GRAS,MOSAIK=range(12); up=np.array([0,1.,0])
def rot(y=0,x=0,z=0): from scipy.spatial.transform import Rotation as R; return R.from_euler('yxz',(y,x,z),degrees=True).as_matrix()
class B:
    def __init__(s): s.v=[]; s.M=np.eye(3); s.o=np.zeros(3)
    def an(s,o=(0,0,0),y=0,x=0,z=0): s.o=np.array(o,float); s.M=rot(y,x,z); return s
    def tri(s,P,c,mat,N=None,uv=None,w=0.):
        """P (n,3,3) triangles, counter-clockwise"""
        P=np.asarray(P,float)@s.M.T+s.o; n=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]); l=np.linalg.norm(n,axis=1); k=l>1e-9; P,n,l=P[k],n[k],l[k]; n/=l[:,None]; m=len(P)
        if uv is None:
            u=np.cross(up,n); lu=np.linalg.norm(u,axis=1,keepdims=True); u=np.where(lu>.05,u/np.maximum(lu,1e-9),[1.,0,0]); v=np.cross(n,u); uv=np.stack([(P*u[:,None]).sum(-1),(P*v[:,None]).sum(-1)],-1)
        else: uv=np.asarray(uv,float)[k]
        NN=np.repeat(n[:,None],3,1) if N is None else (np.asarray(N,float)[k]@s.M.T); C=hx(c) if isinstance(c,str) else np.asarray(c,float); C=np.broadcast_to(C,(len(k),3,3) if C.ndim>1 else (3,)); C=C[k] if C.ndim>1 else np.broadcast_to(C,(m,3,3)); W=np.broadcast_to(np.asarray(w,float),(len(k),3))[k]
        s.v.append(np.concatenate([P,NN,C,uv,np.full((m,3,1),float(mat)),W[...,None]],-1).reshape(-1,13)); return s
    def flaeche(s,Q,c,mat,**k): Q=np.asarray(Q,float); return s.tri(np.stack([np.stack([Q[0],Q[i],Q[i+1]]) for i in range(1,len(Q)-1)]),c,mat,**k)
    def huelle(s,P,c,mat,c2=None):
        P=np.asarray(P,float); T=P[ConvexHull(P).simplices]; n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); f=(n*(T.mean(1)-P.mean(0))).sum(1)<0; T[f]=T[f][:,::-1]
        if c2: t=((T[...,1]-P[:,1].min())/(np.ptp(P[:,1])+1e-9))[...,None]; c=hx(c)*(1-t)+hx(c2)*t
        return s.tri(T,c,mat)
    def box(s,o,g,c,mat,fase=.0,keil=1.,dreh=None,wackel=0.,seed=0,c2=None):
        """o = middle of the underside, g = width, height, depth"""
        g=np.array(g,float); f=min(fase,g.min()*.45); r=np.random.default_rng(seed); L=[]
        for a in(-1,1):
            for b in(0,1):
                for d in(-1,1):
                    k=keil if b else 1.
                    for q in range(3) if f>0 else (9,): e=np.array([f,f,f]); e[q if q<9 else 0]=0; e=e if q<9 else e*0; L.append([a*(g[0]/2-e[0])*k,(e[1] if b==0 else g[1]-e[1]),d*(g[2]/2-e[2])*k])
        L=np.array(L)+(r.normal(0,wackel,(len(L),3)) if wackel else 0); L=L@(rot(*dreh).T if dreh is not None else np.eye(3))+np.array(o,float); return s.huelle(L,c,mat,c2)
    def balken(s,a,b,w,h,c,mat=HOLZ,fase=.02):
        a,b=np.array(a,float),np.array(b,float); d=b-a; l=np.linalg.norm(d); d/=l; e=np.cross(d,up if abs(d[1])<.95 else [0,0,1.]); e/=np.linalg.norm(e); n=np.cross(e,d); f=min(fase,w*.3,h*.3); P=[a+d*l*t+e*x+n*y for t in(0,1) for x,y in((w/2,h/2-f),(w/2-f,h/2),(-w/2+f,h/2),(-w/2,h/2-f),(-w/2,-h/2+f),(-w/2+f,-h/2),(w/2-f,-h/2),(w/2,-h/2+f))]; return s.huelle(P,c,mat)
    def dreh_(s,prof,n,c,mat,o=(0,0,0),glatt=True,w0=0.,c2=None,sx=1.,bogen=360.):
        """body of revolution from (radius, height), bottom to top"""
        p=np.array(prof,float); m=n if bogen==360. else n; w=np.radians(w0)+np.radians(bogen)*np.arange(n+1)/n; cs,sn=np.cos(w),np.sin(w); R=np.stack([p[:,0,None]*cs*sx,np.repeat(p[:,1,None],n+1,1),p[:,0,None]*sn],-1)+np.array(o,float); dr,dy=np.gradient(p[:,0]),np.gradient(p[:,1]); L=np.concatenate([[0],np.cumsum(np.hypot(np.diff(p[:,0]),np.diff(p[:,1])))]); T=[];NN=[];U=[];rm=p[:,0].max(); K=[]
        for i in range(len(p)-1):
            e=p[i+1]-p[i]; nr,ny=e[1],-e[0]; q=np.hypot(nr,ny)+1e-9; N_=np.stack([nr/q*cs,np.full(n+1,ny/q),nr/q*sn],-1)
            for j in range(n):
                a,b,c_,d=R[i,j],R[i,j+1],R[i+1,j+1],R[i+1,j]; T+=[(a,d,c_),(a,c_,b)]; NN+=[(N_[j],N_[j],N_[j+1]),(N_[j],N_[j+1],N_[j+1])]; u=lambda jj,ii:(np.radians(bogen)*jj/n*rm,L[ii]); U+=[(u(j,i),u(j,i+1),u(j+1,i+1)),(u(j,i),u(j+1,i+1),u(j+1,i))]; t0,t1=[(p[k,1]-p[:,1].min())/(np.ptp(p[:,1])+1e-9) for k in(i,i+1)]; K+=[(t0,t1,t1),(t0,t1,t0)]
        col=c if c2 is None else hx(c)*(1-np.array(K)[...,None])+hx(c2)*np.array(K)[...,None]; return s.tri(np.array(T),col,mat,N=np.array(NN) if glatt else None,uv=np.array(U))
    def giebel(s,w,d,h,y,c,ue=.55,schwung=.35,dick=.16,wand='#efe4cf',first='#6a4a34',n=7):
        """gable roof along z: curved faces, plastered gables"""
        t=np.linspace(0,1,n); W=w/2+ue; k=h/(w/2); X=W*(1-t); Y=y+h*(t)**(1+schwung)*1.0-(ue*k*.55)*(1-t)**2+0*t; Z=d/2+ue
        for sx in(1,-1):
            for i in range(n-1):
                a,b=np.array([sx*X[i],Y[i]]),np.array([sx*X[i+1],Y[i+1]]); q=[(a[0],a[1],Z),(a[0],a[1],-Z),(b[0],b[1],-Z),(b[0],b[1],Z)]; q=q if sx>0 else q[::-1]; q=np.array(q); s.flaeche(q,c,ZIEGEL); s.flaeche(q[::-1]-[0,dick,0],'#7a5a44',HOLZ)
                for z,o in((Z,1),(-Z,-1)): e=np.array([(a[0],a[1]+.05,z),(b[0],b[1]+.05,z),(b[0],b[1]-dick-.06,z),(a[0],a[1]-dick-.06,z)]); s.flaeche(e if sx*o<0 else e[::-1],first,HOLZ); z2=z-o*.14; e2=e-[0,0,o*.14]; s.flaeche(e2[::-1] if sx*o<0 else e2,first,HOLZ); s.flaeche([(a[0],a[1]+.05,z),(b[0],b[1]+.05,z),(b[0],b[1]+.05,z2),(a[0],a[1]+.05,z2)][::(1 if sx*o>0 else -1)],first,HOLZ)
            e=[(sx*X[0],Y[0],-Z),(sx*X[0],Y[0],Z),(sx*X[0],Y[0]-dick,Z),(sx*X[0],Y[0]-dick,-Z)]; s.flaeche(e if sx<0 else e[::-1],first,HOLZ)
        s.balken((0,Y[-1]+.03,-Z-.12),(0,Y[-1]+.03,Z+.12),.26,.22,first)
        for o in(1,-1):
            xs=np.linspace(-w/2,w/2,13); yy=np.interp(np.abs(xs),X[::-1],Y[::-1])-dick*.5; Q=[(-w/2,y-.3,o*d/2),(w/2,y-.3,o*d/2)]+[(x,b,o*d/2) for x,b in zip(xs[::-1],yy[::-1])]; Q=Q if o>0 else Q[::-1]; c0=np.array([0,y,o*d/2]); s.tri(np.stack([np.stack([c0,np.array(Q[i]),np.array(Q[(i+1)%len(Q)])]) for i in range(len(Q))]),wand,PUTZ)
    def zeltdach(s,n,R,h,y,c,lift=.5,oben=.0,w0=0.,m=8,dick=.14,rand='#b5483c',grat='#d8b062',k=6):
        """curved roof with n corners and raised tips"""
        t=np.linspace(0,1,m); a=np.radians(w0)+2*np.pi*np.arange(n*k+1)/(n*k); f=np.abs(((np.arange(n*k+1)/k)%1)-.5)*2; apo=np.cos(np.pi/n)/np.cos((1-f)*np.pi/n*1.) if n<12 else np.ones_like(f); G=[]
        for q in t: r=(R+(oben-R)*q)*apo*(1+.06*(1-q)*f**4); G.append(np.stack([np.cos(a)*r,y+h*q**1.55+lift*(1-q)**3*f**3,np.sin(a)*r],-1))
        G=np.array(G)
        for i in range(m-1):
            for j in range(n*k): q=np.array([G[i,j+1],G[i,j],G[i+1,j],G[i+1,j+1]]); s.flaeche(q,c,ZIEGEL); s.flaeche(q[::-1]-[0,dick,0],rand,HOLZ)
        for j in range(n*k): a_,b_=G[0,j],G[0,j+1]; s.flaeche([b_,a_,a_-[0,dick,0],b_-[0,dick,0]][::-1],grat,GLATT); s.flaeche([b_,a_,a_-[0,dick,0],b_-[0,dick,0]],grat,GLATT)
        if n<12:
            for e in range(n): [s.balken(G[i,e*k]+[0,.03,0],G[i+1,e*k]+[0,.03,0],.15,.15,grat,GLATT) for i in range(m-1)]
    def fenster(s,o,w,h,y=0.,rahmen='#6a4630',laden=None):
        """facing +Z in local space; y = rotation"""
        M,O=s.M,s.o; s.o=O+M@np.array(o,float); s.M=M@rot(y); s.box((0,0,.02),(w,h,.06),'#ffd98a',FENSTER); [s.box((x,-.05,.05),(.09,h+.10,.12),rahmen,HOLZ) for x in(-w/2,w/2)]; [s.box((0,yy,.05),(w+.16,.09,.13),rahmen,HOLZ) for yy in(-.06,h)]; s.box((0,0,.05),(.05,h,.08),rahmen,HOLZ); s.box((0,h*.55,.05),(w,.05,.08),rahmen,HOLZ)
        if laden: [s.box((x*(w/2+w*.27),0,.04),(w*.45,h,.05),laden,HOLZ,dreh=(x*8,0,0)) for x in(-1,1)]
        s.M,s.o=M,O; return s
    def fertig(s,n,teile=None): A[n]=np.concatenate(s.v); return s
r0=np.random.default_rng(1); H1,H2,H3='#6e4a34','#8a6040','#4e3528'; W1='#f1e7d3'; ST='#b9b4ac'; ST2='#9a968f'; GO='#dcb263'
def blumen(b,o,w,saat=0,y=0):
    M,O=b.M,b.o; b.o=O+M@np.array(o,float); b.M=M@rot(y); b.box((0,-.22,.16),(w,.22,.26),H2,HOLZ); r=np.random.default_rng(saat); [b.box((x,-.02+r.uniform(0,.06),.16+r.uniform(-.06,.08)),(.16,.15,.16),c,GLATT,.05,dreh=(r.uniform(0,90),0,0)) for x,c in zip(np.linspace(-w/2+.08,w/2-.08,7),['#6fae4c','#f2a0b8','#5c9a44','#ffe08a','#6fae4c','#f4f0ff','#f2a0b8'])]; b.M,b.o=M,O
def haus(n,w,d,h,dach,wand=W1,etage=1,seed=0,anbau=False,laden='#4c8a94'):
    b=B(); r=np.random.default_rng(seed); b.box((0,-1.2,0),(w+.3,1.75,d+.3),ST,MAUER,.08); y=.5
    for e in range(etage):
        k=.35*e; ww,dd=w+k*2,d+k*2; b.box((0,y,0),(ww,h,dd),wand,PUTZ); 
        if e: b.box((0,y-.16,0),(ww+.16,.22,dd+.16),H1,HOLZ,.03)
        for x in(-1,1):
            for z in(-1,1): b.box((x*ww/2,y,z*dd/2),(.26,h,.26),H1,HOLZ,.03)
        for z in(-1,1):
            b.box((0,y+h-.22,z*dd/2),(ww+.2,.22,.16),H1,HOLZ,.02); nx=max(2,int(ww/2.0)); xs=np.linspace(-ww/2,ww/2,nx+1)
            for i in range(nx):
                x=(xs[i]+xs[i+1])/2; b.box((xs[i],y,z*(dd/2+.02)),(.17,h,.12),H1,HOLZ) if i else 0; tuer=e==0 and z>0 and i==nx//2
                if tuer: b.box((x,y,dd/2+.04),(1.25,2.25,.16),H3,HOLZ,.03); b.box((x,y,dd/2+.09),(1.0,2.08,.12),'#8a5a3a',HOLZ); b.box((x+.34,y+1.,dd/2+.17),(.09,.09,.06),GO,METALL); b.box((x,-.05,dd/2+.65),(1.9,.32,1.1),ST,MAUER,.05); b.box((x,.27,dd/2+.40),(1.5,.24,.6),ST,MAUER,.04); b.giebel_klein((x,y+2.35,dd/2+.45),1.7,.95,dach)
                else:
                    b.fenster((x,y+h*.34,z*dd/2),min(.95,(xs[i+1]-xs[i])*.5),1.05,0 if z>0 else 180,laden=laden if r.random()<.8 else None)
                    if z>0 and r.random()<.75: blumen(b,(x,y+h*.30,dd/2),1.0,seed+i)
                if not tuer and r.random()<.6: s_=1 if r.random()<.5 else -1; b.balken((xs[i]+.08,y+.1,z*(dd/2+.02)),(xs[i+1]-.08,y+h*.28,z*(dd/2+.02)),.12,.10,H1)
        for x in(-1,1):
            b.box((x*ww/2,y+h-.22,0),(.16,.22,dd+.2),H1,HOLZ,.02); [b.fenster((x*ww/2,y+h*.34,z),.85,1.05,90*x,laden=laden) for z in np.linspace(-dd/2,dd/2,2*max(1,int(dd/3.4))+1)[1::2]]; b.box((x*(ww/2+.02),y,0),(.12,h,.17),H1,HOLZ)
        y+=h
    b.giebel(ww,dd,w*.62,y,dach,wand=wand); fh=y+w*.62
    for z in(1,-1): b.fenster((0,y+.35,z*dd/2),.8,.9,0 if z>0 else 180); b.balken((-ww/2,y,z*(dd/2+.03)),(0,fh-.5,z*(dd/2+.03)),.16,.12,H1); b.balken((ww/2,y,z*(dd/2+.03)),(0,fh-.5,z*(dd/2+.03)),.16,.12,H1)
    b.box((ww*.27,y+.4,-dd*.22),(.85,w*.62+.5,.85),ST,MAUER,.05); b.box((ww*.27,y+w*.62+.85,-dd*.22),(1.05,.18,1.05),ST2,MAUER,.04); b.balken((0,fh+.1,dd/2+.35),(0,fh+1.0,dd/2+.35),.06,.06,GO,METALL)
    if anbau: b.an((w*.5+1.3,0,-d*.1)); b.box((0,-1.2,0),(2.8,1.6,d*.62),ST,MAUER,.06); b.box((0,.4,0),(2.6,2.1,d*.58),wand,PUTZ); b.fenster((0,1.1,d*.29),.8,.9,laden=laden); b.giebel(2.6,d*.58,1.2,2.5,dach,ue=.35,wand=wand); b.an()
    b.fertig(n)
def giebel_klein(b,o,w,d,c): M,O=b.M,b.o; b.o=O+M@np.array(o,float); b.giebel(w,d,.65,0,c,ue=.16,dick=.09,n=4); [b.balken((x*w*.42,.02,.2),(x*w*.42,-.75,-.38),.1,.1,H1) for x in(-1,1)]; b.M,b.o=M,O
B.giebel_klein=giebel_klein
haus('haus0',6.4,5.2,2.8,'#3f8296',seed=1,etage=2); haus('haus1',7.6,5.6,2.9,'#c9694c',seed=2,anbau=True); haus('haus2',5.6,5.0,2.7,'#5a68ae',seed=3,etage=2,laden='#c26a4c'); haus('halle',10.5,7.6,3.4,'#3f8296',seed=5,etage=2,anbau=True)
b=B(); b.dreh_([(4.0,-1.5),(4.0,.8),(3.7,1.0),(2.55,9.4)],16,W1,PUTZ); b.dreh_([(4.15,-1.5),(4.15,1.6),(3.75,1.75)],16,ST,MAUER); b.dreh_([(3.35,4.7),(3.42,4.7),(3.36,5.0),(3.2,5.0)],16,H1,HOLZ); b.dreh_([(2.75,9.3),(2.85,9.3),(2.8,9.65),(2.6,9.65)],16,H1,HOLZ); b.zeltdach(16,3.5,3.4,9.6,'#c9694c',lift=0,rand=H1); b.box((0,0,3.72),(1.5,2.5,.3),H3,HOLZ,.03,dreh=(0,-6,0)); b.box((0,0,3.85),(1.15,2.25,.2),'#8a5a3a',HOLZ,dreh=(0,-6,0)); [b.fenster((np.sin(a)*q,yy,np.cos(a)*q),.8,1.1,np.degrees(a)) for a,yy,q in((.0,5.7,3.18),(1.6,3.0,3.45),(-1.6,3.0,3.45),(3.1,5.8,3.18),(2.2,2.8,3.5))]; b.balken((0,8.7,1.6),(0,8.7,3.9),.4,.4,H1); b.fertig('muehle')
b=B()
for i in range(4):
    b.an(z=i*90+12); b.balken((0,.2,0),(0,6.2,0),.2,.16,H1); b.flaeche([(.12,1.2,.02),(1.35,1.3,.12),(1.35,6.0,.12),(.12,6.0,.02)],'#f6f0e2',STOFF); b.flaeche([(.12,1.2,.0),(1.35,1.3,.10),(1.35,6.0,.10),(.12,6.0,.0)][::-1],'#e6dcc8',STOFF); [b.balken((0,y,.06),(1.42,y+.06,.13),.07,.06,H2) for y in np.linspace(1.3,6,7)]; b.balken((1.38,1.2,.12),(1.38,6.1,.12),.08,.07,H2)
b.an(); b.dreh_([(.0,0),(.42,.0),(.42,.0)],10,H3,HOLZ); b.box((0,-.38,.0),(.76,.76,.5),H3,HOLZ,.12); b.box((0,-.2,.28),(.4,.4,.2),GO,METALL,.1); b.fertig('fluegel')
b=B(); b.dreh_([(1.5,-.6),(1.5,.75),(1.62,.75),(1.62,.95),(1.2,.95),(1.2,.3)],14,ST,MAUER,glatt=False); b.dreh_([(1.21,.45),(0,.45)],14,'#5fc4d8',GLATT); [b.box((x*1.32,.9,0),(.18,1.9,.18),H1,HOLZ,.02) for x in(-1,1)]; b.balken((-1.4,2.35,0),(1.4,2.35,0),.14,.14,H1); b.giebel(2.2,2.0,.85,2.75,'#3f8296',ue=.35,wand=H2,n=5); b.balken((0,2.3,0),(0,1.35,0),.03,.03,'#d8c8a0'); b.dreh_([(.17,1.0),(.21,1.32),(.18,1.32),(.15,1.05)],8,H2,HOLZ); b.fertig('brunnen')
for k,(c1,c2) in enumerate((('#e8f0f2','#4c96a6'),('#fff2dc','#d9704c'),('#f6efff','#7a6ac0'))):
    b=B(); [b.box((x,0,z),(.12,2.35 if z>0 else 2.85,.12),H1,HOLZ) for x in(-1.5,1.5) for z in(-.9,.9)]; b.box((0,.75,.62),(3.2,.10,.9),H2,HOLZ); b.box((0,0,.95),(3.1,.75,.08),H2,HOLZ); n=10
    for i in range(n):
        x0,x1=-1.75+3.5*i/n,-1.75+3.5*(i+1)/n; c=c1 if i%2 else c2; Q=[(x0,2.30,1.35),(x1,2.30,1.35),(x1,2.95,-1.05),(x0,2.95,-1.05)]; b.flaeche(Q,c,STOFF); b.flaeche(np.array(Q)[::-1]-[0,.03,0],c,STOFF); xm=(x0+x1)/2; b.tri([[(x0,2.30,1.35),(xm,2.02,1.37),(x1,2.30,1.35)]],c,STOFF); b.tri([[(x0,2.30,1.34),(x1,2.30,1.34),(xm,2.02,1.36)]],c,STOFF)
    r=np.random.default_rng(k); F=(('#e2503c','#f2b84a','#7ab04c'),('#c98a4a','#e8c890','#a86a3a'),('#8a9af0','#f0a0c8','#a8e0e8'))[k]
    for i in range(3):
        b.box((-1.0+i*1.0,.85,.62),(.8,.16,.62),H1,HOLZ); [b.dreh_([(0,-.07),(.06,-.045),(.078,0),(.055,.05),(0,.07)],6,F[i],GLATT,o=(-1.0+i*1.0+r.uniform(-.28,.28),1.06+r.uniform(0,.06),.62+r.uniform(-.2,.2))) for _ in range(9)]
    b.fertig('stand%d'%k)
b=B(); b.box((0,-.3,0),(.42,.6,.42),ST,MAUER,.05); b.box((0,.3,0),(.14,2.6,.14),H1,HOLZ,.03); b.balken((0,2.75,-.05),(0,2.75,.75),.1,.1,H1); b.balken((0,2.3,0),(0,2.72,.45),.07,.07,H1); b.dreh_([(.13,2.06),(.18,2.12),(.18,2.48),(.05,2.62)],6,GO,METALL,o=(0,0,.65),glatt=False); b.dreh_([(.0,2.13),(.15,2.15),(.15,2.45),(0,2.47)],6,'#ffdf9a',FENSTER,o=(0,0,.65)); b.box((0,2.09,.65),(.40,.05,.40),H3,HOLZ); b.box((0,2.50,.65),(.44,.06,.44),H3,HOLZ); b.fertig('laterne')
b=B(); [b.box((x,-.4,0),(.15,1.5+.05*(i%2),.15),H2,HOLZ,.03,seed=i) for i,x in enumerate((-1.5,0,1.5))]; b.balken((-1.6,.85,.02),(1.6,.80,.02),.09,.14,H2); b.balken((-1.6,.45,.02),(1.6,.48,.02),.09,.14,H2); b.fertig('zaun')
b=B(); [b.dreh_([(.30,0),(.37,.22),(.38,.45),(.37,.68),(.30,.9),(0,.9)],10,H2,HOLZ,o=o) for o in((0,0,0),(.78,0,.18),(.36,0,.72))]; [b.dreh_([(.385,y),(.40,y),(.40,y+.06),(.385,y+.06)],10,'#5a5a62',METALL,o=o) for o in((0,0,0),(.78,0,.18),(.36,0,.72)) for y in(.18,.66)]; b.box((-.95,0,.1),(.85,.75,.85),H2,HOLZ,.03,dreh=(14,0,0)); b.box((-.9,.75,.1),(.6,.55,.6),'#a47a50',HOLZ,.03,dreh=(-20,0,0)); b.fertig('faesser')
b=B(); [b.box((x*3.4,-.8,0),(1.5,6.4,1.5),ST,MAUER,.08) for x in(-1,1)]; [b.box((x*3.4,5.6,0),(1.8,.3,1.8),ST2,MAUER,.06) for x in(-1,1)]; [b.an((x*3.4,0,0)).zeltdach(4,1.55,1.8,5.9,'#3f8296',lift=.12,w0=45,rand=H1) for x in(-1,1)]; b.an(); w=np.linspace(0,np.pi,13)
for i in range(12): P=[(np.cos(w[i+a])*q,4.0+np.sin(w[i+a])*(q-1.2),z) for a in(0,1) for q in(2.65,3.35) for z in(-.5,.5)]; b.huelle(P,ST,MAUER)
b.box((0,5.9,0),(5.2,.5,1.1),ST2,MAUER,.05); [b.flaeche(np.array([(x-.55,5.0,z),(x+.55,5.0,z),(x+.55,2.6,z+.05*o),(x,2.1,z),(x-.55,2.6,z+.05*o)])[::(-1 if o>0 else 1)],'#4c96a6',STOFF,w=0.) for x in(-3.4,3.4) for z,o in((.80,1),(-.80,-1))]; b.fertig('tor')
# --- Rose Grove
RO,RO2='#c2473f','#8a2f33'
b=B(); [b.dreh_([(.62,-.8),(.62,.5),(.42,.62),(.36,6.8)],12,RO,GLATT,o=(x*3.2,0,0)) for x in(-1,1)]; [b.dreh_([(.66,-.8),(.66,.55),(.45,.70)],12,'#3a3440',GLATT,o=(x*3.2,0,0)) for x in(-1,1)]; t=np.linspace(-1,1,13); K=lambda x,y:np.array([x*5.0,y+.75*abs(x)**2.6,0])
for i in range(12): b.balken(K(t[i],6.9),K(t[i+1],6.9),.75,.55,RO,GLATT); b.balken(K(t[i]*1.04,7.3),K(t[i+1]*1.04,7.3),1.05,.26,'#3a3440',GLATT)
b.balken((-4.0,5.6,0),(4.0,5.6,0),.42,.40,RO,GLATT); b.dreh_([(1.0,-.09),(1.15,0),(1.0,.09),(.85,0),(1.0,-.09)],24,GO,METALL,o=(0,0,0)); m=b.v[-1]; q=m[:,:3].copy(); m[:,:3]=np.stack([q[:,0],q[:,2]+6.25,q[:,1]],1); q=m[:,3:6].copy(); m[:,3:6]=np.stack([q[:,0],q[:,2],q[:,1]],1); m[:]=m.reshape(-1,3,13)[:,::-1].reshape(-1,13); [b.box((x,4.55,.05),(.35,.85,.05),'#fff6ea',STOFF) for x in(-2,-1,1,2)]; b.fertig('mondtor')
def schrein(n,w,d,et,dach='#4a4a6a'):
    b=B(); b.box((0,-1.5,0),(w+3.4,2.4,d+3.4),ST,MAUER,.1); [b.box((0,-1.5+.0,d/2+1.7+.35+.5*i),(3.4,2.4-.32*(i+1),.55),ST,MAUER,.03) for i in range(4)]; y=.9
    for e in range(et):
        k=1-.26*e; ww,dd,hh=w*k,d*k,3.0-.4*e; b.box((0,y,0),(ww*.86,hh,dd*.86),'#fbf3e6',PUTZ)
        for x in np.linspace(-ww/2,ww/2,4):
            for z in(-dd/2,dd/2): b.dreh_([(.19,y),(.17,y+hh)],8,RO,GLATT,o=(x,0,z))
        [b.fenster((x*ww*.86/3.1,y+.5,s*dd*.43),ww*.18,hh*.62,0 if s>0 else 180,rahmen=RO2) for x in(-1,1) for s in(1,-1)]; [b.fenster((s*ww*.43,y+.5,0),dd*.3,hh*.62,90*s,rahmen=RO2) for s in(1,-1)]; [b.balken((-ww/2-.3,y+hh-.15,z),(ww/2+.3,y+hh-.15,z),.24,.30,RO,GLATT) for z in(-dd/2,dd/2)]; [b.balken((x,y+hh-.15,-dd/2-.3),(x,y+hh-.15,dd/2+.3),.24,.30,RO,GLATT) for x in(-ww/2,ww/2)]
        if e==0: b.box((0,y,dd*.43),(1.7,2.4,.12),RO2,HOLZ); b.box((0,y+1.2,dd*.43+.08),(.4,.4,.08),GO,METALL,.1)
        b.an((0,0,0)); m0=sum(len(v) for v in b.v); L0=len(b.v); b.zeltdach(4,ww*.5*1.414+1.7,2.1 if e==et-1 else 1.5,y+hh+.05,dach,lift=.75,oben=.0 if e==et-1 else ww*.38,w0=45,rand=RO2)
        for v in b.v[L0:]: v[:,2]*=(dd+2.2)/(ww+2.2)
        y+=hh+(1.15 if e<et-1 else 2.1)
    b.dreh_([(.16,y-.1),(.30,y+.25),(.12,y+.5),(.2,y+.75),(0,y+1.3)],8,GO,METALL); b.fertig(n)
schrein('schrein',9,7,2); schrein('schrein_klein',4.2,3.6,1)
b=B(); b.box((0,-.3,0),(.9,.55,.9),ST,MAUER,.08); b.dreh_([(.22,.25),(.17,1.05),(.36,1.2)],6,ST,FELS,glatt=False); b.box((0,1.2,0),(.72,.12,.72),ST,GLATT,.03); b.box((0,1.32,0),(.46,.46,.46),'#ffd89a',FENSTER); [b.box((x*.24,1.32,z*.24),(.10,.46,.10),ST,GLATT) for x in(-1,1) for z in(-1,1)]; b.zeltdach(4,.78,.42,1.78,ST2,lift=.13,w0=45,rand=ST2,grat=ST,m=4,k=2,dick=.06); b.dreh_([(.08,2.15),(.12,2.27),(0,2.45)],6,ST,GLATT); b.fertig('steinlaterne')
# --- Golden Cliffs
b=B(); n=8; b.dreh_([(7.6,-2),(7.6,.5),(7.2,.7),(0,.7)],8,'#d8cdb4',MAUER,glatt=False,w0=22.5); [b.an(y=k*90).box((0,-2+.0,7.35+.45*i),(3.2,2.5-.3*(i+1)+.1,.5),'#d8cdb4',MAUER,.03) for k in(0,2) for i in range(3)]; b.an()
for e,(R,y,h) in enumerate(((5.4,.7,4.0),(3.5,6.6,2.8))):
    for i in range(8): a=np.radians(22.5+45*i); b.dreh_([(.26,y),(.22,y+h)],8,RO,GLATT,o=(np.cos(a)*R,0,np.sin(a)*R)); a2=a+np.pi/4; p,q=[np.array([np.cos(t)*R,y+h-.2,np.sin(t)*R]) for t in(a,a2)]; b.balken(p,q,.22,.34,'#2f7a70',GLATT); b.balken(p-[0,.42,0],q-[0,.42,0],.10,.12,GO,GLATT); (b.balken(p-[0,h-.95,0],q-[0,h-.95,0],.10,.10,RO,GLATT),b.balken(p-[0,h-.55,0],q-[0,h-.55,0],.07,.07,RO,GLATT)) if i%4!=1 or e else 0
    b.zeltdach(8,R+2.2,1.7 if e==0 else 2.9,y+h,'#d9952f' if 1 else '',lift=.8,oben=R*.62 if e==0 else 0,w0=22.5,rand='#2f7a70')
    if e==0: b.dreh_([(3.6,6.3),(3.6,6.75),(0,6.75)],8,'#2f7a70',GLATT,glatt=False,w0=22.5)
b.dreh_([(.25,12.0),(.42,12.5),(.15,12.9),(.26,13.2),(0,14.0)],8,GO,METALL); b.fertig('pavillon')
# --- Observatory
b=B(); b.dreh_([(8.5,-3),(8.5,.6),(8.1,.8),(0,.8)],20,ST,MAUER); b.dreh_([(5.0,.8),(4.6,2.0),(4.3,15.0)],20,'#c9ccd8',MAUER); [b.dreh_([(q,y),(q+.4,y+.1),(q+.4,y+.55),(q,y+.7)],20,'#e4e4ee',GLATT) for q,y in((4.7,1.7),(4.45,8.0),(4.3,14.6))]; b.dreh_([(5.3,15.2),(5.6,15.4),(5.6,15.9),(0,15.9)],20,'#e4e4ee',GLATT); w=np.linspace(0,np.pi/2,9); b.dreh_([(5.0,15.9),(5.0,17.0)]+[(5.0*np.cos(a),17.0+4.6*np.sin(a)) for a in w[1:]],24,'#3d5a9a',ZIEGEL); b.dreh_([(5.05,16.6),(5.2,16.7),(5.2,17.0),(5.0,17.1)],24,GO,METALL)
for i in range(8): a=i*np.pi/4; [b.balken((np.cos(a)*(5.05*np.cos(q)+.04),17+4.6*np.sin(q)+.04,np.sin(a)*(5.05*np.cos(q)+.04)),(np.cos(a)*(5.05*np.cos(q2)+.04),17+4.6*np.sin(q2)+.04,np.sin(a)*(5.05*np.cos(q2)+.04)),.18,.12,GO,METALL) for q,q2 in zip(w[:-1],w[1:])]
[b.fenster((np.sin(a)*4.5,y,np.cos(a)*4.5),1.1,2.4,np.degrees(a),rahmen='#e4e4ee') for a,y in((1.57,4.0),(-1.57,4.0),(3.14,4.0),(.0,9.6),(1.57,10.4),(-1.57,10.4),(3.14,10.4))]; b.box((0,.8,4.85),(2.4,3.6,.5),'#e4e4ee',GLATT,.1); b.box((0,.8,5.0),(1.8,3.2,.4),'#3a4a7a',HOLZ,.05); [b.box((0,-3,8.5+.5*i),(4.4,3.6-.3*i,.6),ST,MAUER,.03) for i in range(3)]; b.balken((1.2,19.5,3.0),(2.6,23.2,6.4),1.3,1.3,GO,METALL,.35); b.balken((2.4,22.6,5.9),(2.85,23.9,7.05),1.7,1.7,'#3d5a9a',GLATT,.4); b.fertig('sternwarte')
# --- Ruins
def saeule(n,h,bruch):
    b=B(); b.box((0,-.8,0),(1.7,1.15,1.7),ST,MAUER,.08); b.dreh_([(.72,.35),(.72,.55),(.58,.68),(.53,h)],10,ST,FELS,glatt=False); 
    if bruch: b.huelle([(np.cos(a)*.53,h,np.sin(a)*.53) for a in np.arange(10)*np.pi/5]+[(np.cos(a)*.3+.15,h+.55+.3*np.cos(a),np.sin(a)*.3) for a in np.arange(6)*np.pi/3],ST,FELS)
    else: b.dreh_([(.55,h),(.75,h+.2),(.85,h+.45),(.0,h+.45)],10,ST,GLATT,glatt=False); b.box((0,h+.45,0),(1.8,.35,1.8),ST,MAUER,.06)
    b.box((0,h*.55,0),(1.14,.10,1.14),'#7fae54',GRAS,.05) if bruch else 0; b.fertig(n)
saeule('saeule',5.6,False); saeule('saeule_bruch',3.0,True); saeule('saeule_stumpf',1.3,True)
b=B(); [b.box((x*2.6,-1,0),(1.3,5.0,1.3),ST,MAUER,.1,wackel=.03,seed=int(x+2)) for x in(-1,1)]; w=np.linspace(0,np.pi,12)
for i in range(11):
    if i in(7,8): continue
    b.huelle([(np.cos(w[i+a])*q,4.0+np.sin(w[i+a])*(q-.6),z) for a in(.03,.97) for a in(a and 1 or 0,) for q in(2.0,3.25) for z in(-.6,.6)] if False else [(np.cos(t)*q,4.0+np.sin(t)*(q-.6),z) for t in(w[i],w[i+1]) for q in(2.0,3.25) for z in(-.6,.6)],ST,MAUER)
b.box((-2.6,4.0,0),(1.5,.12,1.5),'#7fae54',GRAS,.04); b.box((-4.3,-.4,.9),(1.2,.9,1.0),ST,FELS,.2,dreh=(30,12,8)); b.box((1.2,-.3,1.4),(.9,.7,.8),ST,FELS,.2,dreh=(60,0,14)); b.fertig('bogen')
for k in range(2):
    b=B(); r=np.random.default_rng(k+4); n=6; [b.box((-3.2+i*1.25,-1,0),(1.27,1+(2.6-.28*abs(i-2+k*2)+r.uniform(-.5,.3)),.95),ST,MAUER,.05,wackel=.02,seed=i) for i in range(n)]; [b.box((-3+r.uniform(0,6),-.2,1.1+r.uniform(0,.9)),(r.uniform(.5,1),r.uniform(.4,.7),r.uniform(.4,.8)),ST,FELS,.15,dreh=(r.uniform(0,90),r.uniform(-12,12),0)) for _ in range(4)]; b.box((-1.5+k*2,1.35 if k else 1.7,0),(1.8,.10,1.02),'#7fae54',GRAS,.04); b.fertig('mauer%d'%k)
def mosaik(b,R,y,c1,c2,c3,n=48):
    b.dreh_([(R,y-2.5),(R,y),(R*.93,y+.02),(R*.93,y+.02)],n,ST,MAUER); T=lambda r0,r1,c,m=GLATT:[b.flaeche([(np.cos(a)*r0,y+.03,np.sin(a)*r0),(np.cos(a2)*r0,y+.03,np.sin(a2)*r0),(np.cos(a2)*r1,y+.03,np.sin(a2)*r1),(np.cos(a)*r1,y+.03,np.sin(a)*r1)],c if i%2 else (c3 if c!=c1 else c),m) for i,(a,a2) in enumerate(zip(2*np.pi*np.arange(n)/n,2*np.pi*(np.arange(n)+1)/n))]; T(R*.80,R*.93,c1,MOSAIK); T(R*.76,R*.80,c2,MOSAIK); T(R*.40,R*.76,c1,MOSAIK); T(R*.36,R*.40,c2,MOSAIK); T(0.01,R*.36,c1,MOSAIK)
    for i in range(8): a=i*np.pi/4; q=R*(.74 if i%2==0 else .50); e=np.array([np.cos(a),0,np.sin(a)]); s=np.array([-e[2],0,e[0]])*R*.055; o=np.array([0,y+.045,0]); b.flaeche([o,o+e*R*.2+s,o+e*q],c2,MOSAIK); b.flaeche([o,o+e*q,o+e*R*.2-s],c3,MOSAIK)
b=B(); mosaik(b,24,.35,'#d2cabb','#5f88ab','#d3b678'); b.fertig('arena')
b=B(); mosaik(b,14,.30,'#d2cabb','#5f9f9a','#d3b678',32); b.fertig('platz')
# --- Wind pillar (teleport)
b=B(); b.dreh_([(2.4,-1),(2.4,.25),(2.1,.4),(1.6,.42),(1.6,.7),(1.35,.85),(0,.85)],8,'#d6dbe4',MAUER,glatt=False); b.dreh_([(.55,.85),(.30,1.3),(.24,2.6),(.44,3.3),(.30,3.5)],8,'#eef2f8',GLATT,glatt=False); b.dreh_([(.60,.85),(.63,1.0),(.45,1.15)],8,GO,METALL)
for s in(1,-1):
    for k in range(3): b.huelle([(s*(.2),3.0+k*.32,z) for z in(-.07,.07)]+[(s*(1.0-.12*k),3.75+k*.42,z) for z in(-.05,.05)]+[(s*(1.75-.3*k),4.9+k*.42,0),(s*(.35),3.35+k*.32,.0)],'#eef2f8' if k!=1 else GO,GLATT if k!=1 else METALL)
b.fertig('windsaeule')
def krist(b,o,l,r,c,c2,n=6): w=np.arange(n)*2*np.pi/n; b.huelle([(o[0],o[1]-l*.5,o[2]),(o[0],o[1]+l*.5,o[2])]+[(o[0]+np.cos(a)*r,o[1]+l*.12,o[2]+np.sin(a)*r) for a in w]+[(o[0]+np.cos(a)*r*.7,o[1]-l*.18,o[2]+np.sin(a)*r*.7) for a in w],c,GLUEH,c2)
b=B(); krist(b,(0,0,0),1.5,.36,'#4ad0d8','#eaffff'); b.fertig('kristall')
b=B(); [b.dreh_([(R,-.05),(R+.07,0),(R,.05),(R-.07,0),(R,-.05)],36,GO,METALL) for R in(1.0,)]; [b.box((np.cos(a),-.09,np.sin(a)),(.16,.18,.16),GO,METALL,.05,dreh=(-np.degrees(a),0,0)) for a in np.arange(8)*np.pi/4]; b.fertig('ring')
b=B(); [b.huelle([(0,0,.10),(0,0,-.10)]+[(np.sin(a+d)*q,np.cos(a+d)*q,0) for d,q in((-.3,.24),(0,.62 if i%2==0 else .40),(.3,.24))],'#8ae8ff',GLUEH,'#ffffff') for i,a in enumerate(np.arange(8)*np.pi/4)]; b.fertig('splitter')
b=B(); [b.huelle([(0,0,.05),(0,0,-.05)]+[(np.sin(a+d)*q,np.cos(a+d)*q,0) for d,q in((-.35,.09),(0,.28 if i%2==0 else .15),(.35,.09))],'#ffe28a',GLUEH,'#fffbe0') for i,a in enumerate(np.arange(8)*np.pi/4)]; b.fertig('funke')
# --- World gate: stone circle with stars, facing +Z, middle of the opening at 3.55 m
b=B(); b.dreh_([(4.6,-1.4),(4.6,.12),(4.3,.20),(3.9,.20),(3.9,.36),(3.6,.42),(0,.42)],16,'#cfd4e2',MAUER,glatt=False); n=16; mp=np.array([0,3.55,0])
for i in range(n):
    a0=2*np.pi*(i+.03)/n+np.pi/n; a1=2*np.pi*(i+.97)/n+np.pi/n; ra=3.55+(.16 if i%2 else 0); b.huelle([mp+[np.cos(a)*q,np.sin(a)*q,z*k] for a in(a0,(a0+a1)/2,a1) for q,k in((2.72,.78),(2.80,1.),(ra-.08,1.),(ra,.72)) for z in(-.52,.52)],'#e6eaf4' if i%2 else '#b7bfd6',FELS if i%2==0 else GLATT)
    a=(a0+a1)/2; e=np.array([np.cos(a),np.sin(a),0]); s=np.array([-e[1],e[0],0])
    for z in(-1,1): b.huelle([mp+e*3.18+[0,0,z*.62]]+[mp+e*(3.18+np.cos(q)*(.24 if i%2 else .15))+s*np.sin(q)*(.24 if i%2 else .15)+[0,0,z*.50] for q in np.arange(4)*np.pi/2],'#ffffff',GLUEH)
w=np.arange(49)*2*np.pi/48
for i in range(48): b.huelle([mp+[np.cos(a)*q,np.sin(a)*q,z] for a in(w[i],w[i+1]) for q,z in((2.58,.18),(2.58,-.18),(2.74,.30),(2.74,-.30))],GO,METALL)
for z in(-1,1): [b.huelle([mp+[np.sin(a+d)*q,3.95+np.cos(a+d)*q,.12*z*(q<.3)] for d,q in((-.35,.26),(0,.95 if k%2==0 else .5),(.35,.26))]+[mp+[0,3.95,.16*z],mp+[0,3.95,0]],'#ffffff' if k%2==0 else GO,GLUEH if k%2==0 else METALL) for k,a in enumerate(np.arange(8)*np.pi/4)]
for x in(-1,1):
    b.box((x*4.5,-1.2,0),(1.3,1.7,1.5),'#c2c9dc',MAUER,.1); b.dreh_([(.42,.5),(.50,.62),(.30,.9),(.26,2.6),(.44,2.9),(.40,3.05),(0,3.05)],8,'#e6eaf4',GLATT,o=(x*4.5,0,0),glatt=False); b.dreh_([(.47,2.82),(.52,2.92),(.44,3.04)],8,GO,METALL,o=(x*4.5,0,0)); krist(b,(x*4.5,4.0,0),1.5,.36,'#ffffff','#ffffff')
b.fertig('weltentor')
# --- Rootling camps
b=B(); n=7
for i in range(n): a=2*np.pi*i/n+.25; a2=2*np.pi*(i+1)/n+.25; g=lambda a,q,y:(np.cos(a)*q,y,np.sin(a)*q); b.balken(g(a,2.3,-.2),g(a+np.pi,.25,3.3),.11,.11,H2); (b.flaeche([g(a2,2.15,0),g(a,2.15,0),g(a,.12,2.95),g(a2,.12,2.95)],('#c98a54','#b06a44','#d8a868')[i%3],STOFF),b.flaeche([g(a,2.1,0),g(a2,2.1,0),g(a2,.1,2.9),g(a,.1,2.9)],'#6a4434',STOFF)) if i!=1 else 0
for i in range(9): a=i*.7; b.huelle([(np.cos(a)*1.9*(1-.0),.25+.0,np.sin(a)*1.9),(np.cos(a)*2.0,.55,np.sin(a)*2.0),(np.cos(a+.16)*2.35,.1,np.sin(a+.16)*2.35),(np.cos(a-.1)*2.3,.05,np.sin(a-.1)*2.3)],'#6fae4c',GRAS)
b.fertig('zelt')
b=B(); r=np.random.default_rng(3); [b.box((np.cos(a)*.85,-.12,np.sin(a)*.85),(.42,.34,.34),ST2,FELS,.1,dreh=(np.degrees(a)+r.uniform(-20,20),0,0)) for a in np.arange(9)*2*np.pi/9]; [b.balken((np.cos(a)*.6,.05,np.sin(a)*.6),(np.cos(a+2.6)*.12,.75,np.sin(a+2.6)*.12),.15,.15,H3) for a in np.arange(5)*1.257]; b.fertig('feuerstelle')
b=B(); [b.balken((x*1.25,-.5,z*1.25),(x*.95,5.4,z*.95),.2,.2,H2) for x in(-1,1) for z in(-1,1)]; b.box((0,3.4,0),(2.8,.16,2.8),H2,HOLZ); [b.balken((-1.4,4.2,z*1.35),(1.4,4.2,z*1.35),.1,.1,H2) for z in(-1,1)]; b.balken((-1.35,4.2,-1.35),(-1.35,4.2,1.35),.1,.1,H2); b.zeltdach(4,2.4,1.5,5.2,'#8a9a4a',lift=-.1,w0=45,rand=H3,grat=H3,m=4,k=2); [b.balken((x*.35,y,1.35),(x*.35,y+.001,1.36),.05,.05,H2) for x in(-1,1) for y in(1,)]; [b.balken((-.42,y,1.5),(.42,y,1.5),.08,.08,H2) for y in np.linspace(.3,3.3,9)]; [b.balken((x*.4,-.2,1.5),(x*.4,3.7,1.5),.09,.09,H2) for x in(-1,1)]; b.fertig('wachturm')
b=B(); r=np.random.default_rng(5)
for i in range(9): x=-2+i*.5; h=1.8+r.uniform(-.25,.35); q=r.uniform(-.05,.05); b.dreh_([(.16,-.5),(.17,h-.4),(0,h)],6,H2,HOLZ,o=(x,0,q),glatt=False)
b.balken((-2.2,.6,.2),(2.2,.7,.2),.10,.14,H3); b.balken((-2.2,1.25,.2),(2.2,1.2,.2),.10,.14,H3); b.fertig('palisade')
b=B(); b.dreh_([(.16,-.5),(.13,4.4)],7,H2,HOLZ); b.dreh_([(.5,-.09),(.55,0),(.5,.09)],1,H2,HOLZ) if False else 0; b.box((0,3.0,.12),(.9,.95,.16),'#d8b888',HOLZ,.12); [b.box((s*.2,3.45,.22),(.2,.14,.04),'#c8463a',GLUEH,.03) for s in(1,-1)]; [b.huelle([(s*.4,3.8,.1),(s*.45,3.55,.1),(s*.4,3.7,.2),(s*1.1,4.4,.1)],'#efe2c2',GLATT) for s in(1,-1)]; [b.flaeche(np.array([(-.42,2.95,z),(.42,2.95,z),(.36,1.5,z),(0,1.15,z),(-.36,1.5,z)])[::(1 if z<.1 else -1)][::-1],'#b0483c',STOFF) for z in(.09,.11)]; b.fertig('totem')
# --- Star buds: truhe = base, deckel = one petal (hinge at the origin, +Z outward)
def gitter(b,P,c,mat,c2=None):
    """smooth surface from a grid of points (m,n,3); front = the side whose normal points to +Z"""
    P=np.asarray(P,float); N=np.cross(np.gradient(P,axis=1),np.gradient(P,axis=0)); N/=np.linalg.norm(N,axis=-1,keepdims=True)+1e-9
    if N[...,2].mean()<0: N=-N
    m,n=P.shape[:2]; I=np.arange(m*n).reshape(m,n); T=np.concatenate([np.stack([I[:-1,:-1],I[:-1,1:],I[1:,1:]],-1).reshape(-1,3),np.stack([I[:-1,:-1],I[1:,1:],I[1:,:-1]],-1).reshape(-1,3)]); p,q=P.reshape(-1,3),N.reshape(-1,3)
    f=(np.cross(p[T[:,1]]-p[T[:,0]],p[T[:,2]]-p[T[:,0]])*q[T].mean(1)).sum(1)<0; T[f]=T[f][:,::-1]; t=np.repeat(np.linspace(0,1,m)[:,None],n,1).reshape(-1,1); C=hx(c)*(1-t)+hx(c2 or c)*t; return b.tri(p[T],C[T],mat,N=q[T])
def rohr(b,P,r,c,mat,n=6):
    """continuous round rod along the points P, pointed ends"""
    P=np.asarray(P,float); d=np.gradient(P,axis=0); d/=np.linalg.norm(d,axis=1,keepdims=True); e=np.cross(d,[0,0,1.]); e/=np.linalg.norm(e,axis=1,keepdims=True)+1e-9; f=np.cross(d,e); w=np.arange(n+1)*2*np.pi/n; R=np.broadcast_to(r,len(P))
    N=e[:,None]*np.cos(w)[None,:,None]+f[:,None]*np.sin(w)[None,:,None]; Q=P[:,None]+N*R[:,None,None]; T=[];M=[]
    for i in range(len(P)-1):
        for k in range(n):
            for q in(((i,k),(i,k+1),(i+1,k+1)),((i,k),(i+1,k+1),(i+1,k))): T.append([Q[x] for x in q]); M.append([N[x] for x in q])
    T=np.array(T); M=np.array(M); f=(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0])*M.sum(1)).sum(1)<0; T[f]=T[f][:,::-1]; M[f]=M[f][:,::-1]; return b.tri(T,c,mat,N=M)
def sternchen(b,o,r,h,c,mat,n=4,tal=.34,yy=1.):
    """real pointed star (not convex) on a surface facing +Z, middle raised by h"""
    a=np.arange(2*n+1)*np.pi/n; q=np.where(np.arange(2*n+1)%2,tal,1.)*r; P=np.stack([np.sin(a)*q,np.cos(a)*q*yy,0*a],-1)+np.array(o,float); m=np.array(o,float)+[0,0,h]; return b.tri([[m,P[i+1],P[i]] for i in range(2*n)],c,mat)
def knospe(n,z,stein,c,c2,me,licht,g=1.):
    b=B(); b.dreh_([(.60*g,-.45),(.60*g,.03*g),(.52*g,.10*g),(.33*g,.13*g),(.25*g,.22*g),(.33*g,.31*g),(.0,.31*g)],z*2,stein,FELS if n<2 else GLATT,glatt=False)
    b.dreh_([(.31*g,.29*g),(.36*g,.325*g),(.30*g,.36*g)],z*2,me,METALL); b.dreh_([(.24*g,.17*g),(.285*g,.21*g),(.24*g,.25*g)],z*2,me,METALL); b.dreh_([(.29*g,.315*g),(.0,.335*g)],z*2,licht,GLUEH)
    for k in range(z): b.an(y=k*360/z+180/z).huelle([(-.12*g,-.02,.44*g),(.12*g,-.02,.44*g),(0,-.02,(.98 if k%2==0 or z%2 else .84)*g),(0,.14*g,.42*g),(0,.05*g,.80*g)],me,METALL)
    b.an(); b.fertig('truhe%d'%n)
    b=B(); T=np.linspace(0,1,15); U=np.linspace(-1,1,9); zc=(.33*np.sin(np.pi*T**.9)**.85-.17*T**2)*g; R=.24*g+zc; H=.76*T*g; ta=(1-T**3.2)*1.04
    F=lambda d,k=1.: np.stack([np.stack([(R[i]+d)*np.sin(U*np.pi/z)*ta[i]*k, np.full(9,H[i]), (R[i]+d)*np.cos(U*np.pi/z*ta[i])-.24*g],-1) for i in range(15)])
    A=F(.0); A[:,4,2]+=.018*g*np.sin(np.pi*T)**.5; gitter(b,A,c,GLATT,c2); I=F(-.022*g); I[...,0]*=.98; m=I[:,::-1]; k=len(b.v); gitter(b,m,licht,GLATT,licht); v=b.v[k].reshape(-1,3,13); v=v[:,::-1].copy(); v[...,3:6]*=-1; b.v[k]=v.reshape(-1,13)
    di=np.r_[np.linspace(.022,.026,8),np.linspace(.025,.012,7)]*g; [rohr(b,A[:,s],di,me,METALL) for s in(0,8)]; rohr(b,A[8:,4]+[0,0,.004*g],np.linspace(.004,.013,7)*g,me,METALL)
    b.huelle([A[14,4]+np.array(q)*g for q in((0,.13,-.01),(.035,.01,0),(-.035,.01,0),(0,.01,.035),(0,.01,-.035),(0,-.05,0))],me,METALL)
    y=H[5]; za=A[5,4,2]; sternchen(b,(0,y,za+.010*g),.125*g,.035*g,licht,GLUEH,yy=1.3); sternchen(b,(0,y,za+.004*g),.165*g,.02*g,me,METALL,yy=1.3); b.fertig('deckel%d'%n)
knospe(0,5,ST,'#2c4a86','#6f9be0','#c9d3e4','#bfe2ff'); knospe(1,6,ST,'#4a2c86','#a884ea','#e6d9f4','#cfc4ff',1.12); knospe(2,8,'#efe8dc','#fbf8f0','#f4dca6','#eebb4c','#ffedb0',1.3)
# --- Puzzle parts
b=B(); b.dreh_([(.55,-.4),(.55,.12),(.30,.25),(.22,.95),(.42,1.18),(.58,1.42),(.50,1.44),(.36,1.24),(0,1.22)],8,ST,FELS,glatt=False); b.dreh_([(.60,1.34),(.63,1.40),(.58,1.46)],8,GO,METALL); b.fertig('fackel')
b=B(); b.box((0,-.5,0),(1.3,.75,1.3),ST,MAUER,.08); b.box((0,.25,0),(.86,1.9,.86),ST2,FELS,.10,keil=.82); b.box((0,2.1,0),(1.05,.2,1.05),ST,GLATT,.05); [sternchen(b.an(y=k*90),(0,1.25,.405),.34,.06,'#ffffff',GLUEH) for k in range(4)]; b.an(); b.fertig('elementsaeule')
b=B(); b.box((0,-.4,0),(1.2,.6,1.2),ST,MAUER,.08); b.huelle([(np.cos(a)*q,y,np.sin(a)*q*.55) for a in np.arange(8)*np.pi/4 for q,y in((.42,.2),(.55,.9),(.40,1.7),(.16,2.1))],'#8f9ab0',FELS); [b.dreh_([(.24,-.02),(.28,0),(.24,.02)],1,GO,METALL) if False else 0]; sternchen(b,(0,1.15,.30),.30,.06,'#ffffff',GLUEH); b.fertig('klangstein')
b=B(); b.dreh_([(.62,-.4),(.62,.18),(.34,.30),(.24,.75),(.24,.95)],8,ST,FELS,glatt=False); b.fertig('spiegelfuss')
b=B(); w=np.arange(24)*2*np.pi/24; [b.huelle([(np.cos(a)*q,1.05+.72+np.sin(a)*q,z) for a in(w[i],w[i]+2*np.pi/24) for q in(.58,.74) for z in(-.09,.09)],GO,METALL) for i in range(24)]; b.tri([[(0,1.77,.03),(np.cos(a)*.6,1.77+np.sin(a)*.6,.03),(np.cos(a+.262)*.6,1.77+np.sin(a+.262)*.6,.03)] for a in w],'#dff6ff',GLUEH); b.tri([[(0,1.77,-.03),(np.cos(a+.262)*.6,1.77+np.sin(a+.262)*.6,-.03),(np.cos(a)*.6,1.77+np.sin(a)*.6,-.03)] for a in w],'#5a6a86',GLATT); b.box((0,.92,0),(.2,.2,.2),GO,METALL,.05); b.fertig('spiegel')
b=B(); b.dreh_([(.55,-.4),(.55,.2),(.32,.34),(.26,.9),(.44,1.1),(.44,1.25),(0,1.25)],8,ST,FELS,glatt=False); krist(b,(0,1.77,0),.85,.26,'#e8c860','#fffbe0'); b.fertig('lichtziel')
b=B(); b.box((0,-.2,0),(2.0,.26,2.0),ST2,MAUER,.05); b.fertig('plattenrahmen'); b=B(); b.box((0,0,0),(1.62,.16,1.62),'#d8d2c4',GLATT,.05); b.flaeche([(np.sin(a)*q,.165,np.cos(a)*q) for a,q in zip(np.arange(8)*np.pi/4,(.55,.2)*4)],'#ffd86a',GLUEH); b.fertig('platte')
b=B(); b.box((0,0,0),(1.4,1.4,1.4),ST,MAUER,.14); [sternchen(b.an((0,.7,0),y=k*90),(0,0,.705),.50,.05,GO,METALL) for k in range(4)]; b.an(); b.fertig('wuerfel')
b=B(); w=np.arange(32)*2*np.pi/32; [b.huelle([(np.cos(a)*q,np.sin(a)*q,z) for a in(w[i],w[i]+2*np.pi/32) for q,z in((1.7,0),(1.86,.12),(1.86,-.12),(2.0,0))],'#5ad8c0',GLUEH) for i in range(32)]; [b.huelle([(np.cos(a+d)*q,np.sin(a+d)*q,z) for d,q in((-.10,2.0),(.10,2.0),(0,2.5)) for z in(-.05,.05)],'#e8fff6',GLUEH) for a in np.arange(8)*np.pi/4]; b.fertig('windring')
b=B(); b.dreh_([(.6,-.3),(.6,.2),(.35,.32),(.3,.8),(.5,.95),(0,.95)],8,ST,FELS,glatt=False); b.fertig('sockel')
b=B(); b.dreh_([(.10,-.5),(.12,.4),(.55,.9),(.62,1.3),(.42,1.05),(0,.95)],8,'#6a5a8a',GLATT); krist(b,(0,1.35,0),.7,.16,'#7ac8ff','#ffffff'); b.fertig('bluete')
# --- Glider: wings of cloth
b=B()
for s in(1,-1):
    f=lambda u,v:np.array([s*(.05+1.75*u),.30+.42*u-.62*u*u+.10*np.sin(np.pi*u),-.42*(1-.35*u)*(1-v)+(.62+.18*np.sin(np.pi*u*3)**2)*v*(1-.45*u)+.10*u]); n=14
    for i in range(n):
        for j in range(5): q=[f((i+a)/n,(j+c)/5) for a,c in((0,0),(1,0),(1,1),(0,1))]; q=q if s<0 else q[::-1]; t=(j+.5)/5; c=hx('#f6fbff')*(1-t)+hx('#38b6b0')*t if j<4 else hx(GO); b.flaeche(q,c,STOFF); b.flaeche(np.array(q)[::-1]-[0,.012,0],c*.92,STOFF)
    [b.balken(f(u,0.),f(min(1,u+.2),0.),.05,.045,GO,METALL,.012) for u in(0,.2,.4,.6,.8)]; [b.balken(f(u,0.),f(u,.96),.028,.024,GO,METALL,.008) for u in(.25,.5,.75)]
b.huelle([(0,.22,-.5),(0,.40,-.36),(.10,.30,-.2),(-.10,.30,-.2),(0,.25,.35)],'#8ff0e0',GLUEH); b.fertig('gleiter')
# --- Aeris: floating islands (top at y=0) and sky temple
def insel(n,R,tief,seed,fl=.0):
    b=B(); r=np.random.default_rng(seed); m=56; a=2*np.pi*np.arange(m+1)/m; f=lambda a:1+.10*np.sin(a*3+seed)+.06*np.sin(a*5+2*seed)+.04*np.sin(a*9+seed); L=[(0,0.),(.3,.0),(.55,.0),(.80,.05),(.93,-.25),(1.0,-1.3),(.97,-R*.10),(.80,-R*.22),(.62,-tief*.45),(.40,-tief*.70),(.18,-tief*.92),(0,-tief)]; G=[]
    for i,(q,y) in enumerate(L): k=1+(r.normal(0,.07,m) if i>=6 else np.zeros(m)); k=np.append(k,k[0]); G.append(np.stack([np.cos(a)*R*f(a)*q*k,y+(np.append(z:=r.normal(0,R*.035,m),z[0]) if 6<=i<len(L)-1 else 0*a),np.sin(a)*R*f(a)*q*k],-1))
    for i in range(len(L)-1):
        mat,c=(GRAS,'#7fbf5a') if i<5 else (FELS,'#b8a890' if i<8 else '#8f86a0')
        T=[]
        for j in range(m): p,q,s,t=G[i][j],G[i][j+1],G[i+1][j+1],G[i+1][j]; T+=[(p,q,s),(p,s,t)]
        T=np.array(T); b.tri(T,c,mat,N=np.broadcast_to([0,1.,0],T.shape) if i<4 else None)
    b.fertig(n)
insel('insel_gross',90,75,1); insel('insel_mittel',22,26,2); insel('insel_klein',8,13,4)
b=B(); [b.box((0,-1.5,0),(30-3*i,1.5+.5*(i+1),22-3*i),'#e8e6f0',MAUER,.05) for i in range(3)]
for x in np.linspace(-10,10,6):
    for z in(-6.4,6.4): b.dreh_([(1.0,0),(1.0,.3),(.72,.5),(.62,9.0),(.95,9.5),(.95,9.9)],12,'#f6f4fa',GLATT,o=(x,0,z)); b.dreh_([(.99,.28),(1.05,.34),(.99,.42)],12,GO,METALL,o=(x,0,z))
for z in(-6.4,6.4): b.box((0,9.9,z),(23.4,1.3,2.0),'#e8e6f0',MAUER,.1); b.box((0,10.9,z),(24,.35,2.5),GO,METALL,.06)
[b.box((x,9.9,0),(2.0,1.3,14.6),'#e8e6f0',MAUER,.1) for x in(-10.7,10.7)]; b.zeltdach(4,19,6,11.3,'#5a6ab8',lift=1.2,w0=45,rand='#e8e6f0',m=9)
for v in b.v[-9*4*6*2-300:]: pass
b.dreh_([(1.6,1.5),(1.6,1.9),(1.2,2.1),(0,2.1)],12,GO,METALL); krist(b,(0,4.6,0),3.6,.9,'#8a7cf0','#ffffff'); b.fertig('tempel')
# --- Forge of the Ember Waste, banner, sign, lava channel
b=B(); b.box((0,-1.5,0),(9,2.0,8),'#6a6068',MAUER,.1); [b.box((x*3.6,.5,z*3.1),(1.4,4.6,1.4),'#5a5058',MAUER,.1) for x in(-1,1) for z in(-1,1)]; b.box((0,.5,-3.1),(6,4.2,.9),'#5a5058',MAUER,.05); b.box((0,.5,-1.7),(3.2,2.2,2.2),'#4a4248',MAUER,.08); b.box((0,1.2,-.62),(1.7,.95,.2),'#ff8a3c',GLUEH); b.box((0,2.7,-2.0),(1.8,8.0,1.8),'#5a5058',MAUER,.08,keil=.75); b.box((0,10.6,-2.0),(1.2,.2,1.2),'#ff7a2c',GLUEH); b.giebel(8.4,7.4,2.4,5.2,'#4a3a48',wand='#5a5058',first='#3a2c34'); b.box((2.0,.5,1.2),(.7,.7,.5),'#4a4450',GLATT,.05); b.huelle([(1.5,1.2,1.0),(1.5,1.2,1.4),(2.5,1.2,1.0),(2.5,1.2,1.4),(1.3,1.45,1.2),(2.55,1.5,1.0),(2.55,1.5,1.4),(1.55,1.5,1.0),(1.55,1.5,1.4)],'#7a7684',METALL); b.fertig('schmiede')
b=B(); b.dreh_([(.13,-.5),(.10,5.4)],7,H2,HOLZ); b.dreh_([(.16,5.4),(.22,5.55),(0,5.95)],6,GO,METALL); b.balken((0,5.1,0),(1.5,5.1,0),.08,.08,H2)
for i in range(6):
    y0,y1=5.05-i*.5,5.05-(i+1)*.5
    for s in(1,-1): Q=np.array([(.12,y0,0),(1.4,y0,0),(1.4,y1,0),(.12,y1,0)]) if i<5 else np.array([(.12,y0,0),(1.4,y0,0),(.76,y1-.2,0),(.76,y1-.2,0)]); W=np.array([(5.05-q[1])/3.2 for q in Q]); q=Q[::s]; w_=W[::s]; b.tri([[q[0],q[2],q[1]],[q[0],q[3],q[2]]],'#3f8296' if i%5 else GO,STOFF,w=[[w_[0],w_[2],w_[1]],[w_[0],w_[3],w_[2]]])
b.fertig('banner')
b=B(); [b.box((x,-.4,0),(.12,1.5,.12),H1,HOLZ) for x in(-.6,.6)]; b.box((0,.55,.06),(1.6,.85,.08),H2,HOLZ,.03); b.fertig('tafel')
b=B(); [b.box((x*.7,-1.2+.0,z),(.2,1.75,.2),H1,HOLZ) for x in(-1,1) for z in np.arange(-6,7,3.)]; [b.box((0,.45,-6.4+i*.44),(1.9,.10,.40),H2,HOLZ,dreh=(r0.uniform(-1.5,1.5),0,0)) for i in range(30)]; b.fertig('steg')
kopf={n:len(v) for n,v in A.items()}; h=json.dumps(kopf).encode(); f=open(OUT+'/bauten.bin','wb'); f.write(np.uint32(len(h)).tobytes()+h)
for v in A.values():
    v=v.reshape(-1,3,13)[:,::-1].reshape(-1,13); f.write(v[:,:3].astype('<f4').tobytes()+v[:,3:6].astype('<f4').tobytes()+np.concatenate([v[:,6:9],np.ones((len(v),1))],1).astype('<f4').tobytes()+v[:,9:11].astype('<f4').tobytes()+v[:,11:13].astype('<f4').tobytes())
print(len(A),'parts',sum(kopf.values())//3,'triangles',{k:v//3 for k,v in kopf.items() if v>9000})
