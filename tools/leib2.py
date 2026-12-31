"""Cartoon body from the base shape: joints at target sizes, arms at exactly 45 degrees, slim limbs, smooth surfaces"""
import numpy as np
from leib import grund,gelenke,gewichte,drei
from netz import vnormals,pchip,ss
A45=np.array([.71736,-.69671,0.])
MASS={ # target joints in metres (right side +X, facing -Z); about 8 heads tall, crotch above the middle
 0:dict(hips=(0,1.030,0),spine=(0,1.108,.004),chest=(0,1.206,.008),neck=(0,1.412,.020),head=(0,1.484,.012),schul=(.030,1.386,.006),uarm=(.133,1.372,.014),la=.250,lb=.222,uleg=(.074,1.004,.002),lleg=(.072,.552,-.006),foot=(.076,.084,.020),
        Y=[(0,0),('r-ankle',.084),('r-knee',.552),('r-upper-leg',1.004),('spine-4',1.076),('spine-3',1.124),('spine-2',1.192),('spine-1',1.316),('neck',1.441),('head',1.522)],
        SX=[(.84,.82),(.99,.82),(1.06,.815),(1.13,.815),(1.21,.84),(1.29,.865),(1.38,.86),(1.45,.72),(1.52,.70)],SZ=[(.84,.79),(.99,.77),(1.06,.80),(1.13,.83),(1.19,.84),(1.29,.85),(1.38,.86),(1.45,.73),(1.52,.70)],
        RL=[(0,.74),(.084,.62),(.17,.63),(.36,.715),(.47,.685),(.552,.66),(.65,.71),(.80,.785),(.93,.825),(1.03,.84)],RA=(.685,.65,.79),fuss=.76,wade=.010,brust=1.,extra={'breast/female-young-averagemuscle-averageweight-mincup-averagefirmness':1.},muskel=.40,gew=.36),
 1:dict(hips=(0,1.085,0),spine=(0,1.170,.004),chest=(0,1.275,.008),neck=(0,1.506,.022),head=(0,1.574,.012),schul=(.036,1.474,.006),uarm=(.176,1.462,.014),la=.268,lb=.238,uleg=(.082,1.056,.002),lleg=(.080,.578,-.006),foot=(.084,.088,.020),
        Y=[(0,0),('r-ankle',.088),('r-knee',.578),('r-upper-leg',1.056),('spine-4',1.138),('spine-3',1.188),('spine-2',1.250),('spine-1',1.378),('neck',1.533),('head',1.612)],
        SX=[(.85,.79),(1.03,.79),(1.12,.79),(1.19,.82),(1.28,.90),(1.38,.97),(1.46,.98),(1.54,.80),(1.62,.76)],SZ=[(.85,.87),(1.03,.87),(1.12,.85),(1.19,.84),(1.28,.86),(1.38,.90),(1.46,.90),(1.54,.80),(1.62,.76)],
        RL=[(0,.79),(.088,.68),(.17,.70),(.38,.785),(.49,.75),(.578,.725),(.68,.78),(.85,.84),(.97,.84),(1.07,.82)],RA=(.80,.76,.82),fuss=.82,wade=.012,brust=.55,muskel=.78,gew=.40)}
def beine(K,d):
    """shorten the legs by d metres, the upper body slides along"""
    h=K['uleg'][1]; f=K['foot'][1]; y=lambda q:q if q<=f else f+(q-f)*(h-d-f)/(h-f) if q<h else q-d; K=dict(K)
    for k in('hips','spine','chest','neck','head','schul','uarm','uleg','lleg'): a,b,c=K[k]; K[k]=(a,y(b),c)
    K['Y']=[(a,y(b)) for a,b in K['Y']]; [K.update({k:[(y(a),b) for a,b in K[k]]}) for k in('SX','SZ','RL')]; return K
MASS={0:beine(MASS[0],.072),1:beine(MASS[1],.066)}
def dreh(a,b):
    a=a/np.linalg.norm(a); b=b/np.linalg.norm(b); v=np.cross(a,b); c=a@b; K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]); return np.eye(3)+K+K@K/(1+c)
def glatt(P,NB,w,n,lam=.5,mu=-.52):
    """Taubin smoothing with a strength per point"""
    I,J,G=NB; w=w[:,None]
    for k in range(n):
        for f in(lam,mu):
            S=np.zeros_like(P); np.add.at(S,I,P[J]); P=P+w*f*(S/G[:,None]-P)
    return P
def eben(P,T,w,sig,n,st):
    """smooth a surface broadly and evenly: every point only moves along the averaged direction"""
    from scipy.spatial import cKDTree
    i=np.where(w>.01)[0]; P=P.copy()
    for _ in range(n):
        M=P[T].mean(1); F=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]); A=np.linalg.norm(F,axis=1)+1e-12; B=cKDTree(M); X=P[i].copy()
        for k,(p,L) in enumerate(zip(P[i],B.query_ball_point(P[i],sig*2.4))):
            L=np.array(L); f0=F[L]/A[L,None]; ok=L[f0@f0[np.argmin(((M[L]-p)**2).sum(1))]>-.2]; g=A[ok]*np.exp(-((M[ok]-p)**2).sum(1)/(2*sig*sig)); g/=g.sum(); nn=(F[ok]*(g/A[ok])[:,None]).sum(0); nn/=np.linalg.norm(nn)+1e-9; X[k]=p+nn*((M[ok]*g[:,None]).sum(0)-p)@nn*w[i[k]]*st
        P[i]=X
    return P
def nachbarn(T,n):
    E=np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]); E=np.unique(np.sort(E,1),axis=0); I=np.r_[E[:,0],E[:,1]]; J=np.r_[E[:,1],E[:,0]]; return I,J,np.maximum(np.bincount(I,minlength=n),1).astype(float)
def koerper(mann,**ueber):
    K={**MASS[mann],**ueber}; V,F=grund(mann,K['muskel'],K['gew'],K.get('extra',{})); S=gelenke(V); P=V[:13380].copy(); W=gewichte(); T=drei(F)
    v=lambda k:np.array(K[k],float)
    ys=[0 if a==0 else S[a][1] for a,_ in K['Y']]; yt=[b for _,b in K['Y']]; o=np.argsort(ys); ys=np.array(ys)[o]; yt=np.array(yt)[o]; ys=np.r_[ys,ys[-1]+.3]; yt=np.r_[yt,yt[-1]+.3]
    Y=lambda y:np.where(y<0,y,pchip(ys,yt,np.clip(y,0,ys[-1]))); pr=lambda L,y:pchip([a for a,_ in L],[b for _,b in L],np.clip(y,L[0][0],L[-1][0]))
    y1=Y(P[:,1]); zq=lambda y:np.interp(y,[S['r-upper-leg'][1],S['spine-3'][1],S['spine-1'][1],S['neck'][1],S['head'][1]],[S['r-upper-leg'][2],S['spine-3'][2]*.5,S['spine-1'][2]*.5,S['neck'][2],S['head'][2]]); zz=lambda y:np.interp(y,[v('uleg')[1],v('spine')[1],v('chest')[1],v('neck')[1],v('head')[1]],[.0,.004,.006,.016,.012])
    fT=np.stack([P[:,0]*pr(K['SX'],y1),y1,(P[:,2]-zq(P[:,1]))*pr(K['SZ'],y1)+zz(y1)],1); sd=np.where(P[:,0]>=0,1.,-1.); Q=P*np.stack([sd,sd*0+1,sd*0+1],1)      # Q: everything mirrored to the right side
    L=[S['r-upper-leg'],S['r-knee'],S['r-ankle']]; Z=[v('uleg'),v('lleg'),v('foot')]; yl=[a[1] for a in L][::-1]; ax=lambda A,y,i:np.interp(y,[a[1] for a in A][::-1],[a[i] for a in A][::-1])
    R=pr(K['RL'],y1); fL=np.stack([(Q[:,0]-ax(L,Q[:,1],0))*R+ax(Z,y1,0)-K['wade']*np.exp(-((y1-v('lleg')[1]*.70)/.12)**2),y1,(Q[:,2]-ax(L,Q[:,1],2))*R+ax(Z,y1,2)],1)
    # rigid foot: toes almost straight ahead
    d=S['r-toe-2-1']-S['r-ankle']; w=np.arctan2(d[0],-d[2])-np.radians(4); c,s_=np.cos(w),np.sin(w); q=(Q-[S['r-ankle'][0],0,S['r-ankle'][2]])*[K['fuss']*.97,K['Y'][1][1]/S['r-ankle'][1],K['fuss']]; fF=np.stack([q[:,0]*c+q[:,2]*s_,q[:,1],-q[:,0]*s_+q[:,2]*c],1)+[Z[2][0],0,Z[2][2]]
    s0,s1,s2=S['r-shoulder'],S['r-elbow'],S['r-hand']; t0=v('uarm'); t1=t0+A45*K['la']; t2=t1+A45*K['lb']; RA=K['RA']
    def glied(p,a,b,ta,l,R,r):
        e=(b-a)/np.linalg.norm(b-a); d=p-a; t=d@e; return ta+((d-t[:,None]*e)*r+(t*l/np.linalg.norm(b-a))[:,None]*e)@R.T
    R1=dreh(s1-s0,A45); R2=dreh(R1@(s2-s1),A45)@R1; mk=S['r-finger-3-1']; R3=dreh(R2@(mk-s2),A45)@R2; fU=glied(Q,s0,s1,t0,K['la'],R1,RA[0]); fE=glied(Q,s1,s2,t1,K['lb'],R2,RA[1]); fH=t2+(Q-s2)@R3.T*RA[2]
    sp=np.stack([sd,sd*0+1,sd*0+1],1); g=lambda *n:sum(W[k] for k in n)
    lr=lambda n:W[n+'_l']+W[n+'_r']; fi=[f'{a}_0{i}' for a in('index','middle','ring','pinky','thumb') for i in(1,2,3)]; wL=lr('thigh')+lr('calf'); wF=lr('foot')+lr('ball'); wU=lr('upperarm'); wE=lr('lowerarm'); wH=lr('hand')+sum(lr(f) for f in fi); wT=1-wL-wF-wU-wE-wH
    P=wT[:,None]*fT+(wL[:,None]*fL+wF[:,None]*fF+wU[:,None]*fU+wE[:,None]*fE+wH[:,None]*fH)*sp
    # own bones
    B={'hips':W['pelvis']+W['Root'],'spine':W['spine_01']+.5*W['spine_02'],'chest':.5*W['spine_02']+W['spine_03'],'neck':W['neck_01'],'head':W['head']}
    for a,b in(('_r','R'),('_l','L')):
        B['schul'+b]=W['clavicle'+a]; B['uarm'+b]=W['upperarm'+a]; B['larm'+b]=W['lowerarm'+a]; B['hand'+b]=W['hand'+a]+.35*W['thumb_01'+a]; B['fingA'+b]=sum(W[f'{f}_01'+a] for f in('index','middle','ring','pinky')); B['fingB'+b]=sum(W[f'{f}_0{i}'+a] for f in('index','middle','ring','pinky') for i in(2,3)); B['daum'+b]=.65*W['thumb_01'+a]+W['thumb_02'+a]+W['thumb_03'+a]
        B['uleg'+b]=W['thigh'+a]; B['lleg'+b]=W['calf'+a]; B['foot'+b]=W['foot'+a]; B['toe'+b]=W['ball'+a]
    tj=lambda k:t2+(S[k]-s2)@R3.T*RA[2]; J={k:v(k) for k in('hips','spine','chest','neck','head')}
    e=lambda x:np.array([-x[0],x[1],x[2]]); jr=dict(schul=v('schul'),uarm=t0,larm=t1,hand=t2,fingA=np.mean([tj(f'r-finger-{i}-1') for i in(2,3,4,5)],0),fingB=np.mean([tj(f'r-finger-{i}-2') for i in(2,3,4,5)],0),daum=tj('r-finger-1-1')*.4+tj('r-finger-1-2')*.6,uleg=Z[0],lleg=Z[1],foot=Z[2],toe=np.array([Z[2][0]+.012,.022,-.075]))
    for k,x in jr.items(): J[k+'R']=x; J[k+'L']=e(x)
    # no head: cut off the neck at the top
    yk=v('head')[1]+.010; hoch=(W['head']<.75)&(P[:,1]<yk+.004); ok=hoch[T].all(1); T=T[ok]; u=np.unique(T); m=-np.ones(len(P),int); m[u]=np.arange(len(u)); P=P[u]; T=m[T]; B={k:x[u] for k,x in B.items()}; roh=dict(u=u,wH=wH[u],wF=wF[u],wT=wT[u],wL=wL[u])
    NB=nachbarn(T,len(P)); a=1-.95*np.clip(roh['wH']*1.2,0,1)-.55*np.clip(roh['wF'],0,1); P=glatt(P,NB,np.clip(a,.04,1),16)
    # smooth the front of the torso strongly (plain mannequin), knees a little
    y=P[:,1]; ch=v('chest')[1]; b=roh['wT']*np.clip((-P[:,2]+.01)/.03,0,1)*np.exp(-((y-ch-.03)/.12)**4); kn=np.exp(-((y-v('lleg')[1])/.07)**2)*roh['wL']*.6; P=glatt(P,NB,np.clip(np.maximum(b*K['brust'],kn),0,1),60,.5,-.505); b2=np.clip(roh['wT']*np.clip((-P[:,2]+.03)/.03,0,1)*np.exp(-((y-ch-.03)/.13)**6)*1.3,0,1)*(1. if K['brust']>.9 else .6)
    for _ in range(2): P=glatt(P,NB,np.clip(b2*1.2,0,1),50,.5,-.47); P=eben(P,T,b2,.026,1,.8)
    hf=np.exp(-((P[:,1]-v('uleg')[1]-.075)/.075)**2)*(roh['wT']+roh['wL']); P=glatt(P,NB,np.clip(hf,0,1),60,.5,-.505)
    N=vnormals(P,T); f=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]); f/=np.linalg.norm(f,axis=1,keepdims=True)+1e-12; roh['falten']=int(((f*N[T].mean(1)).sum(1)<.3).sum())
    # softer weights, so shoulders and hips stay smooth while moving
    a=np.clip(1-1.2*roh['wH']-roh['wF'],0,1)[:,None]; I_,J_,G_=NB; X=np.stack(list(B.values()),1)
    for _ in range(7): S_=np.zeros_like(X); np.add.at(S_,I_,X[J_]); X=X+a*.6*(S_/G_[:,None]-X)
    X/=X.sum(1,keepdims=True); B={k:X[:,i] for i,k in enumerate(B)}
    return P,T,B,J,roh
def stelle(P,B,J,pose,kn):
    """move points with bone rotations (preview only): pose {bone: 3x3}"""
    G={}; 
    for k,p in kn:
        R=pose.get(k,np.eye(3)); 
        if p is None: G[k]=(R,J[k]-R@J[k])
        else: A,t=G[p]; x=A@J[k]+t; A2=A@R; G[k]=(A2,x-A2@J[k])
    s=sum(B.values()); return sum((w/s)[:,None]*(P@G[k][0].T+G[k][1]) for k,w in B.items())
KN=[('hips',None),('spine','hips'),('chest','spine'),('neck','chest'),('head','neck')]+[(a+s,b+(s if b not in('hips','chest') else '')) for s in('R','L') for a,b in(('schul','chest'),('uarm','schul'),('larm','uarm'),('hand','larm'),('fingA','hand'),('fingB','fingA'),('daum','hand'),('uleg','hips'),('lleg','uleg'),('foot','lleg'),('toe','foot'))]
def masse(mann,kopf):
    P,T,B,J,r=koerper(mann); h=.2235*kopf; g=J['head'][1]-.012+h; q=np.abs(P[:,0]); m=(q<.012)&(P[:,1]>.6*J['uleg'+'R'][1])&(P[:,1]<J['hips'][1]); arm=r['wT']<.5; tip=J['handR']+A45*((P-J['handR'])@A45).max(); w=lambda y:2*q[(np.abs(P[:,1]-y)<.012)&(r['wT']>.6)].max(); wl=lambda y:2*q[(np.abs(P[:,1]-y)<.012)&(r['wL']>.3)].max()
    L=J['handR']-J['uarmR']; hang=J['uarmR'][1]-np.linalg.norm(tip-J['uarmR'])*.985
    print('man' if mann else 'woman','flipped',r['falten'],'height %.3f | %.2f heads | crotch at %.0f %% | hanging fingertips at %.0f %% | shoulders %.2f head heights | waist %.3f | hips %.3f | hand %.2f head heights | foot %.2f'%(g,g/h,100*P[m,1].min()/g,100*hang/g,2*(J['uarmR'][0]+.040)/h,min(w(y) for y in np.arange(J['spine'][1]-.03,J['chest'][1]+.05,.01)),wl(J['ulegR'][1]-.02),np.linalg.norm(tip-J['handR'])/h,np.ptp(P[(P[:,1]<.04)&(P[:,0]>0),2])/h))
if __name__=='__main__':
    from leib3 import KOPF; [masse(m,KOPF[m]) for m in(0,1)]; raise SystemExit
    from schau import bild,png; Z=__import__('os').environ.get('TMPDIR','/tmp')+'/'; R=[]
    for m in(0,1):
        P,T,B,J,r=koerper(m); N=vnormals(P,T); N*=np.sign((N*(P-[0,1,0])).sum(1).mean()); print(m,len(P),len(T),{k:np.round(x,3).tolist() for k,x in J.items() if k[-1]=='R'})
        C=np.where(((P[:,1]>J['llegR'][1]+.20)&(P[:,1]<J['neck'][1]-.015)&(np.abs(P[:,0])<J['uarmR'][0]+.0))[:,None],[.62,.68,.78],[1.,.88,.80])
        R.append(np.concatenate([bild(P,T,N,C,az=a,hoch=1.8,mitte=(0,.80+.05*m,0),w=430,h=760) for a in(0,40,90,180)],1))
    png(Z+'leib1.png',np.concatenate(R,0))
